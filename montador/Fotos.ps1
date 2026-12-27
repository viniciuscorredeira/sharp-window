# Fotos.ps1 - tira as fotos do aplicativo usadas no README (assets\app), nos temas escuro e claro.
# Usa o motor falso: as telas sao as de verdade, mas nenhuma ISO e lida nem gravada, e nenhum caminho do PC aparece.
param([string]$Out)
$ErrorActionPreference = 'Stop'
$S = Split-Path -Parent $MyInvocation.MyCommand.Path
if (-not $Out) { $Out = Join-Path $S '..\assets\app' }; $Out = [IO.Path]::GetFullPath($Out); [void][IO.Directory]::CreateDirectory($Out)
. (Join-Path $S 'Robo.ps1')
$tmp = Join-Path ([IO.Path]::GetTempPath()) ('Fotos-' + [guid]::NewGuid().ToString('N')); [void][IO.Directory]::CreateDirectory("$tmp\Downloads")
# arredonda os cantos da janela, com fundo transparente
function Save-Final($arq) {
  Save-Foto "$tmp\bruta.png"; $b = New-Object Drawing.Bitmap "$tmp\bruta.png"; $l = $b.Width; $a = $b.Height; $r = 20
  $n = New-Object Drawing.Bitmap($l, $a); $g = [Drawing.Graphics]::FromImage($n); $g.SmoothingMode = 'AntiAlias'
  $c = New-Object Drawing.Drawing2D.GraphicsPath; $c.AddArc(0, 0, $r, $r, 180, 90); $c.AddArc($l - $r - 1, 0, $r, $r, 270, 90); $c.AddArc($l - $r - 1, $a - $r - 1, $r, $r, 0, 90); $c.AddArc(0, $a - $r - 1, $r, $r, 90, 90); $c.CloseFigure()
  $t = New-Object Drawing.TextureBrush($b); $g.FillPath($t, $c); $p = New-Object Drawing.Pen([Drawing.Color]::FromArgb(110, 128, 134, 145)); $g.DrawPath($p, $c)
  $g.Dispose(); $t.Dispose(); $b.Dispose(); $n.Save($arq); $n.Dispose()
}
# a mesma tela nos dois temas; o aplicativo abre no tema do Windows, entao confere pela cor do fundo
function Foto($nome) {
  foreach ($vez in 1, 2) {
    Save-Final "$tmp\f.png"; $b = New-Object Drawing.Bitmap "$tmp\f.png"; $tema = if ($b.GetPixel(300, 25).GetBrightness() -lt 0.5) { 'escuro' } else { 'claro' }; $b.Dispose()
    Copy-Item "$tmp\f.png" "$Out\$nome-$tema.png" -Force; Click-Id 'BtTema'
  }
}
try {
  & (Join-Path $S 'Compilar.ps1') -Out "$tmp\SharpWindow.exe" -Motor (Join-Path $S 'MotorFalso.ps1') | Out-Null
  foreach ($n in 'Windows11', 'lenta') { [IO.File]::WriteAllText("$tmp\$n.iso", '') }
  Open-App "$tmp\SharpWindow.exe"; Set-Tamanho 1180 760
  # a janela fica ao lado do ponteiro, para o mouse de quem esta usando o PC nao destacar nada na foto
  Add-Type -AssemblyName System.Windows.Forms; $m = [Windows.Forms.Cursor]::Position; $larg = [int](1180 * [Tela]::GetDpiForWindow($h) / 96)
  [void][Tela]::SetWindowPos($h, [IntPtr]::Zero, $(if ($m.X -gt 700) { $m.X - $larg - 30 } else { $m.X + 30 }), 0, 0, 0, 0x15)
  Click-Id 'Win11'; Foto '1-windows'
  Click-Id 'BtProximo'; Click-Id 'ModoTotal'; Foto '2-limpeza-total'
  Click-Id 'ModoLivre'; Click-Grupo 'Microsoft Store'; Click-Grupo 'Xbox'; Click-Nome 'Remover: Aplicativos do Xbox'; Click-Id 'DicaBotao'; Foto '2-personalizar'
  Click-Id 'BtRestaurar'; Click-Id 'ModoTotal'; Click-Id 'BtProximo'
  [void](Set-Iso "$tmp\Windows11.iso"); Set-Dialogo 'BtDestino' "$tmp\Downloads\Sharp-Window-26H2.iso"; Foto '3-iso'
  Click-Id 'BtProximo'; for ($i = 0; $i -lt 60 -and -not (Find-Id 'BtPasta'); $i++) { Start-Sleep -Milliseconds 300 }; Foto '5-pronto'
  Click-Id 'BtVoltar'; Click-Id 'BtProximo'; Click-Id 'BtProximo'; [void](Set-Iso "$tmp\lenta.iso"); Click-Id 'BtProximo'
  for ($i = 0; $i -lt 200 -and [int]((Get-Txt 'Porcento') -replace '\D') -lt 60; $i++) { Start-Sleep -Milliseconds 200 }; Foto '4-montagem'
  Click-Id 'BtVoltar'; [void](Close-App)
} finally { Stop-App; Start-Sleep -Milliseconds 300; Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue }
Get-ChildItem $Out -Filter *.png | ForEach-Object { "$($_.Name) $([Math]::Round($_.Length / 1KB)) KB" }
