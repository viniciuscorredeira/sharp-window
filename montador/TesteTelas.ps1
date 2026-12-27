# TesteTelas.ps1 - passa por todas as recusas de ISO, pela falha, pelo cancelamento e pelo fim, com o motor falso (cerca de um minuto, sem ISO de verdade).
param([ValidateSet('11', '10')][string]$Windows = '11', [string]$Fotos)
$ErrorActionPreference = 'Stop'
$S = Split-Path -Parent $MyInvocation.MyCommand.Path
. (Join-Path $S 'Robo.ps1')
$tmp = Join-Path ([IO.Path]::GetTempPath()) ('TesteTelas-' + [guid]::NewGuid().ToString('N')); [void][IO.Directory]::CreateDirectory($tmp)
if (-not $Fotos) { $Fotos = Join-Path $S "saida\fotos$(if ($Windows -eq '10') { '-w10' })" }; [void][IO.Directory]::CreateDirectory($Fotos)
$esperado = [ordered]@{ versao = 'Esta ISO é de outra versão'; trocada = "Esta ISO é do Windows $(if ($Windows -eq '10') { '11' } else { '10' })"; idioma = 'Esta ISO está em outro idioma'; modificada = 'Esta ISO já foi modificada'; assinatura = 'Esta ISO não é a oficial'; outra = 'Este arquivo não instala o Windows'; semPro = 'Falta a edição Pro nesta ISO'; '32bits' = 'Esta ISO não é de 64 bits'; corrompida = 'Não deu para abrir esta ISO' }
try {
  & (Join-Path $S 'Compilar.ps1') -Out "$tmp\SharpWindow.exe" -Motor (Join-Path $S 'MotorFalso.ps1') | Out-Null
  foreach ($n in @($esperado.Keys) + 'falha', 'espaco', 'lenta', 'certa') { [IO.File]::WriteAllText("$tmp\$n.iso", '') }
  Open-App "$tmp\SharpWindow.exe"; Set-Tamanho 1180 760; Click-Id "Win$Windows"; Click-Id 'BtProximo'; Click-Id 'BtProximo'
  foreach ($n in $esperado.Keys) {
    $titulo = Set-Iso "$tmp\$n.iso"; Show-Check "Recusa: $titulo" ($titulo -eq $esperado[$n] -and (Get-Txt 'IsoTexto') -notlike 'Detalhe*' -and -not (Find-Id 'BtProximo').Current.IsEnabled) (Get-Txt 'IsoTexto')
    if ($n -in 'versao', 'trocada', 'corrompida') { Save-Foto "$Fotos\7-recusa-$n.png" }; Click-Id 'BtTrocar'
  }
  foreach ($n in 'espaco', 'falha') {
    [void](Set-Iso "$tmp\$n.iso"); Click-Id 'BtProximo'; for ($i = 0; $i -lt 60 -and (Get-Txt 'Porcento') -ne 'Parou'; $i++) { Start-Sleep -Milliseconds 300 }
    Show-Check "Falha explicada: $(Get-Txt 'MontaSub')" ((Get-Txt 'MontaTitulo') -like 'Não deu*' -and (Get-Txt 'MontaSub') -notlike '*Detalhe*'); Save-Foto "$Fotos\8-$n.png"; Click-Id 'BtVoltar'; Click-Id 'BtTrocar'
  }
  [void](Set-Iso "$tmp\lenta.iso"); Click-Id 'BtProximo'; Start-Sleep 3; Click-Id 'BtTema'; Save-Foto "$Fotos\8-montando-outro-tema.png"; Click-Id 'BtTema'; Click-Id 'BtVoltar'; Show-Check 'Cancelar volta para a ISO' ([bool](Wait-El 'Find-Id' 'BtTrocar')); Click-Id 'BtTrocar'
  [void](Set-Iso "$tmp\certa.iso"); Click-Id 'BtProximo'; for ($i = 0; $i -lt 60 -and -not (Find-Id 'BtPasta'); $i++) { Start-Sleep -Milliseconds 300 }
  Show-Check 'Chega ao fim' ([bool](Find-Id 'BtPasta')); foreach ($t in @(1180, 760), @(780, 540), @(1366, 728)) { Set-Tamanho $t[0] $t[1]; Save-Foto "$Fotos\9-pronto-$($t[0]).png" }
  Show-Check 'Fecha sozinho' (Close-App)
} finally { Stop-App; Start-Sleep -Milliseconds 300; Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue }
if ($script:falhas) { "$($script:falhas) teste(s) falharam."; exit 1 } else { 'Todos os testes passaram.' }
