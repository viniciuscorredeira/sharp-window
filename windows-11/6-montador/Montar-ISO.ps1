# Montar-ISO.ps1
# Gera a ISO do Sharp Window a partir da ISO oficial do Windows 11 26H2 (ou do Windows 10 22H2, com -Windows 10), no seu proprio PC.
# A imagem do Windows (install.wim) nao e alterada: a ISO nova e a oficial + o autounattend.xml na raiz.
# Nao precisa de administrador e nao muda nada no Windows deste PC.
#
#   Clique duplo em Montar-ISO.cmd (abre uma janela para escolher a ISO), ou:
#   .\Montar-ISO.ps1 -IsoOriginal C:\ISOs\Win11_26H2_English_x64.iso -Sha256 <codigo da pagina da Microsoft>
param(
  [string]$IsoOriginal,
  [ValidateSet('11', '10')][string]$Windows = '11',
  [string]$Saida,                 # padrao: Sharp-Window-26H2.iso (ou Sharp-Window-W10-22H2.iso), na pasta da ISO oficial
  [string]$Sha256,                # codigo publicado na pagina de download da Microsoft
  [string]$Xml,                   # padrao: windows-<versao>\6-montador\autounattend-montador.xml
  [switch]$AceitarOutraVersao,    # permite ISO que nao se identifica como a versao testada
  [string]$Resumo,                # texto a mais no relatorio (o aplicativo descreve aqui os ajustes escolhidos)
  [switch]$SoConferir,            # so confere a ISO oficial (sem SHA-256) e sai; nao grava nada
  [string]$Cancelar,              # se este arquivo aparecer, para na proxima etapa e limpa o que comecou
  [int]$Dono,                     # numero do processo do aplicativo: se ele sumir, para e limpa
  [switch]$Progresso              # escreve linhas '#P etapa porcentagem' na saida, lidas pelo aplicativo
)
$ErrorActionPreference = 'Stop'
$S = Split-Path -Parent $MyInvocation.MyCommand.Path
Import-Module (Join-Path $S 'MontadorIso.psm1') -Force
$dez = $Windows -eq '10'
$versao = if ($dez) { 'Windows 10 22H2' } else { 'Windows 11 26H2' }
$sufixo = if ($dez) { 'W10-22H2' } else { '26H2' }
$BUILD = if ($dez) { 19045 } else { 26300 }
# As ISOs do Windows 10 de 2020 a 2022 se identificam todas como 19041; a 22H2 comeca na revisao 2006
function Test-Versao($w) { $w.Build -eq $BUILD -or ($dez -and $w.Build -eq 19041 -and $w.Revisao -ge 2006) }
$completo = { param($p) $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($p) }
function Passo($t) { Write-Host ''; Write-Host "== $t" -ForegroundColor Cyan; if ($t -match '^(\d)/') { Avanco ([int]$Matches[1]) 0 } }
function Avanco([int]$etapa, [int]$p) { if ($Cancelar -and (Test-Path -LiteralPath $Cancelar)) { throw 'Montagem cancelada.' }; if ($Dono -and -not (Get-Process -Id $Dono -ErrorAction SilentlyContinue)) { throw 'Montagem cancelada: o aplicativo foi fechado.' }; if ($Progresso) { [Console]::Out.WriteLine("#P $etapa $p"); [Console]::Out.Flush() } }

