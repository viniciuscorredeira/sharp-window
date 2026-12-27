# TesteApp.ps1 - abre o SharpWindow.exe, usa as telas (Robo.ps1) e fotografa cada uma.
#   .\TesteApp.ps1                                     -> telas, chaves e tamanhos de janela (menos de um minuto)
#   .\TesteApp.ps1 -Iso C:\ISOs\Windows11.iso          -> tambem confere a ISO oficial
#   .\TesteApp.ps1 -IsoErrada C:\ISOs\Windows10.iso    -> tambem confere a recusa de outra versao
#   ... -Destino C:\x\nova.iso -CancelarEm 93         -> cancela quando chegar nessa porcentagem e procura sobras
#   .\TesteApp.ps1 -Iso ... -Destino C:\x\nova.iso     -> tambem monta uma ISO personalizada de verdade (alguns minutos)
#   ... -Windows 10                                  -> os mesmos testes com o Windows 10 (a -IsoErrada passa a ser a do Windows 11)
param([ValidateSet('11', '10')][string]$Windows = '11', [string]$Exe, [string]$Fotos, [string]$Iso, [string]$IsoErrada, [string]$Destino, [string[]]$Desligar = @('Aplicativos do Xbox', 'Microsoft Store'), [int]$CancelarEm)
$ErrorActionPreference = 'Stop'
$S = Split-Path -Parent $MyInvocation.MyCommand.Path
if (-not $Exe) { $Exe = Join-Path $S 'saida\SharpWindow.exe' }
if (-not $Fotos) { $Fotos = Join-Path $S "saida\fotos$(if ($Windows -eq '10') { '-w10' })" }
[void][IO.Directory]::CreateDirectory($Fotos)
. (Join-Path $S 'Robo.ps1')
function Foto($n) { Save-Foto (Join-Path $Fotos "$n.png") }
function Get-Totais { ((Get-Txt 'NRem'), (Get-Txt 'NAju'), (Get-Txt 'NIns')) -join ',' }
Open-App $Exe
try {
  Set-Tamanho 1180 760; Foto '1-windows'
  # trocar de Windows troca a lista, e cada um guarda as suas escolhas
  $outro = if ($Windows -eq '10') { '11' } else { '10' }; Click-Id "Win$outro"; Click-Id 'BtProximo'; Show-Check "Lista do Windows $outro" ((Get-Txt 'T1') -eq "O que muda no Windows $outro"); Click-Id 'ModoLivre'; Click-Grupo 'Microsoft Store'; Click-Nome 'Remover: Microsoft Store'; Click-Id 'BtVoltar'
  Click-Id "Win$Windows"; Foto '1-windows-escolhido'; Click-Id 'BtProximo'; Click-Id 'ModoTotal'; Foto '2-limpeza-total'; $cheio = Get-Totais
  Show-Check "Lista do Windows $Windows, $cheio" ((Get-Txt 'T1') -eq "O que muda no Windows $Windows" -and (Get-Txt 'ResumoModo') -eq "Windows $Windows Pro, limpeza total")
  Click-Id 'BtVoltar'; Click-Id "Win$outro"; Click-Id 'BtProximo'; Click-Id 'ModoLivre'; Show-Check "Windows $outro guardou a escolha" ((Get-Txt 'ResumoModo') -like '*personalizado'); Click-Id 'BtRestaurar'; Click-Id 'BtVoltar'
  Click-Id "Win$Windows"; Click-Id 'BtProximo'; Show-Check "Windows $Windows continua com tudo ligado" ((Get-Totais) -eq $cheio) (Get-Totais); Click-Id 'ModoTotal'
  Show-Check 'Limpeza total nao mostra chaves' (-not (Find-Nome 'Remover grupo: Microsoft Store'))
  Show-Check 'Abas com a quantidade' ((Get-Txt 'AbaRemover'), (Get-Txt 'AbaAjustar'), (Get-Txt 'AbaInstalar') -join '|' -replace '[^\d|]' -eq ($cheio -replace ',', '|')) (Get-Txt 'AbaRemover')
  Click-Id 'AbaInstalar'; Show-Check 'Aba Instalados' ([bool](Find-Grupo 'Bloqueador de anúncios') -and -not (Find-Grupo 'Xbox')); Click-Id 'AbaContinua'; Foto '2-continuam-iguais'; Click-Id 'AbaRemover'
  Click-Id 'ModoLivre'; Click-Grupo 'Microsoft Store'; Click-Nome 'Remover grupo: Microsoft Store'
  Show-Check 'Personalizar desliga o grupo' ((Get-Chave 'Remover grupo: Microsoft Store') -eq 'Off' -and (Get-Chave 'Remover: Microsoft Store') -eq 'Off')
  Click-Nome 'Remover grupo: Microsoft Store'
  Click-Grupo 'Xbox'; Click-Nome 'Remover: Aplicativos do Xbox'
  # no Windows 10 o grupo do Xbox tem um item so
  $meio = 'Xbox'; if ($Windows -eq '10') { $meio = 'Suporte e extras'; Click-Grupo $meio; Click-Nome 'Remover: Dicas' }
  Show-Check 'Item desligado deixa o grupo pela metade' ((Get-Chave "Remover grupo: $meio") -eq 'Indeterminate')
  Show-Check 'Avisa que o Xbox depende da Store' ((Get-Txt 'DicaTexto') -like '*depende da Microsoft Store*'); Foto '3-personalizar'
  Click-Id 'DicaBotao'; Show-Check 'Botao do aviso mantem a Store' ((Get-Chave 'Remover: Microsoft Store') -eq 'Off' -and -not (Get-Txt 'DicaTexto'))
  Show-Check 'Rodape diz personalizado' ((Get-Txt 'ResumoModo') -like '*personalizado')
  if ($Windows -eq '10') {
  Set-Txt 'Busca' 'edge atualizado'; Click-Id 'AbaAjustar'; Click-Nome 'Ajustar: Edge atualizado sozinho'; Set-Txt 'Busca' 'ublock'; Click-Id 'AbaInstalar'; Show-Check 'Sem o Edge atualizado, o uBlock sai junto' ((Get-Chave 'Incluir: uBlock Origin Lite') -eq 'Off')
  Click-Nome 'Incluir: uBlock Origin Lite'; Set-Txt 'Busca' 'edge atualizado'; Click-Id 'AbaAjustar'; Show-Check 'Ligar o uBlock religa a atualizacao do Edge' ((Get-Chave 'Ajustar: Edge atualizado sozinho') -eq 'On'); Foto '4-busca'
  } else {
  Set-Txt 'Busca' 'dns'; Show-Check 'Busca aponta a aba certa' ((Get-Txt 'SemResultado') -like '*Ajustados*') (Get-Txt 'SemResultado')
  Click-Id 'AbaAjustar'; Click-Nome 'Ajustar: DNS do Google'; Show-Check 'Sem DNS do Google, o DNS criptografado sai junto' ((Get-Chave 'Ajustar: DNS criptografado') -eq 'Off')
  Click-Nome 'Ajustar: DNS criptografado'; Show-Check 'Ligar o criptografado religa o do Google' ((Get-Chave 'Ajustar: DNS do Google') -eq 'On'); Foto '4-busca'
  Set-Txt 'Busca' 'google  DNS'; Show-Check 'Busca acha palavras fora de ordem' ([bool](Find-Nome 'Ajustar: DNS do Google'))
  }
  Click-Id 'AbaRemover'; Set-Txt 'Busca' 'clima'; $antes = [int](Get-Txt 'NRem'); Click-Nome 'Remover grupo: Mídia, notícias e jogos simples'; Show-Check 'Com busca, a chave do grupo so muda o que esta na tela' ([int](Get-Txt 'NRem') -eq $antes - 1) (Get-Txt 'NRem')
  Set-Txt 'Busca' ''; Click-Id 'BtRestaurar'; Show-Check 'Restaurar volta a Limpeza total' ((Get-Totais) -eq $cheio) $cheio
  foreach ($n in 0, 100, 50) { (Find-Id 'Corte').GetCurrentPattern([Windows.Automation.RangeValuePattern]::Pattern).SetValue($n); if ($n) { continue }; Foto '5-de-fabrica' }
  Click-Id 'BtTema'; Foto '5-outro-tema'
  # tamanhos: o botao principal e a etapa atual precisam caber sempre
  foreach ($t in @(780, 540), @(1000, 620), @(1092, 614), @(1366, 728), @(1920, 1040)) {
    Set-Tamanho $t[0] $t[1]; Foto "6-tamanho-$($t[0])x$($t[1])"; $j = $jan.Current.BoundingRectangle; $b = (Find-Id 'BtProximo').Current.BoundingRectangle
    Show-Check "Tamanho $($t[0])x$($t[1]): botao dentro da janela" ($b.Right -le $j.Right -and $b.Bottom -le $j.Bottom -and $b.Width -gt 60) "$b"
  }
  Set-Tamanho 1180 760; Click-Id 'BtTema'
  Click-Id 'BtMax'; Start-Sleep -Milliseconds 500; $j = $jan.Current.BoundingRectangle; Add-Type -AssemblyName System.Windows.Forms; $u = [Windows.Forms.Screen]::FromHandle($h).WorkingArea; Foto '6-maximizada'
  Show-Check 'Maximizada respeita a barra de tarefas' ($j.Left -ge $u.Left -and $j.Top -ge $u.Top -and $j.Right -le $u.Right -and $j.Bottom -le $u.Bottom) "$j x $u"; Click-Id 'BtMax'
  foreach ($d in $Desligar) { Set-Txt 'Busca' $d; foreach ($par in @('AbaRemover', 'Remover'), @('AbaAjustar', 'Ajustar'), @('AbaInstalar', 'Incluir')) { Click-Id $par[0]; if (Find-Nome "$($par[1]): $d") { Click-Nome "$($par[1]): $d"; break } } }; Set-Txt 'Busca' ''
  Click-Id 'BtVoltar'; Set-Tamanho 780 540; Foto '1-windows-780'; Set-Tamanho 1180 760; Click-Id 'BtProximo'
  Click-Id 'BtProximo'; Foto '7-iso'; Show-Check 'Nao monta sem ISO' (-not (Find-Id 'BtProximo').Current.IsEnabled)
  if ($IsoErrada) { $t = Set-Iso $IsoErrada; Foto '7-iso-errada'; Show-Check "Recusa a ISO errada: $t - $(Get-Txt 'IsoDetalhe')" ($t -like 'Esta ISO*' -and -not (Find-Id 'BtProximo').Current.IsEnabled); Click-Id 'BtTrocar' }
  if ($Iso) {
    $t = Set-Iso $Iso; Foto '7-iso-certa'; Show-Check "ISO: $t - $(Get-Txt 'IsoDetalhe')" ($t -eq 'Sua ISO passou em tudo' -and (Find-Id 'BtProximo').Current.IsEnabled)
    if ($Destino) {
      Set-Dialogo 'BtDestino' $Destino; $onde = (Find-Id 'Destino').Current.HelpText; Show-Check 'Pasta de destino escolhida' ($onde -eq $Destino) $onde
      $t0 = Get-Date; Click-Id 'BtProximo'
      if ($CancelarEm) {
        for ($i = 0; $i -lt 3000 -and [int]((Get-Txt 'Porcento') -replace '\D') -lt $CancelarEm; $i++) { Start-Sleep -Milliseconds 200 }; $em = Get-Txt 'Porcento'; Click-Id 'BtVoltar'
        for ($i = 0; $i -lt 60 -and -not (Find-Id 'BtTrocar'); $i++) { Start-Sleep -Milliseconds 500 }; $sobras = @(Get-ChildItem -Path (Split-Path $Destino) -Filter ([IO.Path]::GetFileNameWithoutExtension($Destino) + '*'))
        Show-Check "Cancelar em $em volta para a ISO e nao deixa sobras" ([bool](Find-Id 'BtTrocar') -and -not $sobras.Count) "$sobras"
      }
      else {
        for ($i = 0; $i -lt 1800 -and -not (Find-Id 'BtPasta') -and (Get-Txt 'Porcento') -ne 'Parou'; $i++) { Start-Sleep 1; if ($i -eq 30) { Foto '8-montando' } }
        Foto '9-pronto'; Show-Check ("ISO montada em {0:N0} s" -f ((Get-Date) - $t0).TotalSeconds) ([bool](Find-Id 'BtPasta') -and (Test-Path $Destino)) (Get-Txt 'MontaSub')
        if (Find-Id 'BtPasta') { Click-Id 'BtVoltar'; Click-Id 'BtProximo'; Click-Id 'BtProximo'; Show-Check 'Montar outra ISO recomeca sem ISO' ([bool](Find-Id 'Solta') -and -not (Find-Id 'BtProximo').Current.IsEnabled) }
      }
    }
  }
  $temp = @(Get-ChildItem ([IO.Path]::GetTempPath()) -Directory -Filter 'SharpWindow-*').Count
  Show-Check 'Fecha sozinho' (Close-App)
  if ($Iso) { Show-Check 'Apaga a pasta temporaria ao sair' (@(Get-ChildItem ([IO.Path]::GetTempPath()) -Directory -Filter 'SharpWindow-*').Count -lt $temp) }
} finally { Stop-App }
if ($script:falhas) { "$($script:falhas) teste(s) falharam."; exit 1 } else { 'Todos os testes passaram.' }
