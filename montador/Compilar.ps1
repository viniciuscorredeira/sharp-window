# Compilar.ps1 - gera o SharpWindow.exe com o compilador que ja vem no Windows (nao precisa instalar nada).
#   .\Compilar.ps1            -> montador\saida\SharpWindow.exe
#   .\Compilar.ps1 -Out C:\x\Falso.exe -Motor .\MotorFalso.ps1   -> so para testar as telas; nao monta nada
param([string]$Out, [string]$Motor)
$ErrorActionPreference = 'Stop'
$S = Split-Path -Parent $MyInvocation.MyCommand.Path
if (-not $Motor) { $Motor = Join-Path $S 'Motor.ps1' }
if (-not $Out) { $Out = Join-Path $S 'saida\SharpWindow.exe' }
$Out = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Out)
[void][IO.Directory]::CreateDirectory((Split-Path -Parent $Out))
$fx = "$env:SystemRoot\Microsoft.NET\Framework64\v4.0.30319"
$w11 = Join-Path $S '..\windows-11\6-montador'; $w10 = Join-Path $S '..\windows-10\6-montador'
$recursos = [ordered]@{
  'Janela.xaml' = "$S\Janela.xaml"; 'logo.png' = "$S\logo.png"; 'Motor.ps1' = $Motor
  'Aplicar-Ajustes.ps1' = "$w11\Aplicar-Ajustes.ps1"; 'Montar-ISO.ps1' = "$w11\Montar-ISO.ps1"; 'MontadorIso.psm1' = "$w11\MontadorIso.psm1"
  'w11/ajustes.json' = "$w11\ajustes.json"; 'w11/autounattend-montador.xml' = "$w11\autounattend-montador.xml"
  'w10/ajustes.json' = "$w10\ajustes.json"; 'w10/autounattend-montador.xml' = "$w10\autounattend-montador.xml"
}
$a = @('/nologo', '/target:winexe', '/optimize+', '/platform:anycpu', '/codepage:65001', '/warn:4', "/out:$Out", "/win32icon:$S\icone.ico", "/win32manifest:$S\app.manifest", "/lib:$fx\WPF")
$a += 'PresentationFramework.dll', 'PresentationCore.dll', 'WindowsBase.dll', 'System.Xaml.dll', 'System.Web.Extensions.dll', 'UIAutomationProvider.dll', 'UIAutomationTypes.dll' | ForEach-Object { "/reference:$_" }
foreach ($n in $recursos.Keys) { if (-not (Test-Path -LiteralPath $recursos[$n])) { throw "Falta $($recursos[$n])" }; $a += "/resource:$($recursos[$n]),$n" }
& "$fx\csc.exe" @a "$S\SharpWindow.cs"
if ($LASTEXITCODE) { throw 'A compilacao falhou.' }
"gerado: $Out ($([Math]::Round((Get-Item -LiteralPath $Out).Length / 1KB)) KB)"
