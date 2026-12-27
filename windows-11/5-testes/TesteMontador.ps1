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

function New-WimFalso($caminho, $build, $idioma, $edicao, [long]$enchimento) {
  $xml = [Text.Encoding]::Unicode.GetBytes([char]0xFEFF + "<WIM><IMAGE INDEX=`"1`"><NAME>Windows 11 Teste</NAME><WINDOWS><ARCH>9</ARCH><EDITIONID>$edicao</EDITIONID><LANGUAGES><DEFAULT>$idioma</DEFAULT></LANGUAGES><VERSION><BUILD>$build</BUILD><SPBUILD>1</SPBUILD></VERSION></WINDOWS></IMAGE></WIM>")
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
function New-IsoFalsa($nome, $build = 26300, $idioma = 'en-US', $edicao = 'Professional', [long]$enchimento = 3MB, [switch]$ComXml, [switch]$SemAssinatura) {
  $p = Join-Path $T $nome
  foreach ($d in 'boot', 'efi\boot', 'efi\microsoft\boot', 'sources') { [void][IO.Directory]::CreateDirectory("$p\$d") }
  [IO.File]::Copy("$env:SystemRoot\Boot\DVD\PCAT\etfsboot.com", "$p\boot\etfsboot.com")
  [IO.File]::Copy("$env:SystemRoot\Boot\DVD\EFI\en-US\efisys.bin", "$p\efi\microsoft\boot\efisys.bin")
  [IO.File]::WriteAllText("$p\sources\boot.wim", 'falso')
  # O montador exige assinatura da Microsoft: o gerenciador de boot deste PC serve para os dois arquivos
  foreach ($f in 'setup.exe', 'efi\boot\bootx64.efi') { [IO.File]::Copy("$env:SystemRoot\Boot\EFI\bootmgfw.efi", "$p\$f") }
  if ($SemAssinatura) { [IO.File]::WriteAllText("$p\setup.exe", 'falso') }
  if ($ComXml) { [IO.File]::WriteAllText("$p\autounattend.xml", '<x/>') }
  New-WimFalso "$p\sources\install.wim" $build $idioma $edicao $enchimento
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