if (-not $IsoOriginal) {
  Add-Type -AssemblyName System.Windows.Forms
  $j = New-Object Windows.Forms.OpenFileDialog
  $j.Title = "Escolha a ISO oficial do $versao (English United States)"; $j.Filter = 'Imagem ISO (*.iso)|*.iso'
  if ($j.ShowDialog() -ne 'OK') { Write-Host 'Nenhuma ISO escolhida.'; exit 1 }
  $IsoOriginal = $j.FileName
  if (-not $Sha256) { $Sha256 = Read-Host 'Cole o SHA-256 da pagina de download da Microsoft (ou so Enter para pular)' }
}
$IsoOriginal = & $completo $IsoOriginal
if (-not (Test-Path -LiteralPath $IsoOriginal -PathType Leaf)) { throw "ISO nao encontrada: $IsoOriginal" }
if (-not $Saida) { $Saida = Join-Path (Split-Path -Parent $IsoOriginal) "Sharp-Window-$sufixo.iso" }
$Saida = & $completo $Saida
if ($Saida -notlike '*.iso') { throw 'O arquivo de saida precisa terminar em .iso' }
if (-not (Test-Path -LiteralPath (Split-Path -Parent $Saida))) { throw "A pasta de saida nao existe: $(Split-Path -Parent $Saida)" }
$relatorio = [IO.Path]::ChangeExtension($Saida, '.relatorio.txt')
$parcial = [IO.Path]::ChangeExtension($Saida, '.parcial.iso')
if (-not $SoConferir) { foreach ($p in $Saida, $relatorio, $parcial) { if (Test-Path -LiteralPath $p) { throw "Ja existe: $p. Apague ou renomeie antes; nada e sobrescrito." } } }
if (-not $Xml) { $Xml = Join-Path $S $(if ($dez) { '..\..\windows-10\6-montador\autounattend-montador.xml' } else { 'autounattend-montador.xml' }) }
$Xml = & $completo $Xml
$Sha256 = "$Sha256" -replace '\s', ''
if ($Sha256 -and $Sha256 -notmatch '^[0-9A-Fa-f]{64}$') { throw 'O SHA-256 informado nao tem 64 caracteres hexadecimais.' }

Passo '1/5 Conferindo o XML e o espaco em disco'
$doc = New-Object Xml.XmlDocument
$doc.Load($Xml)
if ($doc.DocumentElement.LocalName -ne 'unattend') { throw 'O XML nao e um arquivo de resposta do Windows.' }
if ($doc.OuterXml -match '<DiskConfiguration|WillWipeDisk|diskpart') { throw 'O XML mexe em discos sozinho. Por seguranca, o montador so aceita XML em que a pessoa escolhe o disco.' }
$tamanho = (Get-Item -LiteralPath $IsoOriginal).Length
$raizSaida = [IO.Path]::GetPathRoot($Saida)
if (-not $SoConferir -and $raizSaida -match '^[A-Za-z]:') {
  $disco = New-Object IO.DriveInfo($raizSaida)
  if ($disco.DriveFormat -like 'FAT*' -and $tamanho -gt 4GB) { throw "A unidade $raizSaida usa FAT32, que nao aceita arquivos acima de 4 GB. Escolha outra pasta." }
  if ($disco.AvailableFreeSpace -lt $tamanho + 1GB) { throw ('Falta espaco em {0}: sao necessarios {1:N1} GB livres.' -f $raizSaida, (($tamanho + 1GB) / 1GB)) }
}
if (-not $SoConferir) {
  # Descobre ja se da para gravar na pasta, antes de gastar minutos conferindo
  try { $f = [IO.File]::Create($parcial, 1, [IO.FileOptions]::DeleteOnClose); $f.Dispose() } catch { throw "Sem permissao para gravar em $(Split-Path -Parent $Saida)." }
}
Write-Host 'OK'

if (-not $SoConferir) {
Passo '2/5 Conferindo a ISO oficial (SHA-256; leva alguns minutos)'
$hashOriginal = Get-Sha256 $IsoOriginal { param($p) Avanco 2 $p }
Write-Host "SHA-256: $hashOriginal"
if ($Sha256) {
  if ($hashOriginal -ne $Sha256) { throw 'O SHA-256 NAO bate com o informado. A ISO esta corrompida ou nao e a oficial. Baixe de novo no site da Microsoft.' }
  $origemOk = 'confere com o codigo informado'
  Write-Host 'OK: confere com o codigo informado.' -ForegroundColor Green
} else {
  $origemOk = 'NAO CONFERIDO (nenhum codigo informado)'
  Write-Host 'ATENCAO: nenhum codigo informado. So use uma ISO que voce mesmo baixou do site da Microsoft.' -ForegroundColor Yellow
}
}

