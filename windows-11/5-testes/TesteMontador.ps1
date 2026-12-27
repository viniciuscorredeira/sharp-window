# TesteMontador.ps1
# Testa o 6-montador\Montar-ISO.ps1 com ISOs de mentira (nao precisa da ISO da Microsoft nem de administrador).
# As ISOs falsas tem os arquivos de boot reais do Windows deste PC e um install.wim so com o cabecalho.
# Nao prova que a ISO instala: isso so a VM responde.
#   .\TesteMontador.ps1            -> testes rapidos
#   .\TesteMontador.ps1 -Grande    -> inclui um install.wim de 4,5 GB (precisa de ~10 GB livres)
param([switch]$Grande)
$ErrorActionPreference = 'Stop'
$S = Split-Path -Parent $MyInvocation.MyCommand.Path
$montador = Join-Path $S '..\6-montador\Montar-ISO.ps1'
Import-Module (Join-Path $S '..\6-montador\MontadorIso.psm1') -Force
$T = Join-Path ([IO.Path]::GetTempPath()) "teste montador [$PID]"
[void][IO.Directory]::CreateDirectory($T)
$script:falhas = 0
function Show-Check($nome, $ok, $detalhe) { '{0,-58} {1}' -f $nome, $(if ($ok) { 'OK' } else { $script:falhas++; "<<< FALHOU $detalhe" }) }

