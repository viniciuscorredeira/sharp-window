# VerificarEdge.ps1
# Confere, item por item, o Microsoft Edge configurado pelo Windows Clean (F-085, F-126, F-193 e F-200 a F-205).
# So le: nao muda nada no PC. Nao precisa de administrador; rode na conta que usa o Edge.
# Antes, abra o Edge uma vez com internet e espere 1 minuto: e quando ele baixa o uBlock Origin Lite.
#   powershell.exe -ExecutionPolicy Bypass -File .\VerificarEdge.ps1
# -ChavePoliticas existe so para testar este script com uma chave de registro descartavel.
param([string]$ChavePoliticas = 'HKLM:\SOFTWARE\Policies\Microsoft\Edge')

# Uma linha por politica travada: Nome=valor|o que significa. O CriarIsoVerificador.ps1 confere
# se esta lista e igual a do 3-fontes\Sistema-Extra.cmd.
$grupos = [ordered]@{
'Sem IA (F-200)' = @'
HubsSidebarEnabled=0|Barra lateral desligada
StandaloneHubsSidebarEnabled=0|Barra lateral avulsa desligada
Microsoft365CopilotChatIconEnabled=0|Sem icone do Copilot
CopilotPageContext=0|Copilot nao le a pagina
EdgeEntraCopilotPageContext=0|Copilot nao le a pagina (conta de empresa)
CopilotNewTabPageEnabled=0|Nova guia sem Copilot
NewTabPageBingChatEnabled=0|Nova guia sem Bing Chat
ComposeInlineEnabled=0|Sem escrita com IA
GenAILocalFoundationalModelSettings=1|Modelo de IA local nao e baixado
BuiltInAIAPIsEnabled=0|Sites sem acesso a IA local
AIGenThemesEnabled=0|Sem temas feitos por IA
EdgeHistoryAISearchEnabled=0|Historico sem busca por IA
RemixAvailability=0|Sem Remix
TabServicesEnabled=0|Sem sugestao de agrupar abas
EdgeAutofillMlEnabled=0|Preenchimento sem IA na nuvem
ShareBrowsingHistoryWithCopilotSearchAllowed=0|Historico fora da busca do Copilot
'@
'Desempenho (F-202, F-085)' = @'
BackgroundModeEnabled=0|Nao continua rodando depois de fechado
StartupBoostEnabled=0|Sem pre-carga
LaunchEdgeOnWindowsStartupEnabled=0|Nao abre com o Windows
SleepingTabsEnabled=1|Abas paradas dormem
SleepingTabsTimeout=300|Abas dormem apos 5 minutos
IntensiveWakeUpThrottlingEnabled=1|Abas de fundo gastam menos CPU
HardwareAccelerationModeEnabled=1|Aceleracao de hardware ligada
AutoplayAllowed=0|Video automatico limitado
SearchbarAllowed=0|Sem barra de pesquisa na area de trabalho
SearchbarIsEnabledOnStartup=0|Barra de pesquisa nao abre com o Windows
'@
'Limpeza (F-202, F-126)' = @'
EdgeShoppingAssistantEnabled=0|Sem assistente de compras
AutofillMembershipsEnabled=0|Sem cartoes de fidelidade
ShowMicrosoftRewards=0|Sem Microsoft Rewards
AllowSurfGame=0|Sem jogo do surf
EdgeWorkspacesEnabled=0|Sem Workspaces
SplitScreenEnabled=0|Sem tela dividida
EdgeEDropEnabled=0|Sem Drop
ConfigureShare=1|Sem botao Compartilhar
EdgeSidebarCustomizeEnabled=0|Sem personalizacao da barra lateral
EdgeOpenInSidebarEnabled=0|Sem abrir na barra lateral
SearchInSidebarEnabled=2|Sem pesquisa na barra lateral
VisualSearchEnabled=0|Sem pesquisa visual em imagens
QuickSearchShowMiniMenu=0|Sem mini menu ao selecionar texto
SharedLinksEnabled=0|Sem links compartilhados do Office
NewTabPageAppLauncherEnabled=0|Nova guia sem apps do Office
FamilySafetySettingsEnabled=0|Sem pagina Familia
ShowAcrobatSubscriptionButton=0|Sem oferta do Acrobat
ShowPDFDefaultRecommendationsEnabled=0|Sem pedido para ser o leitor de PDF
UploadFromPhoneEnabled=0|Sem envio pelo celular
NewTabPageContentEnabled=0|Nova guia sem noticias
NewTabPageHideDefaultTopSites=1|Nova guia sem sites sugeridos
NewTabPageAllowedBackgroundTypes=3|Nova guia sem imagem de fundo
AddressBarTrendingSuggestEnabled=0|Barra de endereco sem assuntos em alta
ShowRecommendationsEnabled=0|Sem recomendacoes
SpotlightExperiencesAndRecommendationsEnabled=0|Sem destaques e sugestoes
MicrosoftEdgeInsiderPromotionEnabled=0|Sem propaganda do Edge Insider
DefaultBrowserSettingsCampaignEnabled=0|Sem campanha de navegador padrao
PinBrowserEssentialsToolbarButton=0|Sem botao Informacoes essenciais
ExtensionsPerformanceDetectorEnabled=0|Sem aviso de extensao lenta
PinningWizardAllowed=0|Sem assistente de fixar sites
InAppSupportEnabled=0|Sem suporte dentro do app
GuidedSwitchEnabled=0|Sem sugestao de trocar de perfil
UserFeedbackAllowed=0|Sem pedido de opiniao
HideFirstRunExperience=1|Sem tela de boas-vindas
AutoImportAtFirstRun=4|Sem importacao automatica
'@
'Conta (F-203)' = @'
BrowserSignin=0|Login no navegador bloqueado
ImplicitSignInEnabled=0|Sem login automatico
'@
'Privacidade (F-204)' = @'
DiagnosticData=0|Dados de diagnostico desligados
UrlDiagnosticDataEnabled=0|Nao envia enderecos visitados
Edge3PSerpTelemetryEnabled=0|Nao envia pesquisas de outros buscadores
LocalBrowserDataShareEnabled=0|Historico fora da pesquisa do Windows
MicrosoftEditorProofingEnabled=0|Corretor nao envia texto para a nuvem
MicrosoftEditorSynonymsEnabled=0|Sem sinonimos da nuvem
TextPredictionEnabled=0|Sem previsao de texto
ExperimentationAndConfigurationServiceControl=1|Sem experimentos da Microsoft
PersonalizationReportingEnabled=0|Historico nao vira propaganda
AlternateErrorPagesEnabled=0|Paginas de erro sem servico web
ResolveNavigationErrorsUseWebService=0|Erros de conexao sem servico web
ConfigureDoNotTrack=1|Nao rastrear ligado
TrackingPrevention=2|Prevencao de rastreamento Equilibrada
'@
}

