# Motor.ps1 - ponte entre o aplicativo e os scripts do montador. O aplicativo extrai tudo para uma pasta temporaria,
# grava o pedido em pedido.json e le a saida: '#P etapa porcentagem', '#INFO texto', '#OK' ou '#ERRO mensagem'.
$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = New-Object Text.UTF8Encoding($false)
$S = Split-Path -Parent $MyInvocation.MyCommand.Path
function Say($t) { [Console]::Out.WriteLine($t); [Console]::Out.Flush() }
try {
  $p = [IO.File]::ReadAllText((Join-Path $S 'pedido.json')) | ConvertFrom-Json
  $montar = Join-Path $S 'Montar-ISO.ps1'
  if ($p.acao -eq 'conferir') {
    & $montar -IsoOriginal $p.iso -Windows $p.windows -Xml (Join-Path $S 'autounattend-montador.xml') -SoConferir 6>&1 | ForEach-Object { if ("$_" -match ', build \d+') { Say "#INFO $_" } }
  } else {
    $xml = Join-Path $S 'autounattend.xml'
    & (Join-Path $S 'Aplicar-Ajustes.ps1') -Desligar @($p.desligar) -Out $xml | Out-Null
    & $montar -IsoOriginal $p.iso -Windows $p.windows -Saida $p.saida -Sha256 $p.sha256 -Xml $xml -Resumo $p.resumo -Cancelar (Join-Path $S 'cancelar') -Dono $p.dono -Progresso 6>&1 | Out-Null
  }
  Say '#OK'
} catch { Say ('#ERRO ' + ($_.Exception.Message -replace '\r?\n', ' ')); exit 1 }
