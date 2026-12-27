# AtualizarEdge.ps1 - atualiza o Edge antigo que vem na ISO do Windows 10 (revisao 6, 27/12/2026).
# A ISO 22H2 traz o Edge 92 (2021), e o uBlock Origin Lite exige pelo menos o 128. Sem isto a extensao so
# aparece quando o Edge se atualiza por conta propria.
# Roda pela tarefa agendada "AtualizarEdge" (SYSTEM), logo no primeiro logon e a cada vez que o PC liga, ate dar
# certo. Usa so o atualizador oficial que ja vem com o Edge (MicrosoftEdgeUpdate.exe): nada e baixado por fora.
# Espera a internet, atualiza, confere a versao e apaga a propria tarefa. Desiste depois de 5 tentativas com
# internet (o Edge continua se atualizando sozinho, no ritmo dele). Nao fecha o Edge: se ele estiver aberto, a
# versao nova vale quando for reaberto.
$pasta   = 'C:\ProgramData\AtualizarEdge'
$tarefa  = 'AtualizarEdge'
$minimo  = 128
$cliente = 'HKLM:\SOFTWARE\WOW6432Node\Microsoft\EdgeUpdate\Clients\{56EB18F8-B008-4CBD-B6D2-8C97FE7E9062}'
$updater = "${env:ProgramFiles(x86)}\Microsoft\EdgeUpdate\MicrosoftEdgeUpdate.exe"
$log     = Join-Path $pasta 'AtualizarEdge.log'
$contador = Join-Path $pasta 'tentativas.txt'

function Write-Log($texto) { Add-Content -LiteralPath $log -Value "$(Get-Date -Format 'dd/MM/yyyy HH:mm:ss') $texto" -Encoding ASCII }
function Get-VersaoEdge { "$((Get-ItemProperty -Path $cliente -Name pv -ErrorAction SilentlyContinue).pv)" }
function Test-Atualizado { $v = Get-VersaoEdge; ($v -match '^(\d+)\.') -and ([int]$Matches[1] -ge $minimo) }
function Test-Internet {
    try { (Invoke-WebRequest -Uri 'http://www.msftconnecttest.com/connecttest.txt' -UseBasicParsing -TimeoutSec 10).Content -like 'Microsoft Connect Test*' }
    catch { $false }
}
function Remove-Tarefa { Unregister-ScheduledTask -TaskName $tarefa -Confirm:$false -ErrorAction SilentlyContinue }

if (Test-Atualizado) { Write-Log "Edge $(Get-VersaoEdge): ja serve, nada a fazer"; Remove-Tarefa; exit 0 }
Write-Log "Edge $(Get-VersaoEdge): antigo; esperando a internet"
while (-not (Test-Internet)) { Start-Sleep -Seconds 20 }

$n = 0
if (Test-Path -LiteralPath $contador) { $n = [int](Get-Content -LiteralPath $contador -TotalCount 1) }
$n++
Set-Content -LiteralPath $contador -Value $n -Encoding ASCII

# O atualizador antigo primeiro atualiza a si mesmo e so depois o Edge: por isso as rodadas.
$fim = (Get-Date).AddMinutes(45)
$rodada = 0
while (-not (Test-Atualizado) -and (Get-Date) -lt $fim) {
    $rodada++
    if (-not (Test-Path -LiteralPath $updater)) { Write-Log "Atualizador nao encontrado: $updater"; break }
    try {
        $p = Start-Process -FilePath $updater -ArgumentList '/silent /install "appguid={56EB18F8-B008-4CBD-B6D2-8C97FE7E9062}&appname=Microsoft%20Edge&needsadmin=True"' -PassThru -WindowStyle Hidden -ErrorAction Stop
        $null = $p.Handle
        if ($p.WaitForExit(900000)) { Write-Log "Rodada ${rodada}: atualizador terminou com codigo $($p.ExitCode)" }
        else { Write-Log "Rodada ${rodada}: atualizador passou de 15 min; conferindo a versao" }
    } catch { Write-Log "Rodada ${rodada}: falhou ao abrir o atualizador: $($_.Exception.Message)" }
    # O atualizador pode terminar antes da instalacao: espera ate 2 min pela versao nova
    for ($i = 0; $i -lt 12 -and -not (Test-Atualizado); $i++) { Start-Sleep -Seconds 10 }
}

if (Test-Atualizado) { Write-Log "Pronto: Edge $(Get-VersaoEdge)"; Remove-Tarefa; exit 0 }
if ($n -ge 5) { Write-Log "Desistindo depois de $n tentativas; o Edge segue se atualizando sozinho"; Remove-Tarefa; exit 0 }
Write-Log "Ainda no Edge $(Get-VersaoEdge); nova tentativa quando o PC ligar ($n de 5)"
exit 1
