# Aplicar-Ajustes.ps1
# Gera um autounattend.xml personalizado: parte do autounattend-montador.xml (Limpeza total) e tira so o que
# pertence aos itens desligados. O que cada item controla esta em ajustes.json. O XML original nunca e alterado.
#   .\Aplicar-Ajustes.ps1 -Desligar Store,Xbox -Out C:\temp\autounattend.xml
#   .\Aplicar-Ajustes.ps1 -Out C:\temp\autounattend.xml        -> nada desligado: copia identica do original
# Regras (todas conferidas: se o XML mudar e uma regra nao achar exatamente o esperado, para com erro):
#   linha       apaga a linha que contem o texto ("vezes": quantas linhas; padrao 1)
#   linhaExata  apaga a linha cujo conteudo e so o texto
#   bloco       apaga o bloco { ... }; do gerador que contem o texto
#   trecho      apaga da linha que contem "de" ate antes da linha que contem "ate" (null = fim do arquivo)
#   troca       troca um texto por outro
#   arquivo     tira o arquivo inteiro do XML
# O Windows 10 usa este mesmo script, com -Xml e -Ajustes de windows-10\6-montador.
param([string[]]$Desligar = @(), [string]$Xml, [string]$Ajustes, [Parameter(Mandatory)][string]$Out)
$ErrorActionPreference = 'Stop'
$S = Split-Path -Parent $MyInvocation.MyCommand.Path
if (-not $Xml) { $Xml = Join-Path $S 'autounattend-montador.xml' }
if (-not $Ajustes) { $Ajustes = Join-Path $S 'ajustes.json' }
$completo = { param($p) $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($p) }
$Xml = & $completo $Xml; $Out = & $completo $Out
$Desligar = @($Desligar | ForEach-Object { "$_" -split ',' } | ForEach-Object { $_.Trim() } | Where-Object { $_ } | Select-Object -Unique)
$cat = [IO.File]::ReadAllText((& $completo $Ajustes), [Text.Encoding]::UTF8) | ConvertFrom-Json
$itens = @{}; foreach ($g in $cat.grupos) { foreach ($i in $g.itens) { if ($itens.ContainsKey($i.id)) { throw "Item repetido no ajustes.json: $($i.id)" }; $itens[$i.id] = $i } }
foreach ($d in $Desligar) { if (-not $itens.ContainsKey($d)) { throw "Item desconhecido: $d" } }

$original = [IO.File]::ReadAllText($Xml, [Text.Encoding]::ASCII)
if (-not $Desligar.Count) { [IO.File]::Copy($Xml, $Out, $true); 'Limpeza total: XML original.'; return }

$regras = New-Object Collections.ArrayList
foreach ($d in $Desligar) { foreach ($r in $itens[$d].regras) { [void]$regras.Add(@($d, $r)) } }
foreach ($c in @($cat.combinacoes)) { if (-not @($c.desligados | Where-Object { $_ -notin $Desligar }).Count) { foreach ($r in $c.regras) { [void]$regras.Add(@(($c.desligados -join '+'), $r)) } } }

# Devolve os cortes de uma regra: inicio, tamanho e texto novo, sempre sobre o texto ORIGINAL (a ordem dos itens nao importa)
function Get-Cortes([string]$t, $r, [string]$dono) {
  $o = [StringComparison]::Ordinal
  $achar = { param($x) $p = 0; while (($p = $t.IndexOf($x, $p, $o)) -ge 0) { $p; $p += $x.Length } }
  $iniLinha = { param($p) if ($p -le 0) { 0 } else { $t.LastIndexOf("`n", $p - 1) + 1 } }
  $fimLinha = { param($p) $f = $t.IndexOf("`n", $p); if ($f -lt 0) { $t.Length } else { $f + 1 } }
  $vezes = if ($r.vezes) { [int]$r.vezes } else { 1 }
  $erro = { param($n) throw "[$dono] $($r.op) em $($r.arquivo): '$($r.texto)$($r.de)' encontrado $n vez(es), esperado $vezes" }
  switch ($r.op) {
    'linha' {
      $ls = @(& $achar $r.texto | ForEach-Object { & $iniLinha $_ } | Select-Object -Unique)
      if ($ls.Count -ne $vezes) { & $erro $ls.Count }
      foreach ($i in $ls) { , @($i, ((& $fimLinha $i) - $i), '') }
    }
    'linhaExata' {
      $m = [regex]::Matches($t, '(?m)^[ \t]*' + [regex]::Escape($r.texto) + '[ \t]*\r?\n')
      if ($m.Count -ne $vezes) { & $erro $m.Count }
      foreach ($x in $m) { , @($x.Index, $x.Length, '') }
    }
    'bloco' {
      $bs = @([regex]::Matches($t, '(?ms)^\t\{\r?\n.*?^\t\};\r?\n') | Where-Object { $_.Value.IndexOf($r.texto, $o) -ge 0 })
      if ($bs.Count -ne $vezes) { & $erro $bs.Count }
      foreach ($x in $bs) { , @($x.Index, $x.Length, '') }
    }
    'trecho' {
      $a = @(& $achar $r.de); if ($a.Count -ne 1) { & $erro $a.Count }
      $i = & $iniLinha $a[0]; $f = $t.Length
      if ($r.ate) { $b = @(& $achar $r.ate); if ($b.Count -ne 1 -or $b[0] -le $a[0]) { throw "[$dono] trecho em $($r.arquivo): fim '$($r.ate)' encontrado $($b.Count) vez(es) ou antes do inicio" }; $f = & $iniLinha $b[0] }
      , @($i, ($f - $i), '')
    }
    'troca' {
      $a = @(& $achar $r.texto); if ($a.Count -ne $vezes) { & $erro $a.Count }
      foreach ($i in $a) { , @($i, $r.texto.Length, $r.por) }
    }
    default { throw "[$dono] operacao desconhecida: $($r.op)" }
  }
}
function Edit-Texto([string]$t, $doArquivo) {
  $cortes = @(foreach ($par in $doArquivo) { foreach ($c in @(Get-Cortes $t $par[1] $par[0])) { [pscustomobject]@{ I = [int]$c[0]; F = [int]$c[0] + [int]$c[1]; Por = [string]$c[2]; Dono = $par[0] } } })
  # Uma troca dentro de um trecho apagado some junto; qualquer outra sobreposicao e erro de regra
  $sb = New-Object Text.StringBuilder; $pos = 0; $ant = $null
  foreach ($c in @($cortes | Sort-Object I, @{ e = 'F'; Descending = $true })) {
    if ($c.I -lt $pos) { if ($c.F -le $pos -and $ant.Por -eq '') { continue }; throw "Regras sobrepostas: $($ant.Dono) e $($c.Dono)" }
    [void]$sb.Append($t, $pos, $c.I - $pos).Append($c.Por); $pos = $c.F; $ant = $c
  }
  [void]$sb.Append($t, $pos, $t.Length - $pos)
  $sb.ToString()
}

