# MontadorIso.psm1: funcoes usadas pelo Montar-ISO.ps1 e pelo teste (5-testes\TesteMontador.ps1).
# So usa o que ja vem no Windows (IMAPI2 e Mount-DiskImage). Nao precisa de administrador.
$ErrorActionPreference = 'Stop'

if (-not ('CopiadorIso' -as [type])) {
  Add-Type -TypeDefinition @'
using System;
using System.IO;
using System.Runtime.InteropServices;
using System.Runtime.InteropServices.ComTypes;
public sealed class CopiadorIso : IDisposable {
    readonly IStream origem; readonly FileStream destino; readonly long total;
    readonly byte[] buffer = new byte[2048 * 512]; readonly IntPtr lidos = Marshal.AllocHGlobal(4);
    public long Gravado;
    public CopiadorIso(object imagem, string caminho, long totalBytes) {
        origem = (IStream)imagem; total = totalBytes;
        destino = new FileStream(caminho, FileMode.CreateNew, FileAccess.Write, FileShare.None);
    }
    // Copia ate 'limite' bytes e devolve true enquanto faltar conteudo.
    public bool Copiar(long limite) {
        long feito = 0;
        while (Gravado < total && feito < limite) {
            int pedir = (int)Math.Min((long)buffer.Length, total - Gravado);
            origem.Read(buffer, pedir, lidos);
            int n = Marshal.ReadInt32(lidos);
            if (n <= 0) throw new EndOfStreamException("A imagem acabou antes do tamanho previsto.");
            destino.Write(buffer, 0, n);
            Gravado += n; feito += n;
        }
        return Gravado < total;
    }
    public void Dispose() { destino.Dispose(); Marshal.FreeHGlobal(lidos); }
}
'@
}

# SHA-256 em pedacos, avisando a porcentagem a cada 256 MB (o Get-FileHash fica mudo por minutos).
function Get-Sha256 {
  param([Parameter(Mandatory)][string]$Path, [scriptblock]$Avanco)
  $sha = [Security.Cryptography.SHA256]::Create()
  $fs = New-Object IO.FileStream($Path, [IO.FileMode]::Open, [IO.FileAccess]::Read, [IO.FileShare]::ReadWrite, 4096, [IO.FileOptions]::SequentialScan)
  try {
    $b = New-Object byte[] 4MB; $lido = [long]0; $aviso = [long]256MB
    while (($n = $fs.Read($b, 0, $b.Length)) -gt 0) {
      [void]$sha.TransformBlock($b, 0, $n, $b, 0); $lido += $n
      if ($Avanco -and $lido -ge $aviso) { & $Avanco ([int](100 * $lido / $fs.Length)); $aviso = $lido + 256MB }
    }
    [void]$sha.TransformFinalBlock($b, 0, 0)
    [BitConverter]::ToString($sha.Hash).Replace('-', '')
  } finally { $fs.Dispose(); $sha.Dispose() }
}

# Le os metadados de um install.wim/install.esd direto do cabecalho (o DISM exigiria administrador).
function Get-InfoWim {
  param([Parameter(Mandatory)][string]$Path)
  $fs = [IO.File]::Open($Path, 'Open', 'Read', 'Read')
  try {
    $h = New-Object byte[] 208
    if ($fs.Read($h, 0, 208) -ne 208 -or [Text.Encoding]::ASCII.GetString($h, 0, 5) -ne 'MSWIM') { throw "Nao e uma imagem do Windows: $Path" }
    # rhXmlData (offset 72): 7 bytes de tamanho + 1 de flags, depois 8 bytes de posicao
    $tam = [BitConverter]::ToInt64($h, 72) -band 0x00FFFFFFFFFFFFFF
    $pos = [BitConverter]::ToInt64($h, 80)
    if ($tam -le 0 -or $tam -gt 50MB -or $pos -le 0 -or ($pos + $tam) -gt $fs.Length) { throw "Imagem do Windows incompleta ou danificada: $Path" }
    [void]$fs.Seek($pos, 'Begin')
    $b = New-Object byte[] $tam
    $lido = 0
    while ($lido -lt $tam) { $n = $fs.Read($b, $lido, $tam - $lido); if ($n -le 0) { throw "Leitura interrompida: $Path" }; $lido += $n }
  } finally { $fs.Dispose() }
  $xml = New-Object Xml.XmlDocument
  $xml.LoadXml([Text.Encoding]::Unicode.GetString($b).TrimStart([char]0xFEFF).TrimEnd([char]0))
  foreach ($i in $xml.SelectNodes('/WIM/IMAGE')) {
    $t = { param($c) $no = $i.SelectSingleNode($c); if ($no) { $no.InnerText } }
    [pscustomobject]@{
      Indice = [int]$i.GetAttribute('INDEX'); Nome = & $t 'NAME'; Edicao = & $t 'WINDOWS/EDITIONID'
      Arquitetura = & $t 'WINDOWS/ARCH'; Build = [int](& $t 'WINDOWS/VERSION/BUILD'); Revisao = [int](& $t 'WINDOWS/VERSION/SPBUILD')
      Idioma = & $t 'WINDOWS/LANGUAGES/DEFAULT'
    }
  }
}