function New-WimFalso($caminho, $build, $idioma, $edicao, [long]$enchimento, $revisao = 1) {
  $xml = [Text.Encoding]::Unicode.GetBytes([char]0xFEFF + "<WIM><IMAGE INDEX=`"1`"><NAME>Windows 11 Teste</NAME><WINDOWS><ARCH>9</ARCH><EDITIONID>$edicao</EDITIONID><LANGUAGES><DEFAULT>$idioma</DEFAULT></LANGUAGES><VERSION><BUILD>$build</BUILD><SPBUILD>$revisao</SPBUILD></VERSION></WINDOWS></IMAGE></WIM>")
  $h = New-Object byte[] 208
  [Text.Encoding]::ASCII.GetBytes('MSWIM').CopyTo($h, 0)
  [BitConverter]::GetBytes([long]$xml.Length).CopyTo($h, 72); $h[79] = 2
  [BitConverter]::GetBytes([long](208 + $enchimento)).CopyTo($h, 80)
  $fs = [IO.File]::Create($caminho)
  try {
    $fs.Write($h, 0, 208)
    $bloco = New-Object byte[] 1MB; (New-Object Random 7).NextBytes($bloco)
    for ([long]$i = 0; $i -lt $enchimento; $i += 1MB) { [BitConverter]::GetBytes($i).CopyTo($bloco, 0); $fs.Write($bloco, 0, 1MB) }
    $fs.Write($xml, 0, $xml.Length)
  } finally { $fs.Dispose() }
}
function New-IsoFalsa($nome, $build = 26300, $idioma = 'en-US', $edicao = 'Professional', [long]$enchimento = 3MB, $revisao = 1, [switch]$ComXml, [switch]$SemAssinatura) {
  $p = Join-Path $T $nome
  foreach ($d in 'boot', 'efi\boot', 'efi\microsoft\boot', 'sources') { [void][IO.Directory]::CreateDirectory("$p\$d") }
  [IO.File]::Copy("$env:SystemRoot\Boot\DVD\PCAT\etfsboot.com", "$p\boot\etfsboot.com")
  [IO.File]::Copy("$env:SystemRoot\Boot\DVD\EFI\en-US\efisys.bin", "$p\efi\microsoft\boot\efisys.bin")
  [IO.File]::WriteAllText("$p\sources\boot.wim", 'falso')
  # O montador exige assinatura da Microsoft: o gerenciador de boot deste PC serve para os dois arquivos
  foreach ($f in 'setup.exe', 'efi\boot\bootx64.efi') { [IO.File]::Copy("$env:SystemRoot\Boot\EFI\bootmgfw.efi", "$p\$f") }
  if ($SemAssinatura) { [IO.File]::WriteAllText("$p\setup.exe", 'falso') }
  if ($ComXml) { [IO.File]::WriteAllText("$p\autounattend.xml", '<x/>') }
  New-WimFalso "$p\sources\install.wim" $build $idioma $edicao $enchimento $revisao
  New-IsoWindows -Origem $p -Destino "$p.iso" -BootBios "$p\boot\etfsboot.com" -BootUefi "$p\efi\microsoft\boot\efisys.bin" -Rotulo 'FALSA'
  Remove-Item -LiteralPath $p -Recurse -Force
  "$p.iso"
}
# Roda o montador; devolve '' se deu certo ou a mensagem de erro
function Invoke-Montador([hashtable]$a) { try { & $montador @a 6>$null | Out-Null; '' } catch { $_.Exception.Message } }
function Test-Recusa($nome, [hashtable]$a, $esperado) {
  $saida = Join-Path $T 'recusa.iso'; $a.Saida = $saida
  $m = Invoke-Montador $a
  Show-Check $nome ($m -like "*$esperado*" -and -not (Test-Path -LiteralPath $saida) -and -not (Test-Path -LiteralPath (Join-Path $T 'recusa.parcial.iso'))) "[$m]"
}

try {
  # Arquivo acima de 256 MB: o progresso avisa no meio do arquivo (ja deu recursao infinita aqui)
  foreach ($d in 'a', 'b') { [void][IO.Directory]::CreateDirectory("$T\prog\$d"); $f = [IO.File]::Create("$T\prog\$d\grande.bin"); $f.SetLength(600MB); $f.Dispose() }
  $script:avisos = @(); $dif = @(); $erro = ''
  try { $dif = @(Compare-Arvore "$T\prog\a" "$T\prog\b" { param($p) $script:avisos += $p }) } catch { $erro = $_.Exception.Message }
  Show-Check 'Progresso em arquivo grande, sempre crescente ate 100' (-not $erro -and $dif.Count -eq 0 -and $script:avisos.Count -ge 4 -and (($script:avisos | Sort-Object) -join ',') -eq ($script:avisos -join ',') -and $script:avisos[-1] -le 100) "[$erro $($script:avisos -join ',')]"
  Remove-Item -LiteralPath "$T\prog" -Recurse -Force

  $boa = New-IsoFalsa 'oficial'
  $hash = (Get-FileHash -LiteralPath $boa).Hash
  $saida = Join-Path $T 'nova.iso'
  $m = Invoke-Montador @{ IsoOriginal = $boa; Saida = $saida; Sha256 = $hash }
  Show-Check 'Monta a ISO' ($m -eq '' -and (Test-Path -LiteralPath $saida)) "[$m]"
  Show-Check 'Boot BIOS e UEFI presentes' ((@(Get-BootIso $saida).Plataforma -join ',') -eq '0,239') "[$(@(Get-BootIso $saida).Plataforma -join ',')]"
  $v = Mount-IsoMontador $saida
  try { Show-Check 'XML na raiz da ISO, igual ao do projeto' ((Get-FileHash -LiteralPath (Join-Path $v.Raiz 'autounattend.xml')).Hash -eq (Get-FileHash -LiteralPath (Join-Path $S '..\6-montador\autounattend-montador.xml')).Hash) }
  finally { [void](Dismount-DiskImage -ImagePath $saida) }
  $rel = [IO.File]::ReadAllText((Join-Path $T 'nova.relatorio.txt'))
  Show-Check 'Relatorio com o SHA-256 da ISO nova' ($rel.Contains((Get-FileHash -LiteralPath $saida).Hash))
  Show-Check 'Relatorio sem nome do usuario nem do PC' (-not ($rel.Contains($env:USERNAME) -or $rel.Contains($env:COMPUTERNAME)))
  Show-Check 'ISO oficial continua intacta' ((Get-FileHash -LiteralPath $boa).Hash -eq $hash)
  Show-Check 'Nenhuma ISO ficou montada' (-not ((Get-DiskImage -ImagePath $boa).Attached -or (Get-DiskImage -ImagePath $saida).Attached))
  Show-Check 'Nao sobrescreve arquivo existente' ((Invoke-Montador @{ IsoOriginal = $boa; Saida = $saida }) -like 'Ja existe*')
  Test-Recusa 'Recusa SHA-256 que nao bate' @{ IsoOriginal = $boa; Sha256 = ('0' * 64) } 'NAO bate'
  Test-Recusa 'Recusa outra versao do Windows' @{ IsoOriginal = (New-IsoFalsa 'antiga' 26100) } 'build 26100'
  Test-Recusa 'Recusa outro idioma' @{ IsoOriginal = (New-IsoFalsa 'ptbr' 26300 'pt-BR') } 'pt-BR'
  Test-Recusa 'Recusa ISO sem a edicao Pro' @{ IsoOriginal = (New-IsoFalsa 'home' 26300 'en-US' 'Core') } 'edicao Pro'
  Test-Recusa 'Recusa ISO ja modificada' @{ IsoOriginal = (New-IsoFalsa 'mexida' -ComXml) } 'ja foi modificada'
  Test-Recusa 'Recusa instalador sem assinatura da Microsoft' @{ IsoOriginal = (New-IsoFalsa 'falsificada' -SemAssinatura) } 'assinatura valida'
  # Windows 10: a 22H2 se identifica como 19041 com revisao 2006 ou maior
  $w10 = New-IsoFalsa 'w10' 19041 -revisao 3803; $saida10 = Join-Path $T 'nova10.iso'; $m = Invoke-Montador @{ IsoOriginal = $w10; Saida = $saida10; Windows = '10' }
  Show-Check 'Windows 10: monta a ISO' ($m -eq '' -and (Test-Path -LiteralPath $saida10)) "[$m]"
  $v = Mount-IsoMontador $saida10
  try { Show-Check 'Windows 10: XML e nome do disco certos' ($v.Rotulo -eq 'SHARP_WINDOW_W10_22H2' -and (Get-FileHash -LiteralPath (Join-Path $v.Raiz 'autounattend.xml')).Hash -eq (Get-FileHash -LiteralPath (Join-Path $S '..\..\windows-10\6-montador\autounattend-montador.xml')).Hash) $v.Rotulo }
  finally { [void](Dismount-DiskImage -ImagePath $saida10) }
  Test-Recusa 'Windows 10: recusa versao anterior a 22H2' @{ IsoOriginal = (New-IsoFalsa 'w10antigo' 19041 -revisao 1288); Windows = '10' } 'build 19041.1288'
  Test-Recusa 'Windows 10: recusa ISO do Windows 11' @{ IsoOriginal = $boa; Windows = '10' } 'build 26300'
  Test-Recusa 'Windows 11: recusa ISO do Windows 10' @{ IsoOriginal = $w10 } 'build 19041'
  # O aplicativo roda o Motor.ps1 numa pasta temporaria, sem o resto do projeto em volta
  foreach ($par in @('11', $boa), @('10', $w10)) {
    $d = Join-Path $T "motor$($par[0])"; [void][IO.Directory]::CreateDirectory($d); $w = Join-Path $S "..\..\windows-$($par[0])\6-montador"
    foreach ($f in (Join-Path $S '..\..\montador\Motor.ps1'), "$montador", (Join-Path $S '..\6-montador\Aplicar-Ajustes.ps1'), (Join-Path $S '..\6-montador\MontadorIso.psm1'), "$w\ajustes.json", "$w\autounattend-montador.xml") { Copy-Item -LiteralPath $f -Destination $d }
    $sai = Join-Path $T "motor$($par[0]).iso"
    foreach ($pedido in @{ acao = 'conferir'; windows = $par[0]; iso = $par[1] }, @{ acao = 'montar'; windows = $par[0]; iso = $par[1]; saida = $sai; sha256 = ''; dono = $PID; resumo = 'teste'; desligar = @('Store') }) {
      [IO.File]::WriteAllText("$d\pedido.json", ($pedido | ConvertTo-Json)); $r = @(powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$d\Motor.ps1")
      Show-Check "Motor do aplicativo, Windows $($par[0]): $($pedido.acao)" ($r[-1] -eq '#OK' -and ($pedido.acao -eq 'conferir' -or (Test-Path -LiteralPath $sai))) "[$($r[-1])]"
    }
  }
  $perigoso = Join-Path $T 'perigoso.xml'
  [IO.File]::WriteAllText($perigoso, '<unattend xmlns="urn:schemas-microsoft-com:unattend"><DiskConfiguration/></unattend>')
  Test-Recusa 'Recusa XML que apaga disco sozinho' @{ IsoOriginal = $boa; Xml = $perigoso } 'mexe em discos'
  if ($Grande) {
    $g = New-IsoFalsa 'grande' -enchimento 4608MB
    $r = Measure-Command { $script:mg = Invoke-Montador @{ IsoOriginal = $g; Saida = (Join-Path $T 'grande-nova.iso') } }
    Show-Check ('install.wim de 4,5 GB ({0:N0} s)' -f $r.TotalSeconds) ($script:mg -eq '') "[$($script:mg)]"
  }
} finally {
  Get-ChildItem -LiteralPath $T -Filter *.iso | ForEach-Object { if ((Get-DiskImage -ImagePath $_.FullName).Attached) { [void](Dismount-DiskImage -ImagePath $_.FullName) } }
  Remove-Item -LiteralPath $T -Recurse -Force
}
''
if ($script:falhas) { "$($script:falhas) teste(s) falharam."; exit 1 } else { 'Todos os testes passaram.' }