$x = $original
$escapar = { param($s) $sb = New-Object Text.StringBuilder; foreach ($ch in $s.Replace('&', '&amp;').Replace('<', '&lt;').Replace('>', '&gt;').ToCharArray()) { if ([int]$ch -gt 127) { [void]$sb.Append('&#x{0:X};' -f [int]$ch) } else { [void]$sb.Append($ch) } }; $sb.ToString() }
$porArquivo = $regras | Group-Object { $_[1].arquivo }
# O PosInternet.ps1 viaja em base64 dentro do unattend-03.ps1
foreach ($g in $porArquivo) {
  if (@($g.Group | Where-Object { $_[1].op -eq 'arquivo' }).Count) {
    $m = [regex]::Matches($x, '(?s)[ \t]*<File path="[^"]*\\' + [regex]::Escape($g.Name) + '">.*?</File>\r?\n')
    if ($m.Count -ne 1) { throw "Arquivo $($g.Name) encontrado $($m.Count) vezes no XML" }
    $x = $x.Remove($m[0].Index, $m[0].Length); continue
  }
  $interno = $g.Name -eq 'PosInternet.ps1'
  $arq = if ($interno) { 'unattend-03.ps1' } else { $g.Name }
  $m = [regex]::Matches($x, '(?s)(<File path="C:\\Windows\\Setup\\Scripts\\' + [regex]::Escape($arq) + '">)(.*?)(</File>)')
  if ($m.Count -ne 1) { throw "Arquivo $arq encontrado $($m.Count) vezes no XML" }
  $corpo = $m[0].Groups[2]
  if ($interno) {
    $b = [regex]::Matches($corpo.Value, "PosInternet\.ps1"", \[Convert\]::FromBase64String\('([A-Za-z0-9+/=]+)'\)")
    if ($b.Count -ne 1) { throw 'PosInternet.ps1 nao encontrado no XML' }
    $utf8 = New-Object Text.UTF8Encoding($false, $true)
    $novo = Edit-Texto ($utf8.GetString([Convert]::FromBase64String($b[0].Groups[1].Value))) $g.Group
    $erros = $null; [void][Management.Automation.Language.Parser]::ParseInput($novo, [ref]$null, [ref]$erros)
    if ($erros) { throw "PosInternet.ps1 ficou com erro de sintaxe: $($erros[0].Message)" }
    $ini = $corpo.Index + $b[0].Groups[1].Index; $tam = $b[0].Groups[1].Length
    $x = $x.Substring(0, $ini) + [Convert]::ToBase64String($utf8.GetBytes($novo)) + $x.Substring($ini + $tam)
  } else {
    $texto = [Net.WebUtility]::HtmlDecode($corpo.Value)
    if ((& $escapar $texto) -cne $corpo.Value) { throw "$arq nao volta igual depois de decodificado" }
    $x = $x.Substring(0, $corpo.Index) + (& $escapar (Edit-Texto $texto $g.Group)) + $x.Substring($corpo.Index + $corpo.Length)
  }
}

# Conferencias antes de gravar
$doc = New-Object Xml.XmlDocument; $doc.LoadXml($x)
foreach ($p in '<DiskConfiguration', 'WillWipeDisk', 'diskpart', 'activated\.win') { if ($x -match $p) { throw "O XML contem '$p'" } }
foreach ($f in $doc.GetElementsByTagName('File')) {
  if ($f.GetAttribute('path') -notlike '*.ps1') { continue }
  $erros = $null; [void][Management.Automation.Language.Parser]::ParseInput($f.InnerText, [ref]$null, [ref]$erros)
  if ($erros) { throw "Erro de sintaxe em $($f.GetAttribute('path')): $($erros[0].Message)" }
}
[IO.File]::WriteAllText($Out, $x, (New-Object Text.ASCIIEncoding))
"Personalizado: $($Desligar.Count) item(ns) desligado(s), $($original.Length) -> $($x.Length) bytes."