$montadas = New-Object Collections.ArrayList
$pronta = $false; $criouParcial = $false
try {
  $orig = Mount-IsoMontador $IsoOriginal; [void]$montadas.Add($orig)
  $r = $orig.Raiz

  Passo '3/5 Conferindo a versao do Windows'
  $bios = Join-Path $r 'boot\etfsboot.com'; $uefi = Join-Path $r 'efi\microsoft\boot\efisys.bin'
  foreach ($f in $bios, $uefi, (Join-Path $r 'setup.exe'), (Join-Path $r 'sources\boot.wim')) { if (-not (Test-Path -LiteralPath $f)) { throw "Nao parece uma ISO de instalacao do Windows (falta $($f.Substring($r.Length)))." } }
  foreach ($f in 'autounattend.xml', 'sources\$OEM$', 'sources\unattend.xml') { if (Test-Path -LiteralPath (Join-Path $r $f)) { throw "Esta ISO ja foi modificada (contem $f). Use a ISO oficial da Microsoft." } }
  if (-not (Test-Path -LiteralPath (Join-Path $r 'efi\boot\bootx64.efi'))) { throw 'A ISO precisa ser de 64 bits (x64).' }
  # Assinatura da Microsoft: vale tambem para as ISOs da Media Creation Tool, que nao tem SHA-256 publicado
  foreach ($f in 'setup.exe', 'efi\boot\bootx64.efi') {
    $a = Get-AuthenticodeSignature -LiteralPath (Join-Path $r $f)
    if ($a.Status -ne 'Valid' -or $a.SignerCertificate.Subject -notlike '*O=Microsoft Corporation*') { throw "O arquivo $f nao tem uma assinatura valida da Microsoft. Use a ISO oficial." }
  }
  Write-Host 'OK: instalador e boot assinados pela Microsoft.'
  if (-not $Sha256 -and $orig.Rotulo -eq 'ESD-ISO') {
    $origemOk = 'ISO com o formato da Media Creation Tool (nao ha SHA-256 publicado para comparar); instalador e boot com assinatura valida da Microsoft'
    Write-Host 'Esta ISO tem o formato da Media Creation Tool: para ela a Microsoft nao publica SHA-256.'
  }
  $wim = 'install.wim', 'install.esd' | ForEach-Object { Join-Path $r "sources\$_" } | Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1
  if (-not $wim) { throw 'A ISO nao tem sources\install.wim nem sources\install.esd.' }
  $pro = Get-InfoWim $wim | Where-Object { $_.Edicao -eq 'Professional' } | Select-Object -First 1
  if (-not $pro) { throw 'A ISO nao tem a edicao Pro, usada pelo Sharp Window.' }
  Write-Host ('{0}, build {1}.{2}, idioma {3}' -f $pro.Nome, $pro.Build, $pro.Revisao, $pro.Idioma)
  if ($pro.Arquitetura -ne '9') { throw 'A ISO precisa ser de 64 bits (x64).' }
  if ($pro.Idioma -ne 'en-US') { throw "A ISO esta em $($pro.Idioma). O Sharp Window usa a versao English (United States); o formato e o teclado brasileiros ja vem configurados." }
  if (-not (Test-Versao $pro)) {
    if (-not $AceitarOutraVersao) { throw "Esta ISO se identifica como build $($pro.Build).$($pro.Revisao), e o $versao e a $BUILD. Para usar mesmo assim, por sua conta: -AceitarOutraVersao" }
    Write-Host "ATENCAO: build $($pro.Build) em vez de $BUILD. Combinacao nao testada." -ForegroundColor Yellow
  }

  if ($SoConferir) { return }

  Passo '4/5 Gravando a ISO nova'
  $criouParcial = $true
  New-IsoWindows -Origem $r -Destino $parcial -BootBios $bios -BootUefi $uefi -Rotulo ('SHARP_WINDOW_' + $sufixo.Replace('-', '_')) -Extras @{ 'autounattend.xml' = $Xml } -Avanco { param($p) Avanco 4 $p }
  Write-Host 'OK'

  Passo '5/5 Conferindo a ISO nova, arquivo por arquivo'
  $boot = @(Get-BootIso $parcial)
  foreach ($par in @(@(0, $bios, 'BIOS'), @(0xEF, $uefi, 'UEFI'))) {
    $e = @($boot | Where-Object { $_.Plataforma -eq $par[0] })
    if ($e.Count -ne 1 -or -not (Test-ImagemBoot $parcial $e[0].Posicao $par[1])) { throw "O boot $($par[2]) nao foi gravado corretamente." }
  }
  $nova = Mount-IsoMontador $parcial; [void]$montadas.Add($nova)
  $dif = @(Compare-Arvore $r $nova.Raiz { param($p) Avanco 5 ([int]($p * 0.7)) } | Where-Object { $_ -ne 'a mais: autounattend.xml' })
  if ($dif.Count) { throw "A ISO nova saiu diferente da oficial:`n$($dif -join "`n")" }
  $hashXml = (Get-FileHash -LiteralPath $Xml).Hash
  if ((Get-FileHash -LiteralPath (Join-Path $nova.Raiz 'autounattend.xml')).Hash -ne $hashXml) { throw 'O autounattend.xml da ISO nova saiu diferente do original.' }
  Write-Host 'OK: igual a oficial, com o autounattend.xml a mais.' -ForegroundColor Green
  $hashNova = Get-Sha256 $parcial { param($p) Avanco 5 (70 + [int]($p * 0.3)) }
  $pronta = $true
} finally {
  foreach ($m in $montadas) { if (-not $m.JaMontada) { try { [void](Dismount-DiskImage -ImagePath $m.Caminho) } catch { Write-Host "Aviso: nao deu para desmontar $($m.Caminho)" } } }
  if (-not $pronta -and $criouParcial -and (Test-Path -LiteralPath $parcial)) { try { Remove-Item -LiteralPath $parcial -Force } catch { Write-Host "Aviso: apague depois o arquivo incompleto $parcial" } }
}
# Daqui em diante nao da mais para cancelar: relatorio e nome final saem juntos, ou nao sai nada
try {
[IO.File]::WriteAllLines($relatorio, [string[]]@(
  'Sharp Window: relatorio da montagem'
  "Data:             $(Get-Date -Format 'dd/MM/yyyy HH:mm')"
  "ISO oficial:      $(Split-Path -Leaf $IsoOriginal)"
  "  SHA-256:        $hashOriginal"
  "  Autenticidade:  $origemOk"
  "  Windows:        $($pro.Nome), build $($pro.Build).$($pro.Revisao), $($pro.Idioma)"
  "XML incluido:     $(Split-Path -Leaf $Xml)"
  "  SHA-256:        $hashXml"
  "Ajustes:          $(if ($Resumo) { $Resumo } else { 'Limpeza total' })"
  "ISO nova:         $(Split-Path -Leaf $Saida)"
  "  SHA-256:        $hashNova"
  'Conferencia:      todos os arquivos identicos aos da ISO oficial; unico acrescimo: autounattend.xml'
  'Boot:             BIOS e UEFI, com os arquivos de boot da ISO oficial'
))
Move-Item -LiteralPath $parcial -Destination $Saida
} catch {
  foreach ($p in $parcial, $relatorio) { Remove-Item -LiteralPath $p -Force -ErrorAction SilentlyContinue }
  throw
}
Write-Host ''
Write-Host "Pronto: $Saida" -ForegroundColor Green
Write-Host "Relatorio: $relatorio"
Write-Host 'Esta ISO e para uso proprio: os termos da Microsoft nao permitem publicar copias do Windows.'