# Monta uma ISO e devolve a letra. JaMontada = o usuario ja tinha montado, entao nao se desmonta no fim.
function Mount-IsoMontador {
  param([Parameter(Mandatory)][string]$Path)
  $ja = (Get-DiskImage -ImagePath $Path).Attached
  if (-not $ja) { [void](Mount-DiskImage -ImagePath $Path -StorageType ISO -Access ReadOnly) }
  for ($i = 0; $i -lt 40; $i++) {
    $v = Get-DiskImage -ImagePath $Path | Get-Volume -ErrorAction SilentlyContinue
    if ($v -and $v.DriveLetter -and (Test-Path -LiteralPath "$($v.DriveLetter):\")) {
      return [pscustomobject]@{ Raiz = "$($v.DriveLetter):\"; Rotulo = $v.FileSystemLabel; JaMontada = $ja; Caminho = $Path }
    }
    Start-Sleep -Milliseconds 250
  }
  if (-not $ja) { [void](Dismount-DiskImage -ImagePath $Path) }
  throw "O Windows montou a ISO, mas nao deu uma letra de unidade: $Path"
}

function New-FluxoArquivo([string]$Path) {
  $s = New-Object -ComObject ADODB.Stream
  $s.Type = 1; $s.Open(); $s.LoadFromFile($Path)
  $s
}

# Cria uma ISO UDF com boot BIOS + UEFI a partir de uma pasta (ou unidade montada).
# Extras: @{ 'nome-na-raiz' = 'caminho do arquivo' }
function New-IsoWindows {
  param(
    [Parameter(Mandatory)][string]$Origem, [Parameter(Mandatory)][string]$Destino,
    [string]$BootBios, [string]$BootUefi,   # vazios = ISO so de dados
    [Parameter(Mandatory)][string]$Rotulo, [hashtable]$Extras = @{}, [scriptblock]$Avanco
  )
  # O IMAPI2 segura os arquivos de origem ate os objetos COM sumirem: a limpeza so pega tudo
  # depois que a funcao interna termina e as variaveis dela deixam de existir.
  try { Write-IsoWindows @PSBoundParameters }
  finally { [GC]::Collect(); [GC]::WaitForPendingFinalizers(); [GC]::Collect() }
}

function Write-IsoWindows {
  param(
    [Parameter(Mandatory)][string]$Origem, [Parameter(Mandatory)][string]$Destino,
    [string]$BootBios, [string]$BootUefi,   # vazios = ISO so de dados
    [Parameter(Mandatory)][string]$Rotulo, [hashtable]$Extras = @{}, [scriptblock]$Avanco
  )
  $com = New-Object Collections.ArrayList
  $copiador = $null
  try {
    $fsi = New-Object -ComObject IMAPI2FS.MsftFileSystemImage; [void]$com.Add($fsi)
    $fsi.FreeMediaBlocks = 0        # sem limite de tamanho de midia
    $fsi.FileSystemsToCreate = 4    # so UDF: o install.wim passa de 4 GB
    $fsi.UDFRevision = 0x102        # mesma revisao das ISOs da Microsoft
    $fsi.VolumeName = $Rotulo
    if ($BootBios -and $BootUefi) {
    $boots = foreach ($par in @(@(0, $BootBios), @(0xEF, $BootUefi))) {
      $b = New-Object -ComObject IMAPI2FS.BootOptions; [void]$com.Add($b)
      $f = New-FluxoArquivo $par[1]; [void]$com.Add($f)
      $b.AssignBootImage($f)
      $b.PlatformId = $par[0]; $b.Emulation = 0; $b.Manufacturer = 'Microsoft'
      $b
    }
    # O IMAPI2 recusa os objetos embrulhados pelo PowerShell: precisa do objeto COM puro
    $puros = New-Object object[] 2
    for ($i = 0; $i -lt 2; $i++) { $puros[$i] = $boots[$i].PSObject.BaseObject }
    $fsi.BootImageOptionsArray = $puros
    }
    $raiz = $fsi.Root; [void]$com.Add($raiz)
    $raiz.AddTree($Origem, $false)
    foreach ($nome in $Extras.Keys) {
      $f = New-FluxoArquivo $Extras[$nome]; [void]$com.Add($f)
      $raiz.AddFile($nome, $f)
    }
    $img = $fsi.CreateResultImage(); [void]$com.Add($img)
    $total = [long]$img.TotalBlocks * $img.BlockSize
    $fluxo = $img.ImageStream; [void]$com.Add($fluxo)
    $copiador = New-Object CopiadorIso($fluxo, $Destino, $total)
    while ($copiador.Copiar(64MB)) {
      if ($Avanco) { & $Avanco ([int](100 * $copiador.Gravado / $total)) }
      Write-Progress -Activity 'Gravando a ISO' -Status ('{0:N1} de {1:N1} GB' -f ($copiador.Gravado / 1GB), ($total / 1GB)) -PercentComplete (100 * $copiador.Gravado / $total)
    }
    Write-Progress -Activity 'Gravando a ISO' -Completed
  } finally {
    if ($copiador) { $copiador.Dispose() }
    for ($i = $com.Count - 1; $i -ge 0; $i--) { try { [void][Runtime.InteropServices.Marshal]::FinalReleaseComObject($com[$i]) } catch { } }
  }
}

# Le o catalogo de boot (El Torito) e devolve uma linha por entrada: BIOS (0x00) e UEFI (0xEF).
function Get-BootIso {
  param([Parameter(Mandatory)][string]$Path)
  $fs = [IO.File]::Open($Path, 'Open', 'Read', 'ReadWrite')
  try {
    $setor = { param([long]$n) $b = New-Object byte[] 2048; [void]$fs.Seek($n * 2048, 'Begin'); [void]$fs.Read($b, 0, 2048); , $b }
    $br = & $setor 17
    if ([Text.Encoding]::ASCII.GetString($br, 1, 5) -ne 'CD001' -or [Text.Encoding]::ASCII.GetString($br, 7, 23) -ne 'EL TORITO SPECIFICATION') { return }
    $cat = & $setor ([BitConverter]::ToUInt32($br, 71))
    if ($cat[0] -ne 1 -or $cat[30] -ne 0x55 -or $cat[31] -ne 0xAA) { return }
    $plataforma = $cat[1]
    for ($o = 32; $o -lt 2048; $o += 32) {
      if ($cat[$o] -in 0x90, 0x91) { $plataforma = $cat[$o + 1]; continue }
      if ($cat[$o] -ne 0x88) { continue }
      $lba = [BitConverter]::ToUInt32($cat, $o + 8)
      [pscustomobject]@{ Plataforma = [int]$plataforma; Emulacao = [int]$cat[$o + 1]; Setores = [int][BitConverter]::ToUInt16($cat, $o + 6); Posicao = [long]$lba * 2048 }
    }
  } finally { $fs.Dispose() }
}

# Compara a imagem de boot gravada na ISO com o arquivo de origem, byte a byte.
function Test-ImagemBoot {
  param([string]$Iso, [long]$Posicao, [string]$Arquivo)
  $a = [IO.File]::ReadAllBytes($Arquivo); $b = New-Object byte[] $a.Length
  $fs = [IO.File]::Open($Iso, 'Open', 'Read', 'ReadWrite')
  try { [void]$fs.Seek($Posicao, 'Begin'); [void]$fs.Read($b, 0, $b.Length) } finally { $fs.Dispose() }
  [Convert]::ToBase64String($a) -eq [Convert]::ToBase64String($b)
}

# Compara todos os arquivos de duas pastas por SHA-256. Devolve as diferencas (vazio = identicas).
function Compare-Arvore {
  param([string]$Origem, [string]$Destino, [scriptblock]$Avanco)
  $listar = { param($r) $h = @{}; Get-ChildItem -LiteralPath $r -Recurse -File -Force | ForEach-Object { $h[$_.FullName.Substring($r.Length).TrimStart('\')] = $_ }; $h }
  $a = & $listar $Origem; $b = & $listar $Destino
  $total = [Math]::Max([double]1, ($a.Values | Measure-Object Length -Sum).Sum); $feito = 0
  foreach ($n in $a.Keys) {
    if (-not $b.ContainsKey($n)) { "falta: $n"; continue }
    if ($a[$n].Length -ne $b[$n].Length) { "tamanho diferente: $n"; continue }
    Write-Progress -Activity 'Conferindo a ISO nova' -Status $n -PercentComplete (100 * $feito / $total)
    # Avisa tambem no meio dos arquivos grandes (o install.wim e quase a ISO inteira)
    # (nomes proprios: dentro do Get-Sha256, $Avanco e $n sao outros)
    $avisoFora = $Avanco; $tamArq = $a[$n].Length
    $av = { param($p) if ($avisoFora) { & $avisoFora ([int](100 * ($feito + $tamArq * $p / 200) / $total)) } }
    $av2 = { param($p) if ($avisoFora) { & $avisoFora ([int](100 * ($feito + $tamArq * (100 + $p) / 200) / $total)) } }
    if ((Get-Sha256 $a[$n].FullName $av) -ne (Get-Sha256 $b[$n].FullName $av2)) { "conteudo diferente: $n" }
    $feito += $a[$n].Length
  }
  foreach ($n in $b.Keys) { if (-not $a.ContainsKey($n)) { "a mais: $n" } }
  Write-Progress -Activity 'Conferindo a ISO nova' -Completed
}

Export-ModuleMember -Function Get-InfoWim, Mount-IsoMontador, New-IsoWindows, Get-BootIso, Test-ImagemBoot, Compare-Arvore, Get-Sha256
