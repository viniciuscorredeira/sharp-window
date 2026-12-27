# Robo.ps1 - funcoes para abrir o SharpWindow.exe e usar as telas pela acessibilidade do Windows (sem mexer no mouse).
#   . .\Robo.ps1; Open-App $exe; Click-Id 'BtProximo'; Set-Tamanho 800 560; Save-Foto C:\x\tela.png; Close-App
Add-Type -AssemblyName UIAutomationClient, UIAutomationTypes, System.Drawing
if (-not ('Tela' -as [type])) { Add-Type @'
using System; using System.Runtime.InteropServices;
public static class Tela { [StructLayout(LayoutKind.Sequential)] public struct R { public int L, T, Ri, B; }
 [DllImport("user32.dll")] public static extern bool PrintWindow(IntPtr h, IntPtr dc, uint f); [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out R r); [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
 [DllImport("user32.dll")] public static extern bool SetWindowPos(IntPtr h, IntPtr a, int x, int y, int w, int t, uint f); [DllImport("user32.dll")] public static extern uint GetDpiForWindow(IntPtr h); [DllImport("user32.dll")] public static extern bool IsWindow(IntPtr h);
 [DllImport("user32.dll", CharSet = CharSet.Unicode)] public static extern IntPtr SendMessage(IntPtr h, uint m, IntPtr w, string l); [DllImport("user32.dll")] public static extern bool PostMessage(IntPtr h, uint m, IntPtr w, IntPtr l); }
'@ }
[void][Tela]::SetProcessDPIAware()
$script:falhas = 0
$A = [Windows.Automation.AutomationElement]; $PC = [Windows.Automation.PropertyCondition]
function Show-Check($nome, $ok, $d) { if ($ok) { "OK      $nome" } else { $script:falhas++; "FALHOU  $nome $d" } }
function Open-App($exe) {
  $script:proc = Start-Process -FilePath $exe -ArgumentList '-outra' -PassThru
  for ($i = 0; $i -lt 60 -and $proc.MainWindowHandle -eq 0; $i++) { Start-Sleep -Milliseconds 200; $proc.Refresh() }
  $script:h = $proc.MainWindowHandle; $script:jan = $A::FromHandle($h)
}
function Find-Id($id) { $jan.FindFirst('Descendants', (New-Object $PC($A::AutomationIdProperty, $id))) }
function Find-Nome($n) { $jan.FindFirst('Descendants', (New-Object $PC($A::NameProperty, $n))) }
function Click-El($e, $nome) {
  if (-not $e) { throw "nao achei na tela: $nome" }; $x = $null
  foreach ($p in [Windows.Automation.InvokePattern]::Pattern, [Windows.Automation.TogglePattern]::Pattern, [Windows.Automation.SelectionItemPattern]::Pattern) {
    if ($e.TryGetCurrentPattern($p, [ref]$x)) { if ($x -is [Windows.Automation.InvokePattern]) { $x.Invoke() } elseif ($x -is [Windows.Automation.TogglePattern]) { $x.Toggle() } else { $x.Select() }; Start-Sleep -Milliseconds 200; return }
  }
  throw "nao da para clicar: $nome"
}
function Wait-El($f, $x) { for ($k = 0; $k -lt 20; $k++) { $e = & $f $x; if ($e) { return $e }; Start-Sleep -Milliseconds 200 } }
function Click-Id($id) { Click-El (Wait-El 'Find-Id' $id) $id }
function Find-Grupo($n) { foreach ($e in $jan.FindAll('Descendants', (New-Object $PC($A::ClassNameProperty, 'Button')))) { if ($e.Current.Name -like "Grupo: $n.*") { return $e } } }
function Click-Grupo($n) { Click-El (Find-Grupo $n) "grupo $n" }
function Click-Nome($n) { Click-El (Wait-El 'Find-Nome' $n) $n }
function Get-Txt($id) { $e = Find-Id $id; if ($e) { $e.Current.Name } }
function Get-Chave($n) { (Wait-El 'Find-Nome' $n).GetCurrentPattern([Windows.Automation.TogglePattern]::Pattern).Current.ToggleState }
function Set-Txt($id, $t) { (Find-Id $id).GetCurrentPattern([Windows.Automation.ValuePattern]::Pattern).SetValue($t); Start-Sleep -Milliseconds 200 }
# tamanho em pontos (o mesmo do desenho: 1180 x 760), qualquer que seja a escala da tela
function Set-Tamanho([int]$larg, [int]$alt) { $k = [Tela]::GetDpiForWindow($h) / 96; [void][Tela]::SetWindowPos($h, [IntPtr]::Zero, 0, 0, [int]($larg * $k), [int]($alt * $k), 0x16); Start-Sleep -Milliseconds 300 }
function Save-Foto($arq) { Start-Sleep -Milliseconds 350; $r = New-Object Tela+R; [void][Tela]::GetWindowRect($h, [ref]$r); $b = New-Object Drawing.Bitmap(($r.Ri - $r.L), ($r.B - $r.T)); $g = [Drawing.Graphics]::FromImage($b); $dc = $g.GetHdc(); [void][Tela]::PrintWindow($h, $dc, 2); $g.ReleaseHdc($dc); $b.Save($arq); $g.Dispose(); $b.Dispose() }
# O aplicativo abre a janela padrao do Windows: digita o caminho nela
function Set-Dialogo($botao, $caminho) {
  $cod = "Add-Type -AssemblyName UIAutomationClient,UIAutomationTypes; `$A=[Windows.Automation.AutomationElement]; `$A::FromHandle($h).FindFirst('Descendants',(New-Object Windows.Automation.PropertyCondition(`$A::AutomationIdProperty,'$botao'))).GetCurrentPattern([Windows.Automation.InvokePattern]::Pattern).Invoke()"
  $aux = Start-Process powershell.exe -WindowStyle Hidden -PassThru -ArgumentList '-NoProfile', '-EncodedCommand', ([Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($cod)))
  $dlg = $null; for ($i = 0; $i -lt 160 -and -not $dlg; $i++) { Start-Sleep -Milliseconds 250; $dlg = $jan.FindFirst('Children', (New-Object $PC($A::ClassNameProperty, '#32770'))) }
  if (-not $dlg) { throw 'a janela de escolher arquivo nao abriu' }; Start-Sleep -Milliseconds 800; $hd = [IntPtr]$dlg.Current.NativeWindowHandle
  $ed = $null; foreach ($id in '1148', '1001') { foreach ($e in $dlg.FindAll('Descendants', (New-Object $PC($A::AutomationIdProperty, $id)))) { if ($e.Current.ClassName -eq 'Edit') { $ed = $e } else { $q = $e.FindFirst('Descendants', (New-Object $PC($A::ClassNameProperty, 'Edit'))); if ($q) { $ed = $q } } }; if ($ed) { break } }
  [void][Tela]::SendMessage([IntPtr]$ed.Current.NativeWindowHandle, 0x0C, [IntPtr]::Zero, $caminho); Start-Sleep -Milliseconds 300
  # a janela pode ainda estar carregando a pasta: repete o OK ate ela fechar
  for ($i = 0; $i -lt 20; $i++) { [void][Tela]::PostMessage($hd, 0x111, [IntPtr]1, [IntPtr]::Zero); Start-Sleep -Milliseconds 500; if (-not [Tela]::IsWindow($hd)) { break }; if ($i -eq 4) { [void][Tela]::SendMessage([IntPtr]$ed.Current.NativeWindowHandle, 0x0C, [IntPtr]::Zero, $caminho) } }
  [void]$aux.WaitForExit(8000)
}
# escolhe a ISO e espera a conferencia acabar; devolve o titulo da tela
function Set-Iso($arq) { Set-Dialogo 'Solta' $arq; [void](Wait-El 'Find-Id' 'IsoTitulo'); for ($i = 0; $i -lt 240 -and (Get-Txt 'IsoTitulo') -like 'Conferindo*'; $i++) { Start-Sleep -Milliseconds 500 }; Get-Txt 'IsoTitulo' }
function Close-App { $jan.GetCurrentPattern([Windows.Automation.WindowPattern]::Pattern).Close(); $proc.WaitForExit(15000) }
function Stop-App { if ($proc -and -not $proc.HasExited) { $proc.Kill() } }
