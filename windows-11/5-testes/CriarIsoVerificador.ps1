# CriarIsoVerificador.ps1
# Cria a ISO com o Verificar.ps1 e o VerificarEdge.ps1 para usar dentro da VM que instalou pela ISO do montador.
# Na VM: abra o DVD "VERIFICAR" e de dois cliques em Verificar.cmd (ele pede administrador sozinho)
# ou em VerificarEdge.cmd (so o Edge; nao precisa de administrador).
# Com -Manteve 'Store,Xbox', espera que esses itens (deixados de fora no aplicativo) continuem no Windows.
# Com -Windows 10, leva o Verificar.ps1 do Windows 10 (o VerificarEdge.ps1 e o mesmo).
param([ValidateSet('11', '10')][string]$Windows = '11', [string]$Destino, [string]$Manteve)
$ErrorActionPreference = 'Stop'
$S = Split-Path -Parent $MyInvocation.MyCommand.Path
$w = Join-Path $S "..\..\windows-$Windows"
Import-Module (Join-Path $S '..\6-montador\MontadorIso.psm1') -Force
if (-not $Destino) { $Destino = Join-Path $S "..\..\bancada\windows-$Windows\verificar-montador.iso" }
$Destino = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Destino)
if (Test-Path -LiteralPath $Destino) { throw "Ja existe: $Destino. Apague ou renomeie antes." }
# A lista do VerificarEdge.ps1 tem que ser igual as politicas que o Sistema-Extra.cmd grava
$fonte = [regex]::Matches([IO.File]::ReadAllText((Join-Path $w '3-fontes\Sistema-Extra.cmd')), 'Policies\\Microsoft\\Edge" /v (\w+) /t REG_DWORD /d (\d+)') | ForEach-Object { "$($_.Groups[1].Value)=$($_.Groups[2].Value)" }
$lista = [regex]::Matches([IO.File]::ReadAllText((Join-Path $S 'VerificarEdge.ps1')), '(?m)^(\w+=\d+)\|') | ForEach-Object { $_.Groups[1].Value }
$dif = Compare-Object $fonte $lista
if ($dif) { throw "VerificarEdge.ps1 diferente do Sistema-Extra.cmd: $(($dif | ForEach-Object { $_.InputObject + ' ' + $_.SideIndicator }) -join ', ')" }
[void][IO.Directory]::CreateDirectory((Split-Path -Parent $Destino))
$tmp = Join-Path ([IO.Path]::GetTempPath()) "verificador-$PID"
[void][IO.Directory]::CreateDirectory($tmp)
try {
  (Join-Path $w '5-testes\Verificar.ps1'), (Join-Path $S 'VerificarEdge.ps1') | ForEach-Object { Copy-Item -LiteralPath $_ -Destination $tmp }
  $cmd = '@echo off', 'net session >nul 2>&1 || (powershell.exe -NoProfile -Command "Start-Process -FilePath ''%~f0'' -Verb RunAs" & exit /b)',
         ('powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0Verificar.ps1" -Montador' + $(if ($Manteve) { " -Manteve $Manteve" })), 'echo.', 'pause'
  [IO.File]::WriteAllLines((Join-Path $tmp 'Verificar.cmd'), [string[]]$cmd, [Text.Encoding]::ASCII)
  $cmdEdge = '@echo off', 'powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0VerificarEdge.ps1"', 'echo.', 'pause'
  [IO.File]::WriteAllLines((Join-Path $tmp 'VerificarEdge.cmd'), [string[]]$cmdEdge, [Text.Encoding]::ASCII)
  New-IsoWindows -Origem $tmp -Destino $Destino -Rotulo 'VERIFICAR'
  "ISO do verificador: $Destino"
} finally { Remove-Item -LiteralPath $tmp -Recurse -Force }
