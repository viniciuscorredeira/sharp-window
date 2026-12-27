# TesteAtualizarEdge.ps1 - roda a logica REAL do 3-fontes\AtualizarEdge.ps1 com tudo o que e externo simulado.
# Nada e instalado nem alterado no PC: so usa uma pasta temporaria, apagada no fim.
$fonte = Join-Path (Split-Path -Parent $MyInvocation.MyCommand.Path) '..\3-fontes\AtualizarEdge.ps1'
$codigo = [IO.File]::ReadAllText($fonte)
$raiz = Join-Path ([IO.Path]::GetTempPath()) "teste-edge-$PID"
$falhas = 0

function Invoke-Caso($nome, $versoes, $offline, $tentativasAntes, $semAtualizador, $trava, $espVersao, $espRemovida, $espRodadas, $espCodigo) {
    $dir = Join-Path $raiz ([guid]::NewGuid().ToString('N')); [void][IO.Directory]::CreateDirectory($dir)
    if ($tentativasAntes) { Set-Content -LiteralPath "$dir\tentativas.txt" -Value $tentativasAntes }
    if (-not $semAtualizador) { Set-Content -LiteralPath "$dir\updater.exe" -Value 'falso' }
    $c = $codigo.Replace("'C:\ProgramData\AtualizarEdge'", "'$dir'").Replace('"${env:ProgramFiles(x86)}\Microsoft\EdgeUpdate\MicrosoftEdgeUpdate.exe"', "'$dir\updater.exe'")
    if ($c -match 'ProgramData\\|ProgramFiles') { throw 'Substituicao incompleta: caminho real ainda presente' }
    $c = $c -replace '\bexit (\d)', 'return $1'
    $estado = @{ Versoes = @($versoes); Rodadas = 0; Offline = $offline; Relogio = 0; Removida = $false; Trava = $trava }
    $r = & {
        param($c, $estado)
        function Get-ItemProperty { [pscustomobject]@{ pv = $estado.Versoes[[Math]::Min($estado.Rodadas, $estado.Versoes.Count - 1)] } }
        function Invoke-WebRequest { if ($estado.Offline -gt 0) { $estado.Offline--; throw 'sem internet' }; [pscustomobject]@{ Content = 'Microsoft Connect Test' } }
        function Start-Sleep { param($Seconds) $estado.Relogio += $Seconds }
        function Get-Date { param($Format) $d = (Microsoft.PowerShell.Utility\Get-Date).AddSeconds($estado.Relogio); if ($Format) { $d.ToString($Format) } else { $d } }
        function Unregister-ScheduledTask { $estado.Removida = $true }
        function Start-Process {
            $estado.Rodadas++
            $o = [pscustomobject]@{ ExitCode = 0; Handle = 1 }
            $o | Add-Member -MemberType ScriptMethod -Name WaitForExit -Value { param($ms) if ($estado.Trava) { $estado.Relogio += $ms / 1000; return $false }; return $true } -PassThru
        }
        & ([scriptblock]::Create($c))
    } $c $estado
    $final = $estado.Versoes[[Math]::Min($estado.Rodadas, $estado.Versoes.Count - 1)]
    $ok = $final -eq $espVersao -and $estado.Removida -eq $espRemovida -and (& $espRodadas $estado.Rodadas) -and "$(@($r)[-1])" -eq "$espCodigo" -and $estado.Offline -eq 0
    if (-not $ok) { $script:falhas++; "   versao=$final removida=$($estado.Removida) rodadas=$($estado.Rodadas) codigo=$(@($r)[-1])"; Get-Content "$dir\AtualizarEdge.log" -ErrorAction SilentlyContinue }
    '{0,-58} {1}' -f $nome, $(if ($ok) { 'OK' } else { '<<< FALHOU' })
}

$v92 = '92.0.902.67'; $v159 = '159.0.4402.78'
try {
    Invoke-Caso 'Edge ja novo: nao faz nada e se apaga' @($v159) 0 0 $false $false $v159 $true { $args[0] -eq 0 } 0
    Invoke-Caso 'Atualiza na primeira rodada' @($v92, $v159) 0 0 $false $false $v159 $true { $args[0] -eq 1 } 0
    Invoke-Caso 'Atualizador se atualiza antes (duas rodadas)' @($v92, $v92, $v159) 0 0 $false $false $v159 $true { $args[0] -eq 2 } 0
    Invoke-Caso 'Espera a internet chegar' @($v92, $v159) 30 0 $false $false $v159 $true { $args[0] -eq 1 } 0
    Invoke-Caso 'Nao atualiza: tarefa fica para a proxima vez' @($v92) 0 0 $false $false $v92 $false { $args[0] -gt 1 } 1
    Invoke-Caso 'Quinta tentativa sem sucesso: desiste e se apaga' @($v92) 0 4 $false $false $v92 $true { $args[0] -gt 1 } 0
    Invoke-Caso 'Atualizador nao existe: nao trava' @($v92) 0 0 $true $false $v92 $false { $args[0] -eq 0 } 1
    Invoke-Caso 'Atualizador travado: respeita o limite de tempo' @($v92) 0 0 $false $true $v92 $false { $args[0] -in 2, 3 } 1
    Invoke-Caso 'Versao 127 ainda e antiga demais' @('127.0.1.1', '128.0.1.1') 0 0 $false $false '128.0.1.1' $true { $args[0] -eq 1 } 0
    Invoke-Caso 'Versao vazia (registro ausente) conta como antiga' @('', $v159) 0 0 $false $false $v159 $true { $args[0] -eq 1 } 0
} finally { if (Test-Path -LiteralPath $raiz) { Remove-Item -LiteralPath $raiz -Recurse -Force } }
''
if ($falhas) { "$falhas caso(s) falharam."; exit 1 }
'Todos os casos passaram.'
