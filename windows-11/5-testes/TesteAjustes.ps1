# TesteAjustes.ps1
# Testa o 6-montador\Aplicar-Ajustes.ps1: cada item desligado sozinho, cada grupo, tudo desligado e combinacoes sorteadas.
# Confere o XML gerado; nao prova o resultado no Windows instalado (isso so a VM responde).
#   .\TesteAjustes.ps1                      -> todos os testes
#   .\TesteAjustes.ps1 -Residuo C:\r.txt    -> grava tambem o que sobra dos scripts com tudo desligado, para revisao
#   .\TesteAjustes.ps1 -Windows 10          -> a lista e o XML do Windows 10
param([ValidateSet('11', '10')][string]$Windows = '11', [string]$Residuo, [int]$Sorteios = 40)
$ErrorActionPreference = 'Stop'
$S = Split-Path -Parent $MyInvocation.MyCommand.Path
$motor = Join-Path $S '..\6-montador\Aplicar-Ajustes.ps1'
$m = Join-Path $S "..\..\windows-$Windows\6-montador"
$base = Join-Path $m 'autounattend-montador.xml'
$lista = Join-Path $m 'ajustes.json'
$cat = [IO.File]::ReadAllText($lista) | ConvertFrom-Json
$T = Join-Path ([IO.Path]::GetTempPath()) "teste ajustes [$PID]"; [void][IO.Directory]::CreateDirectory($T)
$script:falhas = 0
function Show-Check($nome, $ok, $detalhe) { if ($ok) { "OK      $nome" } else { $script:falhas++; "FALHOU  $nome $detalhe" } }
function Invoke-Motor($ids) { $o = Join-Path $T 'x.xml'; try { & $motor -Desligar $ids -Xml $base -Ajustes $lista -Out $o | Out-Null; [pscustomobject]@{ Erro = ''; Xml = [IO.File]::ReadAllText($o) } } catch { [pscustomobject]@{ Erro = $_.Exception.Message; Xml = '' } } }
function Get-Scripts($xml) {
  $d = New-Object Xml.XmlDocument; $d.LoadXml($xml); $h = @{}
  foreach ($f in $d.GetElementsByTagName('File')) { $h[(Split-Path -Leaf $f.GetAttribute('path'))] = $f.InnerText }
  if ($h['unattend-03.ps1'] -match "PosInternet\.ps1"", \[Convert\]::FromBase64String\('([^']+)'") { $h['PosInternet.ps1'] = [Text.Encoding]::UTF8.GetString([Convert]::FromBase64String($Matches[1])); $h['unattend-03.ps1'] = $h['unattend-03.ps1'].Replace($Matches[1], '') }
  $h
}
try {
  $todos = @($cat.grupos | ForEach-Object { $_.itens } | ForEach-Object id)
  $o = Join-Path $T 'igual.xml'; & $motor -Xml $base -Ajustes $lista -Out $o | Out-Null
  Show-Check 'Nada desligado: XML identico ao original' ((Get-FileHash -LiteralPath $o).Hash -eq (Get-FileHash -LiteralPath $base).Hash)
  Show-Check 'Item desconhecido e recusado' ((Invoke-Motor @('NaoExiste')).Erro -like '*desconhecido*')

  $antes = Get-Scripts ([IO.File]::ReadAllText($base)); $ruins = @()
  foreach ($g in $cat.grupos) { foreach ($i in $g.itens) {
    $r = Invoke-Motor @($i.id)
    if ($r.Erro) { $ruins += "$($i.id): $($r.Erro)"; continue }
    # So os arquivos citados nas regras podem mudar, e todos eles precisam mudar
    $depois = Get-Scripts $r.Xml
    $mudou = @($antes.Keys | Where-Object { $antes[$_] -cne $depois[$_] } | Sort-Object); $esperado = @($i.regras.arquivo | Sort-Object -Unique)
    if (($mudou -join ',') -ne ($esperado -join ',')) { $ruins += "$($i.id): mudou [$mudou], esperado [$esperado]" }
  } }
  Show-Check "Cada um dos $($todos.Count) itens desligado sozinho" ($ruins.Count -eq 0) ("`n  " + ($ruins -join "`n  "))
  $ruins = @(foreach ($g in $cat.grupos) { $r = Invoke-Motor @($g.itens.id); if ($r.Erro) { "$($g.id): $($r.Erro)" } })
  Show-Check "Cada um dos $($cat.grupos.Count) grupos desligado" ($ruins.Count -eq 0) ("`n  " + ($ruins -join "`n  "))
  $r = Invoke-Motor $todos; Show-Check 'Tudo desligado' ($r.Erro -eq '') $r.Erro
  $base1 = 'CreateEventSource', 'WriteEntry', "'UnlockStartLayout' -Xml", 'GetComputerName.ps1', 'BypassNRO', "Set-Culture -CultureInfo 'pt-BR'", 'Set-WinHomeLocation', 'UserOnce.ps1', 'InitialKeyboardIndicators', 'LockedStartLayout=0', 'Register-ScheduledTask -TaskName ''PosFormatacao''', 'Unregister-ScheduledTask', 'maxpwage'
  $tudo = if ($r.Erro) { '' } else { (Get-Scripts $r.Xml).Values -join "`n" }
  $perdidas = @($base1 | Where-Object { $tudo.IndexOf($_) -lt 0 })
  Show-Check 'Tudo desligado: pecas de base continuam no XML' ($perdidas.Count -eq 0) ($perdidas -join ', ')
  if ($Residuo -and -not $r.Erro) { $h = Get-Scripts $r.Xml; [IO.File]::WriteAllText($Residuo, (($h.Keys | Sort-Object | ForEach-Object { "######## $_`r`n$($h[$_])" }) -join "`r`n")) }
  $sorte = New-Object Random 26; $ruins = @()
  for ($n = 0; $n -lt $Sorteios; $n++) {
    $ids = @($todos | Where-Object { $sorte.NextDouble() -lt 0.5 }); $r = Invoke-Motor $ids
    if ($r.Erro) { $ruins += "$($r.Erro) [$ids]" } elseif ($r.Xml -cne (Invoke-Motor @($ids | Sort-Object { $sorte.Next() })).Xml) { $ruins += "a ordem mudou o resultado [$ids]" }
  }
  Show-Check "$Sorteios combinacoes sorteadas, em qualquer ordem" ($ruins.Count -eq 0) ("`n  " + ($ruins -join "`n  "))
  $func = [IO.File]::ReadAllText((Join-Path $S '..\..\FUNCIONALIDADES.md'))
  $sem = @($cat.grupos.itens | ForEach-Object { $_.f -split ', ' } | Where-Object { $func -notmatch "\| $_ \|" } | Select-Object -Unique)
  Show-Check 'Todo item aponta para uma funcionalidade documentada' ($sem.Count -eq 0) ($sem -join ', ')
  Show-Check "A lista e do Windows $Windows" ($cat.windows -eq $Windows)
  $semPar = @($cat.grupos.itens | Where-Object { $_.precisa -and $_.precisa -notin $todos } | ForEach-Object id); Show-Check 'Todo "precisa" aponta para um item que existe' ($semPar.Count -eq 0) ($semPar -join ', ')
  foreach ($d in $cat.dependencias) { if ($d.quando_fica -notin $todos -or $d.quando_sai -notin $todos) { Show-Check "Dependencia $($d.quando_fica)" $false } }
} finally { Remove-Item -LiteralPath $T -Recurse -Force -ErrorAction SilentlyContinue }
if ($script:falhas) { "$($script:falhas) teste(s) falharam."; exit 1 } else { 'Todos os testes passaram.' }