$script:total = 0; $script:falhas = New-Object Collections.ArrayList
function Show-Check($nome, $ok, $detalhe) {
  $script:total++
  if (-not $ok) { [void]$script:falhas.Add($nome) }
  '{0,-52} {1}' -f $nome, $(if ($ok) { 'OK' } else { "<<< FALHOU $detalhe" })
}
function Get-Reg($p, $n) { (Get-ItemProperty -LiteralPath $p -Name $n -ErrorAction SilentlyContinue).$n }

$app = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths\msedge.exe'
$exe = "$(Get-Reg $app '(default)')"
$versao = if ($exe -and (Test-Path -LiteralPath $exe)) { (Get-Item -LiteralPath $exe).VersionInfo.ProductVersion }
"Microsoft Edge $versao"
''
'--- Programa'
Show-Check 'Edge instalado' ([bool]$versao)
$cliente = 'HKLM:\SOFTWARE\WOW6432Node\Microsoft\EdgeUpdate\Clients\{F3017226-FE2A-4295-8BDF-00C3A9A7E4C5}'
Show-Check 'WebView2 instalado (usado por outros apps)' ([bool](Get-Reg $cliente 'pv'))
$svc = Get-Service edgeupdate -ErrorAction SilentlyContinue
$bloqueio = @(Get-Item -LiteralPath 'HKLM:\SOFTWARE\Policies\Microsoft\EdgeUpdate' -ErrorAction SilentlyContinue | ForEach-Object { $k = $_; $k.GetValueNames() | Where-Object { $_ -match '^Update(Default|\{)' -and $k.GetValue($_) -eq 0 } })
Show-Check 'Atualizacao do Edge nao bloqueada' ($svc -and $svc.StartType -ne 'Disabled' -and $bloqueio.Count -eq 0)
$auto = @((Get-Item -LiteralPath 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run' -ErrorAction SilentlyContinue).Property | Where-Object { $_ -like 'MicrosoftEdgeAutoLaunch*' })
Show-Check 'Fora da inicializacao do Windows' ($auto.Count -eq 0)
$icones = @([Environment]::GetFolderPath('Desktop'), [Environment]::GetFolderPath('CommonDesktopDirectory') | Where-Object { $_ -and (Test-Path -LiteralPath (Join-Path $_ 'Microsoft Edge.lnk')) })
Show-Check 'Sem icone na area de trabalho (F-042)' ($icones.Count -eq 0)
$sessao = (Get-Process -Id $PID).SessionId
$proc = @(Get-Process msedge -ErrorAction SilentlyContinue | Where-Object { $_.SessionId -eq $sessao })
if ($proc | Where-Object { $_.MainWindowHandle -ne 0 }) { '{0,-52} {1}' -f 'Nao fica rodando depois de fechado', 'NAO TESTADO (feche o Edge e rode de novo)' }
else { Show-Check 'Nao fica rodando depois de fechado' ($proc.Count -eq 0) "($($proc.Count) processos)" }

$conhecidas = @('ManagedSearchEngines')
foreach ($g in $grupos.Keys) {
  ''
  "--- $g"
  foreach ($linha in ($grupos[$g] -split '\r?\n')) {
    $regra, $texto = $linha.Trim() -split '\|', 2
    $n, $v = $regra -split '=', 2
    $conhecidas += $n
    $atual = Get-Reg $ChavePoliticas $n
    Show-Check $texto ("$atual" -eq $v) "$n = $(if ($null -eq $atual) { 'ausente' } else { $atual }), esperado $v"
  }
}

''
'--- Pesquisa (F-201, F-193)'
$g = try { @("$(Get-Reg $ChavePoliticas 'ManagedSearchEngines')" | ConvertFrom-Json -ErrorAction Stop | ForEach-Object { $_ }) | Where-Object { $_.is_default } } catch { }
Show-Check 'Google e o buscador padrao' ("$($g.search_url)" -like 'https://www.google.com/search?q=*')
Show-Check 'Sugestoes vem do Google' ("$($g.suggest_url)" -like 'https://www.google.com/complete/search*')
Show-Check 'Sugestoes ligadas (a pessoa pode desligar)' ((Get-Reg "$ChavePoliticas\Recommended" 'SearchSuggestEnabled') -eq 1)

''
'--- Extensoes (F-205)'
$lista = Get-Item -LiteralPath "$ChavePoliticas\ExtensionInstallForcelist" -ErrorAction SilentlyContinue
$ids = @(if ($lista) { $lista.GetValueNames() | ForEach-Object { ("$($lista.GetValue($_))" -split ';')[0] } })
$dados = Join-Path $env:LOCALAPPDATA 'Microsoft\Edge\User Data'
$perfis = @(Get-ChildItem -LiteralPath $dados -Directory -ErrorAction SilentlyContinue | Where-Object { $_.Name -eq 'Default' -or $_.Name -like 'Profile *' })
Add-Type -AssemblyName System.Web.Extensions
$js = New-Object Web.Script.Serialization.JavaScriptSerializer; $js.MaxJsonLength = [int]::MaxValue; $js.RecursionLimit = 1000
# Devolve $true se o Edge anotou que a extensao esta desligada neste perfil
function Test-Desligada($perfil, $id) {
  foreach ($f in 'Secure Preferences', 'Preferences') {
    $c = Join-Path $perfil.FullName $f
    if (-not (Test-Path -LiteralPath $c)) { continue }
    try { $e = $js.DeserializeObject([IO.File]::ReadAllText($c))['extensions']['settings'][$id] } catch { continue }
    if ($null -eq $e) { continue }
    if ($e.ContainsKey('state') -and "$($e['state'])" -eq '0') { return $true }
    if ($e.ContainsKey('disable_reasons') -and @($e['disable_reasons'] | Where-Object { "$_" -ne '0' }).Count) { return $true }
  }
  return $false
}
if (-not $perfis) { '   O Edge ainda nao foi aberto nesta conta: abra uma vez com internet, espere 1 minuto e rode de novo.' }
$ubo = 'cimighlppcgcoapaliogpjjdehbnofhn'; $fluent = 'hcohjkajcimobdddlnfnfhdfnbapondc'
function Get-PerfisCom($id) { @($perfis | Where-Object { Get-ChildItem -Path (Join-Path $_.FullName "Extensions\$id\*\manifest.json") -ErrorAction SilentlyContinue }) }
Show-Check 'uBlock Origin Lite: instalacao automatica' ($ids -contains $ubo)
$com = @(Get-PerfisCom $ubo)
Show-Check 'uBlock Origin Lite: instalado de verdade' ($perfis.Count -gt 0 -and $com.Count -eq $perfis.Count) "(em $($com.Count) de $($perfis.Count) perfis)"
if ($com) { Show-Check 'uBlock Origin Lite: ligado' (-not ($com | Where-Object { Test-Desligada $_ $ubo })) '(desligado em edge://extensions)' }
# Opcional: o Edge bloqueia a instalacao automatica de extensao que troca a nova guia; por isso ha um atalho para a loja
Show-Check 'Fluent New Tab: fora da instalacao automatica' ($ids -notcontains $fluent)
$comFluent = @(Get-PerfisCom $fluent)
if ($comFluent | Where-Object { Test-Desligada $_ $fluent }) { '   Fluent New Tab: instalada, mas DESLIGADA (o Edge desliga ao instalar: ligue em edge://extensions)' }
elseif ($comFluent) { '   Fluent New Tab: instalada pela pessoa e ligada' }
else {
  Show-Check 'Fluent New Tab: atalho opcional pronto' (Test-Path -LiteralPath (Join-Path ([Environment]::GetFolderPath('Desktop')) 'Instalar Fluent New Tab.lnk')) '(normal se voce apagou o atalho)'
}

$chave = Get-Item -LiteralPath $ChavePoliticas -ErrorAction SilentlyContinue
$outras = @(if ($chave) { $chave.GetValueNames() | Where-Object { $_ -and $_ -notin $conhecidas } })
if ($outras) { ''; "Politicas que nao sao do Windows Clean (so informacao): $($outras -join ', ')" }
''
"RESULTADO: $($script:total - $script:falhas.Count) de $($script:total) OK"
if ($script:falhas.Count) { 'Falharam:'; $script:falhas | ForEach-Object { "  - $_" } }
''
'Para ver o que o proprio Edge aceitou, abra edge://policy: a coluna Status deve mostrar OK em todas.'
