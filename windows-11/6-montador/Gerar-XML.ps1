# Gerar-XML.ps1
# Gera o autounattend-montador.xml (o XML que vai dentro da ISO) a partir de 4-gerador\base\base-gerada.xml.
# Sai o papel de parede (arte de terceiros) e, no Windows 10, o atalho de ativacao (a base do 11 ja nao o tem).
# Nunca editar o autounattend-montador.xml a mao: mude a base (4-gerador\build.ps1) e rode este script.
#   .\Gerar-XML.ps1                    -> 6-montador\autounattend-montador.xml
#   .\Gerar-XML.ps1 -Windows 10        -> windows-10\6-montador\autounattend-montador.xml
#   .\Gerar-XML.ps1 -Out C:\temp\x.xml -> gera em outro lugar, para comparar antes de substituir
param([ValidateSet('11', '10')][string]$Windows = '11', [string]$Base, [string]$Out)
$ErrorActionPreference = 'Stop'
$S = Split-Path -Parent $MyInvocation.MyCommand.Path
if (-not $Base) { $Base = Join-Path $S "..\..\windows-$Windows\4-gerador\base\base-gerada.xml" }
if (-not $Out) { $Out = Join-Path $S "..\..\windows-$Windows\6-montador\autounattend-montador.xml" }
$Base = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Base)
$Out = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Out)

$bytes = [IO.File]::ReadAllBytes($Base)
if (@($bytes | Where-Object { $_ -gt 127 }).Count) { throw 'A base deveria ser ASCII puro.' }
$x = [Text.Encoding]::ASCII.GetString($bytes)

# Cada trecho precisa existir exatamente uma vez; se o gerador mudar o formato, este script para em vez de errar calado.
$cortes = [ordered]@{
  'arquivo GetWallpaper.ps1' = @('(?s)\t\t<File path="C:\\Windows\\Setup\\Scripts\\GetWallpaper\.ps1">.*?</File>\r?\n', '')
  'arquivo SetWallpaper.ps1' = @('(?s)\t\t<File path="C:\\Windows\\Setup\\Scripts\\SetWallpaper\.ps1">.*?</File>\r?\n', '')
  'gravacao da imagem'       = @('\t\{\r?\n\t\ttry \{\r?\n\t\t  \$bytes = &amp; ''C:\\Windows\\Setup\\Scripts\\GetWallpaper\.ps1'';\r?\n.*WriteAllBytes.*\r?\n\t\t\} catch \{\r?\n\t\t  \$_;\r?\n\t\t\}\r?\n\t\};\r?\n', '')
  'aplicacao no logon'       = @('\t\{\r?\n\t\t&amp; ''C:\\Windows\\Setup\\Scripts\\SetWallpaper\.ps1'';\r?\n\t\};\r?\n', '')
  'opcao no comentario'      = @('WallpaperMode=Script&WallpaperScript=[^&]+', 'WallpaperMode=Default')
}
if ($Windows -eq '10') { $cortes['atalho de ativacao'] = @('(?s)# 5\) Atalho "Ativar o Windows \+ Office".*?(?=# 6\) Atalho opcional)', '') }
foreach ($nome in $cortes.Keys) {
  $re = [regex]$cortes[$nome][0]
  $n = $re.Matches($x).Count
  if ($n -ne 1) { throw "Trecho '$nome' encontrado $n vezes na base (esperado 1)" }
  $x = $re.Replace($x, $cortes[$nome][1])
  "removido: $nome"
}

# Conferencias antes de gravar
$doc = New-Object Xml.XmlDocument
$doc.LoadXml($x)
foreach ($proibido in 'Wallpaper\.ps1', 'Scripts\\Wallpaper', 'activated\.win', 'AtivarWindows', '<DiskConfiguration', 'WillWipeDisk', 'diskpart') {
  if ($x -match $proibido) { throw "O XML ainda contem '$proibido'" }
}
foreach ($f in $doc.GetElementsByTagName('File')) {
  if ($f.GetAttribute('path') -notlike '*.ps1') { continue }
  $erros = $null
  [void][Management.Automation.Language.Parser]::ParseInput($f.InnerText, [ref]$null, [ref]$erros)
  if ($erros) { throw "Erro de sintaxe em $($f.GetAttribute('path')): $($erros[0].Message)" }
}
[IO.File]::WriteAllText($Out, $x, (New-Object Text.ASCIIEncoding))
"gerado: $Out ($((Get-Item -LiteralPath $Out).Length) bytes, SHA-256 $((Get-FileHash -LiteralPath $Out).Hash))"
