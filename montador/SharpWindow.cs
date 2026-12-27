// SharpWindow.cs - aplicativo do montador. Telas em Janela.xaml; ajustes em ajustes.json; quem mexe na ISO sao os
// scripts PowerShell do montador (Motor.ps1 -> Aplicar-Ajustes.ps1 -> Montar-ISO.ps1), extraidos para uma pasta temporaria.
// Compila com o csc.exe do proprio Windows (C# 5): .\Compilar.ps1
using System;
using System.Collections;
using System.Collections.Generic;
using System.Diagnostics;
using System.Globalization;
using System.IO;
using System.Linq;
using System.Reflection;
using System.Runtime.InteropServices;
using System.Text;
using System.Text.RegularExpressions;
using System.Web.Script.Serialization;
using System.Windows;
using System.Windows.Automation;
using System.Windows.Automation.Peers;
using System.Windows.Automation.Provider;
using System.Windows.Controls;
using System.Windows.Controls.Primitives;
using System.Windows.Input;
using System.Windows.Interop;
using System.Windows.Markup;
using System.Windows.Media;
using System.Windows.Media.Animation;
using System.Windows.Media.Imaging;
using System.Windows.Shapes;
using System.Windows.Shell;
using System.Windows.Threading;
using Path = System.IO.Path;
using Tracado = System.Windows.Shapes.Path;

[assembly: AssemblyTitle("Sharp Window")]
[assembly: AssemblyProduct("Sharp Window")]
[assembly: AssemblyDescription("Monta uma ISO do Windows limpa e configurada a partir da ISO oficial")]
[assembly: AssemblyCopyright("Licença MIT")]
[assembly: AssemblyVersion("2.0.0.0")]
[assembly: AssemblyFileVersion("2.0.0.0")]
[assembly: System.Runtime.Versioning.TargetFramework(".NETFramework,Version=v4.8", FrameworkDisplayName = ".NET Framework 4.8")]

// O clique e o leitor de tela passam os dois por OnToggle; quem decide o novo estado e o programa, nao o botao.
class Chave : ToggleButton { public Action Acao; protected override void OnToggle() { if (Acao != null) Acao(); } }
// Cabecalho de grupo: para o leitor de tela, e um botao que abre e fecha (e diz em que estado esta).
class Dobra : Button { public bool Aberta; protected override AutomationPeer OnCreateAutomationPeer() { return new PeerDobra(this); } }
class PeerDobra : ButtonAutomationPeer, IExpandCollapseProvider {
    readonly Dobra d; public PeerDobra(Dobra x) : base(x) { d = x; }
    public override object GetPattern(PatternInterface p) { return p == PatternInterface.ExpandCollapse ? this : base.GetPattern(p); }
    public ExpandCollapseState ExpandCollapseState { get { return d.Aberta ? ExpandCollapseState.Expanded : ExpandCollapseState.Collapsed; } }
    void Clicar() { d.RaiseEvent(new RoutedEventArgs(ButtonBase.ClickEvent)); }
    public void Expand() { if (!d.Aberta) Clicar(); } public void Collapse() { if (d.Aberta) Clicar(); }
}
class Item {
    public string Id, Nome, Texto, Aviso, Precisa; public Grupo Grupo; public bool Ligado = true;
    public Chave Chave; public FrameworkElement Linha, LinhaAviso; public TextBlock Estado, Titulo;
}
class Grupo {
    public string Nome, Texto, Tipo; public List<Item> Itens = new List<Item>(); public bool Aberto;
    public Chave Chave; public Border Caixa; public StackPanel Corpo; public TextBlock Conta; public Dobra Abrir; public Tracado Seta;
}

// Por que a conferencia recusou a ISO, em palavras simples. Passou = provas ja aprovadas antes da falha (indices de App.Provas).
class Recusa {
    public string Titulo, Texto, Curto, Falhou; public bool Baixar = true; public int[] Passou = new int[0];
    public Recusa(string e, bool dez) {
        Texto = App.Traduzir(e); var m = Regex.Match(e, @"identifica como build (\d+)([.\d]*)"); var i = Regex.Match(e, @"^A ISO esta em (\S+)\. "); string win = dez ? "Windows 10" : "Windows 11", ver = dez ? "22H2" : "26H2";
        if (m.Success) {
            int b = int.Parse(m.Groups[1].Value); bool do10 = b < 22000; Falhou = "Precisa ser " + win + " Pro " + ver + ", 64 bits"; Passou = new[] { 0, 2, 3 };
            string v = b == 28000 ? "26H1" : b == 26200 ? "25H2" : b == 26100 ? "24H2" : b == 22631 ? "23H2" : b == 22621 ? "22H2" : b == 22000 ? "21H2" : null;
            if (do10 != dez) { string outro = dez ? "Windows 11" : "Windows 10"; Titulo = "Esta ISO é do " + outro; Curto = outro + ", build " + b; Texto = "Você escolheu o " + win + " na primeira etapa. Troque o arquivo, ou volte e escolha o " + outro + "."; }
            else if (dez) { Titulo = "Esta ISO é de outra versão"; Curto = "Build " + b + m.Groups[2].Value; Texto = "Ela é anterior à 22H2, a última versão do Windows 10. Baixe a versão certa e troque o arquivo."; }
            else { Titulo = "Esta ISO é de outra versão"; Curto = v == null ? "Build " + b : "Versão " + v; Texto = "Você escolheu " + (v == null ? "a build " + b : "a " + v) + ", e o Sharp Window precisa da 26H2. Baixe a versão certa e troque o arquivo."; }
        }
        else if (i.Success) { Titulo = "Esta ISO está em outro idioma"; Curto = "Idioma " + i.Groups[1].Value; Falhou = "Precisa estar em inglês (Estados Unidos)"; Passou = new[] { 0, 3 }; }
        else if (e.Contains("ja foi modificada")) { Titulo = "Esta ISO já foi modificada"; Curto = "Não é a original"; Falhou = "Tem arquivos de instalação automática"; }
        else if (e.Contains("assinatura valida")) { Titulo = "Esta ISO não é a oficial"; Curto = "Sem assinatura da Microsoft"; Falhou = "O instalador e o boot precisam da assinatura da Microsoft"; Passou = new[] { 3 }; }
        else if (e.Contains("Nao parece uma ISO") || e.Contains("nao tem sources")) { Titulo = "Este arquivo não instala o Windows"; Curto = "Não é uma ISO do Windows"; Falhou = "Precisa ser a ISO oficial do " + win; }
        else if (e.Contains("edicao Pro")) { Titulo = "Falta a edição Pro nesta ISO"; Curto = "Sem " + win + " Pro"; Falhou = "Precisa ter o " + win + " Pro"; Passou = new[] { 0, 3 }; }
        else if (e.Contains("64 bits")) { Titulo = "Esta ISO não é de 64 bits"; Curto = "Arquitetura errada"; Falhou = "Precisa ser de 64 bits (x64)"; Passou = new[] { 0, 3 }; }
        else if (App.Estragada(e)) { Titulo = "Não deu para abrir esta ISO"; Curto = "Arquivo incompleto ou corrompido"; }
        else { Titulo = "Não deu para conferir esta ISO"; Curto = "A conferência parou"; Baixar = false; }
    }
}
// Area de trabalho em miniatura: atras, o Windows de fabrica (cinza); na frente, o seu, recortado ate a linha branca.
class Mesa {
    public readonly Grid Raiz = new Grid(); readonly Grid frente = new Grid(); readonly Border risco; readonly double larg, alt; readonly List<KeyValuePair<string, UIElement>> saem = new List<KeyValuePair<string, UIElement>>();
    static SolidColorBrush Cor(string c) { return App.Cor(c); }
    public Mesa(string[][] apps, int colunas, double celula, double icone, double letra, double borda, double barra, double largura) {
        int linhas = apps.Length / colunas; larg = largura; alt = linhas * celula + borda * 2 + barra; Raiz.Width = larg; Raiz.Height = alt; Raiz.Clip = new RectangleGeometry(new Rect(0, 0, larg, alt), 8, 8);
        var fundo = new Grid { Background = Cor("#4D5563") }; double q = (larg + alt) / 4; // corte seco a 135 graus, como no CSS
        var papel = new LinearGradientBrush { MappingMode = BrushMappingMode.Absolute, StartPoint = new Point(larg / 2 - q, alt / 2 - q), EndPoint = new Point(larg / 2 + q, alt / 2 + q) }; papel.GradientStops.Add(new GradientStop(Color.FromRgb(0x1C, 0x6F, 0xE0), 0.46)); papel.GradientStops.Add(new GradientStop(Color.FromRgb(0x4B, 0x45, 0xCF), 0.46)); papel.Freeze(); frente.Background = papel;
        foreach (var g in new[] { fundo, frente }) {
            var u = new UniformGrid { Columns = colunas, Rows = linhas, Margin = new Thickness(borda, borda, borda, borda + barra) };
            foreach (var a in apps) {
                var d = new System.Windows.Shapes.Path { Data = App.Desenho(a[2]), Stroke = Brushes.White, StrokeThickness = 1.8, StrokeStartLineCap = PenLineCap.Round, StrokeEndLineCap = PenLineCap.Round, StrokeLineJoin = PenLineJoin.Round };
                var p = new StackPanel { VerticalAlignment = VerticalAlignment.Center }; p.Children.Add(new Border { Width = icone, Height = icone, CornerRadius = new CornerRadius(5), Background = Cor(g == fundo ? "#343B47" : a[1]), Child = App.Quadro(d, icone * 0.62) });
                p.Children.Add(new TextBlock { Text = a[0], FontSize = letra, LineHeight = 14, LineStackingStrategy = LineStackingStrategy.BlockLineHeight, Foreground = Brushes.White, HorizontalAlignment = HorizontalAlignment.Center, Margin = new Thickness(-8, 3, -8, 0) }); u.Children.Add(p); if (g == frente && a[3] != "") saem.Add(new KeyValuePair<string, UIElement>(a[3], p));
            }
            g.Children.Add(u); g.Children.Add(new Border { Height = barra, VerticalAlignment = VerticalAlignment.Bottom, Background = Cor(g == fundo ? "#2B313B" : "#14285C") }); Raiz.Children.Add(g);
        }
        risco = new Border { Width = 3, HorizontalAlignment = HorizontalAlignment.Left, Background = Brushes.White }; Raiz.Children.Add(risco);
    }
    public void Mostrar(Func<string, bool> fica) { foreach (var s in saem) s.Value.Visibility = fica(s.Key) ? Visibility.Visible : Visibility.Hidden; }
    public void Cortar(double pct) { double x = larg * Math.Max(0, Math.Min(100, pct)) / 100; frente.Clip = new RectangleGeometry(new Rect(0, 0, x, alt)); risco.Margin = new Thickness(x - 1.5, 0, 0, 0); risco.Visibility = pct > 0.5 && pct < 99.5 ? Visibility.Visible : Visibility.Hidden; }
}

class App {
    const string Site = "https://github.com/viniciuscorredeira/sharp-window";
    static readonly Dictionary<string, string> Escuro = new Dictionary<string, string> {
        {"Bg","#1E2023"},{"Side","#27292D"},{"Line","#3C3F45"},{"Ctl","#858B95"},{"Fg","#F4F5F6"},{"Mut","#B7BBC3"},{"Acc","#8AB8FF"},{"AccH","#95C7FF"},{"OnAcc","#0A1D42"},{"Sel","#27364F"},{"Hov","#33363B"},{"Ok","#7FD6A4"},{"Warn","#F2C063"},{"Err","#FF9F97"} };
    static readonly Dictionary<string, string> Claro = new Dictionary<string, string> {
        {"Bg","#FFFFFF"},{"Side","#F2F4F7"},{"Line","#D8DCE2"},{"Ctl","#757C87"},{"Fg","#1A1D21"},{"Mut","#555C67"},{"Acc","#1F5FD1"},{"AccH","#1A52B8"},{"OnAcc","#FFFFFF"},{"Sel","#E8F0FD"},{"Hov","#E8EBF0"},{"Ok","#0F7A45"},{"Warn","#8A5600"},{"Err","#B3261E"} };
    // desenhos de linha em uma grade de 24 x 24 (formato SVG)
    const string Certo = "M5 12.5l4.5 4.5L19 7.5", Xis = "M6 6l12 12M18 6L6 18", Menos = "M8 12h8", Direita = "M9 5l7 7-7 7", Baixo = "M5 9l7 7 7-7", Disco = "M12 2.5a9.5 9.5 0 100 19 9.5 9.5 0 000-19zM12 9.500a2.500 2.500 0 100 5 2.500 2.500 0 000-5z",
        Alerta = "M12 2.5a9.5 9.5 0 100 19 9.5 9.5 0 000-19zM12 7v6M12 16.5v.1", Baixar = "M12 4v11M7.5 10.5L12 15l4.5-4.5M4 19.5h16", Sol = "M12 8a4 4 0 100 8 4 4 0 000-8zM12 2v2M12 20v2M2 12h2M20 12h2M5 5l1.300 1.300M17.700 17.700L19 19M19 5l-1.300 1.300M6.300 17.700L5 19", Lua = "M20 14.500A8.500 8.500 0 119.500 4 7 7 0 0020 14.500z";
    // previa: nome, cor, desenho, item que o remove ("" = sempre fica)
    public static readonly string[][] Apps = {
        new[]{"Edge","#0B7285","M12 3a9 9 0 100 18 9 9 0 000-18zM3 12h18M12 3c5 5 5 13 0 18M12 3c-5 5-5 13 0 18",""},
        new[]{"Arquivos","#9A5B00","M3 6h6l2 3h10v10H3z",""},
        new[]{"Fotos","#0B4FB3","M4 4h16v16H4zM4 17l5-5 4 4 3-3 4 4M15.5 8.5v.1",""},
        new[]{"Ajustes","#47505E","M4 7h9M17 7h3M4 17h3M11 17h9M15 5v4M9 15v4",""},
        new[]{"Calculadora","#47505E","M5 3h14v18H5zM8 7h8M8 12h.1M12 12h.1M16 12h.1M8 17h.1M12 17h.1M16 17h.1",""},
        new[]{"Paint","#A82A62","M14 4l6 6-9 9H5v-6zM12 6l6 6",""},
        new[]{"Terminal","#262C36","M3 5h18v14H3zM7 9l3 3-3 3M12 15h5",""},
        new[]{"Notas","#0B7285","M5 3h14v11l-6 7H5zM13 21v-7h6",""},
        new[]{"Store","#47505E","M4 8h16l-1 12H5zM8 8V4h8v4","Store"},
        new[]{"Xbox","#47505E","M7 7h10l4 11-5-3H8l-5 3zM9 9v4M7 11h4M16 11h.1","Xbox"},
        new[]{"Copilot","#47505E","M4 5h16v11h-8l-5 4v-4H4zM9 10h.1M15 10h.1","Copilot"},
        new[]{"Outlook","#47505E","M3 5h18v14H3zM3 6l9 7 9-7","Outlook"},
        new[]{"Teams","#47505E","M9 5a3 3 0 100 6 3 3 0 000-6zM3 19c0-7 12-7 12 0M16 6a3 3 0 010 5M17 14c3 0 4 2 4 5","Teams"},
        new[]{"365","#47505E","M6 3h8l4 4v14H6zM14 3v4h4","OfficeHub"},
        new[]{"OneDrive","#47505E","M7 18a4 4 0 010-8 5 5 0 019-1 4.500 4.500 0 011 9z","OneDrive"},
        new[]{"To Do","#47505E","M4 4h16v16H4zM8 12l3 3 5-6","ToDo"},
        new[]{"Clipchamp","#47505E","M3 6h12v12H3zM15 11l6-4v10l-6-4","Clipchamp"},
        new[]{"Paciência","#47505E","M4 6h10v14H4zM8 6V3h12v14h-6","Solitaire"},
        new[]{"Notícias","#47505E","M4 4h16v16H4zM8 8h8M8 12h8M8 16h4","News"},
        new[]{"Clima","#47505E","M12 8a4 4 0 100 8 4 4 0 000-8zM12 2v2M12 20v2M2 12h2M20 12h2M5 5l1 1M18 18l1 1M19 5l-1 1M6 18l-1 1","Weather"},
        new[]{"Celular","#47505E","M7 2h10v20H7zM11 18h2","YourPhone"},
        new[]{"Opinião","#47505E","M4 5h16v11h-8l-5 4v-4H4z","FeedbackHub"},
        new[]{"Ajuda","#47505E","M9 9a3 3 0 116 0c0 2-3 2-3 5M12 18v.1","GetHelp"},
        new[]{"Dev Home","#47505E","M8 5L3 12l5 7M16 5l5 7-5 7","DevHome"} };
    static string[] Do11(string n) { return Apps.First(a => a[0] == n); }
    public static readonly string[][] Apps10 = {
        Do11("Edge"), Do11("Arquivos"), Do11("Fotos"), Do11("Ajustes"), Do11("Calculadora"), Do11("Paint"),
        new[]{"Captura","#262C36","M4 8V4h4M16 4h4v4M20 16v4h-4M8 20H4v-4M9 12h6M12 9v6",""}, Do11("Notas"), Do11("Store"), Do11("Xbox"),
        new[]{"Correio","#47505E","M3 5h18v14H3zM3 6l9 7 9-7","Correio"},
        new[]{"Skype","#47505E","M12 3a9 9 0 100 18 9 9 0 000-18zM15 9c-1-2-6-2-6 0 0 3 6 2 6 5 0 2-5 2-6 0","Skype"},
        new[]{"OneNote","#47505E","M6 3h13v18H6zM3 7h3M3 12h3M3 17h3M10 16V8l5 8V8","OneNote"}, Do11("365"), Do11("OneDrive"),
        new[]{"Cortana","#47505E","M12 3a9 9 0 100 18 9 9 0 000-18zM12 8a4 4 0 100 8 4 4 0 000-8z","Cortana"},
        new[]{"Filmes","#47505E","M4 5h16v14H4zM8 5v14M16 5v14M4 12h16","FilmesTV"}, Do11("Paciência"), Do11("Clima"),
        new[]{"Mapas","#47505E","M12 21c-4-5-6-8-6-11a6 6 0 0112 0c0 3-2 6-6 11zM12 8a2 2 0 100 4 2 2 0 000-4z","Mapas"},
        new[]{"Paint 3D","#47505E","M12 3l8 4v10l-8 4-8-4V7zM4 7l8 4 8-4M12 11v10","Paint3D"},
        new[]{"Realidade","#47505E","M3 8h18v9h-6l-3-3-3 3H3zM8 12h.1M16 12h.1","RealidadeMista"}, Do11("Celular"), Do11("Opinião") };

    Window w; readonly List<Grupo> grupos = new List<Grupo>(); readonly Dictionary<string, Item> itens = new Dictionary<string, Item>();
    ArrayList dependencias; bool total = true, claro; string aba = "remover", busca = "";
    bool dez; readonly string[][] deixados = { new string[0], new string[0] }; string Win { get { return dez ? "Windows 10" : "Windows 11"; } } string Ver { get { return dez ? "22H2" : "26H2"; } }
    int pagina; string iso, isoInfo, destino; bool isoOk, pastaEscolhida; string dirMotor; Process proc; bool montando, fechar;
    double alvo, mostrado; DispatcherTimer relogio; Mesa mini, palco; readonly FrameworkElement[] paginas = new FrameworkElement[5];

    [STAThread] static void Main(string[] a) {
        // Uma janela por vez: duas usando a mesma ISO se atrapalham ("-outra" existe para os testes)
        bool nova; using (new System.Threading.Mutex(true, "SharpWindow-montador", out nova)) {
            if (!nova && !a.Contains("-outra")) { foreach (var p in Process.GetProcessesByName(Process.GetCurrentProcess().ProcessName)) if (p.MainWindowHandle != IntPtr.Zero) { ShowWindow(p.MainWindowHandle, IsIconic(p.MainWindowHandle) ? 9 : 5); SetForegroundWindow(p.MainWindowHandle); } return; }
            var app = new Application { ShutdownMode = ShutdownMode.OnMainWindowClose };
            app.DispatcherUnhandledException += (s, e) => { Erro(e.Exception); e.Handled = true; };
            try { app.Run(new App().Criar()); } catch (Exception x) { Erro(x); }
        }
    }
    static void Erro(Exception x) { MessageBox.Show("Ocorreu um erro inesperado:\n\n" + x.Message, "Sharp Window", MessageBoxButton.OK, MessageBoxImage.Error); }
    static Stream Recurso(string n) { return Assembly.GetExecutingAssembly().GetManifestResourceStream(n); }
    static string TextoRecurso(string n) { using (var r = new StreamReader(Recurso(n), Encoding.UTF8)) return r.ReadToEnd(); }
    T E<T>(string nome) where T : class { return w.FindName(nome) as T; }
    public static SolidColorBrush Cor(string c) { var b = new SolidColorBrush((Color)ColorConverter.ConvertFromString(c)); b.Freeze(); return b; }
    TextBlock Tx(string t, double tam, string cor, bool forte) {
        var x = new TextBlock { Text = t, FontSize = tam, TextWrapping = TextWrapping.Wrap }; if (forte) x.FontWeight = FontWeights.SemiBold;
        x.SetResourceReference(TextBlock.ForegroundProperty, cor); return x;
    }
    // SVG compacto -> texto que o WPF entende (as duas marcas dos arcos vem coladas no SVG)
    public static Geometry Desenho(string d) {
        var r = new StringBuilder(); var num = new Regex(@"\G[\s,]*(-?(?:\d+\.?\d*|\.\d+))"); var marca = new Regex(@"\G[\s,]*([01])"); int k = 0, n = 0; char c = ' ';
        while (k < d.Length) {
            if (char.IsLetter(d[k])) { c = d[k++]; n = 0; r.Append(c); continue; }
            var m = ((c == 'a' || c == 'A') && (n % 7 == 3 || n % 7 == 4) ? marca : num).Match(d, k); if (!m.Success) { k++; continue; } r.Append(' ').Append(m.Groups[1].Value); k += m.Length; n++;
        }
        var g = Geometry.Parse(r.ToString()); g.Freeze(); return g;
    }
    Tracado Linha(string d, string cor, double grosso) {
        var p = new Tracado { Data = Desenho(d), StrokeThickness = grosso, StrokeStartLineCap = PenLineCap.Round, StrokeEndLineCap = PenLineCap.Round, StrokeLineJoin = PenLineJoin.Round }; if (cor != null) p.SetResourceReference(Shape.StrokeProperty, cor); return p;
    }
    public static Viewbox Quadro(Tracado p, double tam) { var c = new Canvas { Width = 24, Height = 24 }; c.Children.Add(p); return new Viewbox { Width = tam, Height = tam, Child = c }; }
    Viewbox Traco(string d, double tam, string cor, double grosso) { return Quadro(Linha(d, cor, grosso), tam); }
    void BotaoJanela(string nome, string d) { var p = Linha(d, "Fg", 1); p.StrokeStartLineCap = p.StrokeEndLineCap = PenLineCap.Flat; p.StrokeLineJoin = PenLineJoin.Miter; var c = new Canvas { Width = 12, Height = 12 }; c.Children.Add(p); E<Button>(nome).Content = c; }

    Window Criar() {
        using (var s = Recurso("Janela.xaml")) w = (Window)XamlReader.Load(s);
        try { claro = Convert.ToInt32(Microsoft.Win32.Registry.GetValue(@"HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize", "AppsUseLightTheme", 0)) == 1; } catch { }
        Tema();
        var logo = new BitmapImage(); logo.BeginInit(); logo.StreamSource = Recurso("logo.png"); logo.CacheOption = BitmapCacheOption.OnLoad; logo.EndInit(); logo.Freeze();
        E<Image>("LogoP").Source = logo; BotaoJanela("BtMin", "M1 6.5h10"); BotaoJanela("BtMax", "M1.5 1.5h9v9h-9z"); BotaoJanela("BtFechar", "M1 1l10 10M11 1L1 11");
        E<Border>("SoltaIcone").Child = Traco(Baixar, 36, "Acc", 1.6); E<Border>("FimIcone").Child = Traco(Disco, 32, "Ok", 1.7);
        for (int i = 0; i < 5; i++) paginas[i] = E<FrameworkElement>("P" + i);
        Sistema(false); Numerada(E<StackPanel>("EmMaos"), false, "ISO oficial|O link da Microsoft aparece na etapa 3.", "Pendrive|De 16 GB ou mais. O conteúdo dele será apagado.", "Backup|A instalação apaga o disco que você escolher.");
        w.Width = Math.Min(w.Width, SystemParameters.WorkArea.Width); w.Height = Math.Min(w.Height, SystemParameters.WorkArea.Height); w.MinWidth = Math.Min(w.MinWidth, w.Width); w.MinHeight = Math.Min(w.MinHeight, w.Height); w.SizeChanged += (s, e) => Medidas();
        w.SourceInitialized += (s, e) => { HwndSource.FromHwnd(new WindowInteropHelper(w).Handle).AddHook(Mensagem); try { int v = 2; DwmSetWindowAttribute(new WindowInteropHelper(w).Handle, 33, ref v, 4); } catch { } };
        w.StateChanged += (s, e) => { bool m = w.WindowState == WindowState.Maximized; BotaoJanela("BtMax", m ? "M1.5 3.5h7v7h-7zM3.5 3.500v-2h7v7h-2" : "M1.5 1.5h9v9h-9z"); AutomationProperties.SetName(E<Button>("BtMax"), m ? "Restaurar" : "Maximizar"); };
        w.Closing += AoFechar; w.Closed += (s, e) => Limpar();
        E<Button>("BtFechar").Click += (s, e) => w.Close();
        E<Button>("BtMin").Click += (s, e) => w.WindowState = WindowState.Minimized;
        E<Button>("BtMax").Click += (s, e) => w.WindowState = w.WindowState == WindowState.Maximized ? WindowState.Normal : WindowState.Maximized;
        E<Button>("BtTema").Click += (s, e) => { claro = !claro; Tema(); };
        E<RadioButton>("Win11").Checked += (s, e) => Trocar(false); E<RadioButton>("Win10").Checked += (s, e) => Trocar(true);
        E<RadioButton>("ModoTotal").Checked += (s, e) => { total = true; Atualizar(); };
        E<RadioButton>("ModoLivre").Checked += (s, e) => { total = false; Atualizar(); };
        foreach (var n in new[] { "Remover", "Ajustar", "Instalar", "Continua" }) { var q = n; E<RadioButton>("Aba" + n).Checked += (s, e) => { aba = q.ToLowerInvariant(); Filtrar(); E<ScrollViewer>("Rolagem").ScrollToTop(); }; }
        E<TextBox>("Busca").TextChanged += (s, e) => { busca = Simples(E<TextBox>("Busca").Text.Trim()); Filtrar(); E<ScrollViewer>("Rolagem").ScrollToTop(); };
        E<Slider>("Corte").ValueChanged += (s, e) => { if (pagina != 4) mini.Cortar(e.NewValue); };
        var lugar = E<Viewbox>("MiniLugar"); Action<MouseEventArgs> puxar = e => { if (pagina < 3) E<Slider>("Corte").Value = 100 * e.GetPosition(lugar).X / lugar.ActualWidth; };
        lugar.MouseLeftButtonDown += (s, e) => { if (pagina < 3) { lugar.CaptureMouse(); puxar(e); } }; lugar.MouseMove += (s, e) => { if (lugar.IsMouseCaptured) puxar(e); }; lugar.MouseLeftButtonUp += (s, e) => lugar.ReleaseMouseCapture();
        E<Button>("DicaBotao").Click += (s, e) => { var d = (IDictionary)E<Button>("DicaBotao").Tag; itens[(string)d["quando_sai"]].Ligado = false; Atualizar(); E<RadioButton>("ModoLivre").Focus(); };
        E<Button>("BtRestaurar").Click += (s, e) => { foreach (var i in itens.Values) i.Ligado = true; Atualizar(); E<RadioButton>("ModoLivre").Focus(); };
        E<Button>("BtProximo").Click += (s, e) => Proximo();
        E<Button>("BtVoltar").Click += (s, e) => { if (montando) Cancelar(); else if (pagina == 4) { TirarIso(); Ir(0); } else Ir(pagina - 1); };
        foreach (var n in new[] { "BtMicrosoft", "BtBaixar" }) E<Button>(n).Click += (s, e) => Abrir("https://www.microsoft.com/software-download/windows" + (dez ? "10" : "11"));
        E<Button>("BtTrocar").Click += (s, e) => { TirarIso(); E<Button>("Solta").Focus(); };
        E<Button>("BtGuia").Click += (s, e) => Abrir(Site + "/blob/main/GUIA-RUFUS.md");
        E<Button>("BtPasta").Click += (s, e) => { try { Process.Start("explorer.exe", "/select,\"" + destino + "\""); } catch (Exception x) { Avisar(x.Message); } };
        E<Button>("BtRelatorio").Click += (s, e) => Abrir(Path.ChangeExtension(destino, ".relatorio.txt"));
        var solta = E<Button>("Solta");
        solta.Click += (s, e) => { var d = new Microsoft.Win32.OpenFileDialog { Title = "Escolha a ISO oficial do " + Win + " " + Ver, Filter = "Imagem ISO (*.iso)|*.iso" }; if (d.ShowDialog(w) == true) Conferir(d.FileName); };
        var p2 = E<ScrollViewer>("P2");
        p2.DragOver += (s, e) => { bool b = ArquivoSolto(e) != null; e.Effects = b ? DragDropEffects.Copy : DragDropEffects.None; e.Handled = true; solta.Tag = b ? "arrastando" : null; };
        p2.DragLeave += (s, e) => solta.Tag = null;
        p2.Drop += (s, e) => { solta.Tag = null; e.Handled = true; var f = ArquivoSolto(e); if (f != null) Conferir(f); else Avisar("Solte um arquivo .iso, um de cada vez."); };
        E<Button>("BtDestino").Click += (s, e) => {
            var d = new Microsoft.Win32.SaveFileDialog { Title = "Onde salvar a ISO nova", Filter = "Imagem ISO (*.iso)|*.iso", FileName = Path.GetFileName(destino ?? NomeIso), OverwritePrompt = false };
            if (destino != null) d.InitialDirectory = Path.GetDirectoryName(destino);
            if (d.ShowDialog(w) == true) { destino = Livre(d.FileName); pastaEscolhida = true; if (!string.Equals(Path.GetFileNameWithoutExtension(destino), Path.GetFileNameWithoutExtension(d.FileName), StringComparison.OrdinalIgnoreCase)) Avisar("Já existe uma ISO com esse nome; usei outro para não sobrescrever."); MostrarDestino(); } };
        // setas trocam de aba e de modo; o contorno de foco de uma chave no fim da lista aparece inteiro
        foreach (var n in new[] { "Abas", "Modos" }) foreach (RadioButton r in E<StackPanel>(n).Children) { var q = r; q.GotKeyboardFocus += (s, e) => { var de = e.OldFocus as RadioButton; if (de == null || de.Parent != q.Parent) return; if (Keyboard.IsKeyDown(Key.Left) || Keyboard.IsKeyDown(Key.Right) || Keyboard.IsKeyDown(Key.Up) || Keyboard.IsKeyDown(Key.Down)) q.IsChecked = true; }; }
        E<StackPanel>("Lista").GotKeyboardFocus += (s, e) => { var c = e.NewFocus as Chave; if (c != null) c.BringIntoView(new Rect(-8, -8, 56, 38)); };
        MostrarDestino(); Atualizar(); Ir(0); LimparAntigas(); return w;
    }
    string NomeIso { get { return dez ? "Sharp-Window-W10-22H2.iso" : "Sharp-Window-26H2.iso"; } }
    // troca de Windows: cada um guarda as escolhas feitas; a ISO escolhida era do outro
    void Trocar(bool novo) {
        if (novo == dez) return;
        if (proc != null) { Avisar("Espere terminar a conferência."); E<RadioButton>(dez ? "Win10" : "Win11").IsChecked = true; return; }
        deixados[dez ? 1 : 0] = itens.Values.Where(i => !i.Ligado).Select(i => i.Id).ToArray(); pastaEscolhida = false; TirarIso(); Sistema(novo); Atualizar();
    }
    void Sistema(bool novo) {
        dez = novo; Carregar(); MontarLista(); foreach (var id in deixados[dez ? 1 : 0]) itens[id].Ligado = false;
        var a = dez ? Apps10 : Apps; mini = new Mesa(a, 4, 50, 27, 11, 8, 24, 332); palco = new Mesa(a, 6, 92, 46, 12, 16, 36, 616); E<Viewbox>("MiniLugar").Child = mini.Raiz; E<Viewbox>("PalcoLugar").Child = palco.Raiz; mini.Cortar(E<Slider>("Corte").Value);
        E<TextBlock>("T1").Text = "O que muda no " + Win; E<TextBlock>("T2").Text = "Agora, a ISO oficial do " + Win; E<Button>("BtBaixar").Content = dez ? "Baixar o Windows 10 na Microsoft" : "Baixar a 26H2 na Microsoft";
        E<TextBlock>("ComoBaixar").Text = dez ? "A ferramenta da Microsoft cria a ISO: escolha mídia para outro PC, inglês (Estados Unidos), 64 bits e Arquivo ISO." : "Versão 26H2, inglês (Estados Unidos), 64 bits.";
        E<Border>("LinhaSha").Visibility = dez ? Visibility.Collapsed : Visibility.Visible; // a ferramenta do Windows 10 cria a ISO no PC da pessoa: nao existe codigo publicado
        Provas[1] = Win + " Pro " + Ver + ", 64 bits"; E<StackPanel>("Proximos").Children.Clear();
        Numerada(E<StackPanel>("Proximos"), true, "Faça backup|A instalação apaga o disco que você escolher.", "Grave o pendrive|Use o Rufus, com todas as opções desmarcadas.", "Desconecte a internet|Depois, ligue o PC pelo pendrive." + (dez ? " Se aparecer \"Security Violation\", desligue o Secure Boot na BIOS e religue depois de instalar." : ""), "Na área de trabalho, conecte a internet|Espere os últimos programas serem instalados.");
    }
    static string ArquivoSolto(DragEventArgs e) { var f = e.Data.GetData(DataFormats.FileDrop) as string[]; return f != null && f.Length == 1 && f[0].EndsWith(".iso", StringComparison.OrdinalIgnoreCase) ? f[0] : null; }
    static string Simples(string t) { try { t = t.Replace("-", ""); return new string(t.Normalize(NormalizationForm.FormD).Where(c => CharUnicodeInfo.GetUnicodeCategory(c) != UnicodeCategory.NonSpacingMark).ToArray()).ToLowerInvariant(); } catch (ArgumentException) { return t.ToLowerInvariant(); } }
    void Abrir(string alvoUrl) { try { Process.Start(new ProcessStartInfo(alvoUrl) { UseShellExecute = true }); } catch (Exception x) { Avisar("Não foi possível abrir: " + x.Message); } }
    void Avisar(string t) {
        E<TextBlock>("AvisoTexto").Text = t; var aviso = new DoubleAnimationUsingKeyFrames();
        aviso.KeyFrames.Add(new LinearDoubleKeyFrame(1, KeyTime.FromTimeSpan(TimeSpan.FromMilliseconds(160)))); aviso.KeyFrames.Add(new LinearDoubleKeyFrame(1, KeyTime.FromTimeSpan(TimeSpan.FromSeconds(3.6)))); aviso.KeyFrames.Add(new LinearDoubleKeyFrame(0, KeyTime.FromTimeSpan(TimeSpan.FromSeconds(4))));
        aviso.Completed += (s, e) => { if (E<TextBlock>("AvisoTexto").Text == t && E<Border>("Aviso").Opacity < 0.01) E<TextBlock>("AvisoTexto").Text = ""; };
        E<Border>("Aviso").BeginAnimation(UIElement.OpacityProperty, aviso);
        Anunciar(t);
    }
    // fala no leitor de tela sem tirar o foco de onde esta
    void Anunciar(string t) { var p = UIElementAutomationPeer.CreatePeerForElement(w); if (p != null) try { p.RaiseNotificationEvent(AutomationNotificationKind.Other, AutomationNotificationProcessing.MostRecent, t, "SharpWindow"); } catch { } }
    void Focar(string nome) { w.Dispatcher.BeginInvoke(new Action(() => { var x = E<FrameworkElement>(nome); if (x != null && x.IsVisible) x.Focus(); }), DispatcherPriority.Input);
    }
    void Tema() {
        foreach (var c in claro ? Claro : Escuro) w.Resources[c.Key] = Cor(c.Value);
        var b = E<Button>("BtTema"); string t = claro ? "Usar tema escuro" : "Usar tema claro"; b.Content = Traco(claro ? Lua : Sol, 18, "Fg", 1.8); b.ToolTip = t; AutomationProperties.SetName(b, t);
    }
    // Janela estreita: a previa some antes de espremer o texto. Janela grande: a previa cresce junto.
    void Medidas() {
        double l = E<Grid>("Raiz").ActualWidth, a = E<Grid>("Raiz").ActualHeight; if (l < 1) return;
        var lat = E<Border>("Lateral"); lat.Width = Math.Max(380, Math.Min(600, Math.Min(l * 0.32, (a - 390) / 1.03 + 47))); lat.Visibility = pagina != 3 && l >= 1080 ? Visibility.Visible : Visibility.Collapsed;
        bool p = l >= 960; E<DockPanel>("Palco").Visibility = p ? Visibility.Visible : Visibility.Collapsed; E<ColumnDefinition>("ColPalco").Width = p ? new GridLength(616, GridUnitType.Star) : new GridLength(0); E<ColumnDefinition>("ColVao").Width = new GridLength(p ? 64 : 0);
        Grid.SetColumnSpan(E<Grid>("Paginas"), pagina == 3 ? 2 : 1); E<Grid>("Paginas").ColumnDefinitions[0].MaxWidth = pagina == 3 ? 1700 : 1130;
    }
    // linhas "titulo|explicacao": em colunas, ou numeradas com a primeira em cor de alerta
    void Numerada(StackPanel p, bool numeros, params string[] t) {
        for (int i = 0; i < t.Length; i++) {
            var q = t[i].Split('|'); var d = new DockPanel(); var fio = new Border { Style = (Style)w.FindResource("Fio"), Padding = new Thickness(0, numeros ? 12 : 10, 0, numeros ? 12 : 10), Child = d };
            if (numeros) { var n = Tx((i + 1).ToString(), 18, i == 0 ? "Warn" : "Fg", true); n.Width = 36; n.VerticalAlignment = VerticalAlignment.Top; d.Children.Add(n); var s = new StackPanel(); s.Children.Add(Tx(q[0], 15, "Fg", true)); s.Children.Add(Tx(q[1], 14, "Mut", false)); d.Children.Add(s); }
            else { var n = Tx(q[0], 14, "Fg", true); n.Width = 166; d.Children.Add(n); d.Children.Add(Tx(q[1], 14, "Mut", false)); }
            p.Children.Add(fio);
        }
    }

    // ---------- lista de ajustes ----------
    int continuam;
    void Carregar() {
        grupos.Clear(); itens.Clear(); continuam = 0; E<StackPanel>("Lista").Children.Clear(); E<StackPanel>("ListaContinua").Children.Clear();
        var d = (IDictionary)new JavaScriptSerializer { MaxJsonLength = int.MaxValue }.DeserializeObject(TextoRecurso((dez ? "w10" : "w11") + "/ajustes.json"));
        Func<IDictionary, string, string> s = (x, k) => x.Contains(k) ? x[k] as string : null;
        foreach (IDictionary g in (IEnumerable)d["grupos"]) {
            var n = new Grupo { Nome = s(g, "nome"), Texto = s(g, "texto"), Tipo = s(g, "tipo") };
            foreach (IDictionary i in (IEnumerable)g["itens"]) { var t = new Item { Id = s(i, "id"), Nome = s(i, "nome"), Texto = s(i, "texto"), Aviso = s(i, "aviso"), Precisa = s(i, "precisa"), Grupo = n }; n.Itens.Add(t); itens.Add(t.Id, t); }
            grupos.Add(n);
        }
        dependencias = new ArrayList(); foreach (var x in (IEnumerable)d["dependencias"]) dependencias.Add(x);
        foreach (IDictionary c in (IEnumerable)d["continua"]) { continuam++; var t = Nome(s(c, "nome"), s(c, "texto")); t.Margin = new Thickness(8, 12, 8, 12); E<StackPanel>("ListaContinua").Children.Add(new Border { Style = (Style)w.FindResource("Fio"), BorderThickness = new Thickness(0, 0, 0, 1), Child = t, Tag = Simples(s(c, "nome") + " " + s(c, "texto")) }); }
    }
    static string Verbo(string t) { return t == "remover" ? "Remover" : t == "ajustar" ? "Ajustar" : "Incluir"; }
    static string VerboNao(string t) { return t == "remover" ? "Vai ficar" : t == "ajustar" ? "De fábrica" : "Não incluir"; }
    static string Itens(int n) { return n == 1 ? "1 item" : n + " itens"; }
    StackPanel Nome(string nome, string texto) { var p = new StackPanel { VerticalAlignment = VerticalAlignment.Center }; p.Children.Add(Tx(nome, 15, "Fg", true)); p.Children.Add(Tx(texto, 14, "Mut", false)); return p; }
    void MontarLista() {
        var chave = (Style)w.FindResource("Chave"); var liso = (Style)w.FindResource("Liso");
        foreach (var gx in grupos) {
            var g = gx; var topo = new DockPanel();
            KeyboardNavigation.SetTabNavigation(topo, KeyboardNavigationMode.Local); g.Chave = new Chave { TabIndex = 2, Style = chave, Margin = new Thickness(16, 0, 12, 0) }; AutomationProperties.SetName(g.Chave, Verbo(g.Tipo) + " grupo: " + g.Nome); g.Chave.Acao = () => TrocarGrupo(g);
            DockPanel.SetDock(g.Chave, Dock.Right); topo.Children.Add(g.Chave);
            var cab = new DockPanel { Margin = new Thickness(8, 12, 8, 12) }; g.Seta = Linha(Direita, "Mut", 2.4); var seta = Quadro(g.Seta, 14); seta.Margin = new Thickness(0, 0, 14, 0); cab.Children.Add(seta);
            g.Conta = Tx("", 14, "Mut", false); g.Conta.VerticalAlignment = VerticalAlignment.Center; g.Conta.Margin = new Thickness(12, 0, 0, 0); DockPanel.SetDock(g.Conta, Dock.Right); cab.Children.Add(g.Conta); cab.Children.Add(Nome(g.Nome, g.Texto));
            g.Abrir = new Dobra { TabIndex = 1, Style = liso, Content = cab }; AutomationProperties.SetName(g.Abrir, "Grupo: " + g.Nome + ". " + g.Texto); g.Abrir.Click += (s, e) => { if (busca == "") { g.Aberto = !g.Aberto; Filtrar(); } }; topo.Children.Add(g.Abrir);
            g.Corpo = new StackPanel { Margin = new Thickness(36, 0, 12, 10) };
            foreach (var ix in g.Itens) {
                var i = ix; var l = new DockPanel { Margin = new Thickness(0, 6, 0, 6) };
                i.Chave = new Chave { Style = chave, Margin = new Thickness(16, 0, 0, 0) }; AutomationProperties.SetName(i.Chave, Verbo(g.Tipo) + ": " + i.Nome); i.Chave.Acao = () => TrocarItem(i); DockPanel.SetDock(i.Chave, Dock.Right); l.Children.Add(i.Chave);
                i.Estado = Tx(VerboNao(g.Tipo), 14, "Mut", false); i.Estado.VerticalAlignment = VerticalAlignment.Center; i.Estado.Margin = new Thickness(16, 0, 0, 0); DockPanel.SetDock(i.Estado, Dock.Right); l.Children.Add(i.Estado);
                var t = new StackPanel(); i.Titulo = Tx(i.Nome, 14, "Fg", true); t.Children.Add(i.Titulo); t.Children.Add(Tx(i.Texto, 14, "Mut", false));
                if (i.Aviso != null) { var a = new DockPanel(); var ai = Traco(Alerta, 14, "Warn", 2); ai.Margin = new Thickness(0, 3, 6, 0); ai.VerticalAlignment = VerticalAlignment.Top; a.Children.Add(ai); a.Children.Add(Tx(i.Aviso, 14, "Warn", false)); t.Children.Add(a); i.LinhaAviso = a; }
                l.Children.Add(t); i.Linha = l; g.Corpo.Children.Add(l);
            }
            var tudo = new StackPanel(); tudo.Children.Add(new Border { Style = (Style)w.FindResource("Linha"), Child = topo }); tudo.Children.Add(g.Corpo);
            g.Caixa = new Border { Style = (Style)w.FindResource("Fio"), BorderThickness = new Thickness(0, 0, 0, 1), Child = tudo }; E<StackPanel>("Lista").Children.Add(g.Caixa);
        }
    }
    bool Vale(Item i) { return total || i.Ligado; }
    void TrocarGrupo(Grupo g) {
        if (total) return;
        // com busca, so mexe no que esta na tela
        var vistos = g.Itens.Where(i => i.Linha.Visibility == Visibility.Visible).ToList(); bool liga = !vistos.All(i => i.Ligado); foreach (var i in vistos) { i.Ligado = liga; if (liga && i.Precisa != null) itens[i.Precisa].Ligado = true; } Coerente(); Atualizar();
    }
    void TrocarItem(Item i) {
        if (total) return;
        i.Ligado = !i.Ligado; if (i.Ligado && i.Precisa != null) itens[i.Precisa].Ligado = true; Coerente(); Atualizar();
    }
    void Coerente() { foreach (var i in itens.Values) if (i.Precisa != null && !itens[i.Precisa].Ligado) i.Ligado = false; }
    bool Personalizado { get { return !total && itens.Values.Any(i => !i.Ligado); } }
    int Conta(string tipo) { return itens.Values.Count(i => i.Grupo.Tipo == tipo && Vale(i)); }
    void Atualizar() {
        var soLivre = total ? Visibility.Collapsed : Visibility.Visible;
        foreach (var g in grupos) {
            int n = g.Itens.Count(Vale), m = g.Itens.Count; g.Chave.IsChecked = n == m ? true : n == 0 ? false : (bool?)null; g.Chave.Visibility = soLivre; ((FrameworkElement)g.Abrir.Content).Margin = new Thickness(8, 12, total ? 20 : 8, 12); g.Conta.Text = n == m ? Itens(m) : n + " de " + m;
            foreach (var i in g.Itens) {
                bool v = Vale(i); i.Chave.IsChecked = v; i.Chave.Visibility = soLivre; i.Estado.Visibility = v ? Visibility.Collapsed : Visibility.Visible;
                i.Titulo.SetResourceReference(TextBlock.ForegroundProperty, v ? "Fg" : "Mut"); if (i.LinhaAviso != null) i.LinhaAviso.Visibility = v ? Visibility.Visible : Visibility.Collapsed;
            }
        }
        E<TextBlock>("SubModo").Text = total ? "Tudo abaixo está incluído, do jeito que testamos." : "Desligue o que você prefere manter como vem de fábrica.";
        E<TextBlock>("NRem").Text = Conta("remover").ToString(); E<TextBlock>("NAju").Text = Conta("ajustar").ToString(); E<TextBlock>("NIns").Text = Conta("instalar").ToString();
        IDictionary dica = null; foreach (IDictionary d in dependencias) if (!Vale(itens[(string)d["quando_fica"]]) && Vale(itens[(string)d["quando_sai"]])) dica = d;
        E<Border>("Dica").Visibility = dica == null ? Visibility.Collapsed : Visibility.Visible;
        if (dica != null) { E<TextBlock>("DicaTexto").Text = (string)dica["texto"]; E<Button>("DicaBotao").Content = dica["botao"]; E<Button>("DicaBotao").Tag = dica; if (dicaDita == null) Anunciar((string)dica["texto"]); } dicaDita = dica == null ? null : "sim";
        Func<string, bool> fica = id => id == "" || !Vale(itens[id]); mini.Mostrar(fica); palco.Mostrar(fica); Filtrar(); Rodape();
    }
    static readonly string[] Abas = { "remover", "Removidos", "ajustar", "Ajustados", "instalar", "Instalados", "continua", "Continuam iguais" };
    string buscaDita = "", dicaDita;
    bool Acha(string t) { t = Simples(t); return busca.Split(new[] { ' ' }, StringSplitOptions.RemoveEmptyEntries).All(p => t.Contains(p)); }
    void Filtrar() {
        var achados = new Dictionary<string, int> { { "remover", 0 }, { "ajustar", 0 }, { "instalar", 0 }, { "continua", 0 } };
        foreach (var g in grupos) {
            bool nome = Acha(g.Nome + " " + g.Texto); int n = 0;
            foreach (var i in g.Itens) { bool ok = nome || Acha(g.Nome + " " + g.Texto + " " + i.Nome + " " + i.Texto); i.Linha.Visibility = ok ? Visibility.Visible : Visibility.Collapsed; if (ok) n++; }
            achados[g.Tipo] += n; g.Caixa.Visibility = n > 0 && aba == g.Tipo ? Visibility.Visible : Visibility.Collapsed;
            bool aberto = g.Aberto || busca != ""; g.Corpo.Visibility = aberto ? Visibility.Visible : Visibility.Collapsed; g.Seta.Data = Desenho(aberto ? Baixo : Direita); if (g.Abrir.Aberta != aberto) { g.Abrir.Aberta = aberto; var pr = UIElementAutomationPeer.FromElement(g.Abrir); if (pr != null) pr.RaisePropertyChangedEvent(ExpandCollapsePatternIdentifiers.ExpandCollapseStateProperty, aberto ? ExpandCollapseState.Collapsed : ExpandCollapseState.Expanded, aberto ? ExpandCollapseState.Expanded : ExpandCollapseState.Collapsed); }
        }
        foreach (Border b in E<StackPanel>("ListaContinua").Children) { bool ok = Acha((string)b.Tag); b.Visibility = ok ? Visibility.Visible : Visibility.Collapsed; if (ok) achados["continua"]++; }
        E<StackPanel>("ListaContinua").Visibility = aba == "continua" ? Visibility.Visible : Visibility.Collapsed; var fora = new List<string>();
        for (int k = 0; k < Abas.Length; k += 2) {
            string q = Abas[k]; var r = E<RadioButton>("Aba" + char.ToUpperInvariant(q[0]) + q.Substring(1)); string n = (q == "continua" ? continuam : Conta(q)).ToString();
            r.Tag = n; AutomationProperties.SetName(r, Abas[k + 1] + ", " + n); if (achados[q] > 0 && q != aba) fora.Add(Abas[k + 1]);
        }
        var x = E<TextBlock>("SemResultado"); x.Visibility = achados[aba] == 0 ? Visibility.Visible : Visibility.Collapsed; x.Text = "Nada com esse nome nesta lista. " + (fora.Count > 0 ? "Tem em: " + string.Join(", ", fora.ToArray()) + "." : "Tente outra palavra ou apague a busca."); if (achados[aba] == 0 && busca != buscaDita) Anunciar(x.Text); buscaDita = busca;
    }

    // ---------- navegacao ----------
    void Passos() {
        var p = E<StackPanel>("Passos"); p.Children.Clear(); var nomes = new[] { "Windows", "O que muda", "ISO oficial", "Montagem", "Pronto" };
        for (int i = 0; i < 5; i++) {
            int n = i; bool on = i == pagina, ok = i < pagina || pagina == 4, livre = !montando && pagina < 4 && i < 3 && !on;
            var l = new StackPanel { Orientation = Orientation.Horizontal }; if (ok) { var c = Traco(Certo, 16, "Ok", 2.6); c.Margin = new Thickness(0, 0, 8, 0); l.Children.Add(c); } else l.Children.Add(new TextBlock { Text = (i + 1).ToString(), MinWidth = 10, Margin = new Thickness(0, 0, 8, 0) }); l.Children.Add(new TextBlock { Text = nomes[i] });
            var b = new Button { Style = (Style)w.FindResource("Etapa"), Content = l, Tag = on ? "atual" : null, IsEnabled = livre || on, Focusable = livre, Cursor = livre ? Cursors.Hand : Cursors.Arrow }; AutomationProperties.SetName(b, "Etapa " + (i + 1) + ": " + nomes[i] + (on ? ", atual" : ok ? ", concluída" : "")); if (livre) b.Click += (s, e) => Ir(n); p.Children.Add(b);
        }
    }
    void Ir(int p) {
        if (p < 0 || p > 4) return; pagina = p; for (int i = 0; i < 5; i++) paginas[i].Visibility = i == p ? Visibility.Visible : Visibility.Collapsed; paginas[p].BeginAnimation(UIElement.OpacityProperty, new DoubleAnimation(0, 1, TimeSpan.FromMilliseconds(120))); if (paginas[p] is ScrollViewer) ((ScrollViewer)paginas[p]).ScrollToTop();
        E<StackPanel>("Comparar").Visibility = p == 4 ? Visibility.Collapsed : Visibility.Visible; E<Viewbox>("MiniLugar").Cursor = p == 4 ? Cursors.Arrow : Cursors.SizeWE; mini.Cortar(p == 4 ? 100 : E<Slider>("Corte").Value); Medidas(); Passos(); Rodape(); Focar(p == 3 ? "MontaTitulo" : p == 2 && iso != null ? "IsoTitulo" : "T" + p);
    }
    void Rodape() {
        E<TextBlock>("ResumoModo").Text = pagina == 0 ? "Nada muda neste PC: o aplicativo só cria um arquivo ISO novo." : Win + " Pro, " + (Personalizado ? "personalizado" : "limpeza total");
        E<Button>("BtRestaurar").Visibility = Personalizado && pagina == 1 ? Visibility.Visible : Visibility.Collapsed;
        var v = E<Button>("BtVoltar"); v.Visibility = pagina == 0 ? Visibility.Collapsed : Visibility.Visible; v.Content = montando ? "Cancelar" : pagina == 4 ? "Montar outra ISO" : "Voltar"; v.IsEnabled = true;
        var n = E<Button>("BtProximo"); n.Visibility = pagina > 2 ? Visibility.Collapsed : Visibility.Visible; n.Content = pagina == 2 ? "Montar a ISO" : "Continuar"; n.IsEnabled = pagina != 2 || isoOk;
    }
    void Proximo() {
        if (pagina < 2) Ir(pagina + 1);
        else if (pagina == 2) Montar();
    }

    // ---------- ISO oficial ----------
    static string Livre(string f) { string b = Path.Combine(Path.GetDirectoryName(f), Path.GetFileNameWithoutExtension(f)), r = b; int n = 2; while (File.Exists(r + ".iso") || File.Exists(r + ".relatorio.txt") || File.Exists(r + ".parcial.iso")) r = b + "-" + n++; return r + ".iso"; }
    static string Pasta(string f) { string d = Path.GetDirectoryName(f), n = Path.GetFileName(d); return string.IsNullOrEmpty(n) ? d : n; }
    void MostrarDestino() { var t = E<TextBlock>("Destino"); t.Text = destino == null ? "" : Path.Combine(Pasta(destino), Path.GetFileName(destino)); t.ToolTip = destino; AutomationProperties.SetHelpText(t, destino ?? ""); }
    readonly string[] Provas = { "Instalador e boot assinados pela Microsoft", "", "Idioma inglês (Estados Unidos)", "Sem arquivos de instalação automática de terceiros" };
    // aprovada: lista simples; recusada: linhas com divisoria, a que falhou primeiro
    Border LinhaProva(string desenho, string cor, string texto, bool forte, bool fio) {
        var d = new DockPanel(); var i = Traco(desenho, 18, cor, 2.4); i.Margin = new Thickness(0, 1, 10, 0); i.VerticalAlignment = VerticalAlignment.Top; d.Children.Add(i); var x = Tx(texto, 14, "Fg", forte); d.Children.Add(x);
        if (desenho != Menos) AutomationProperties.SetName(x, (desenho == Xis ? "Falhou: " : "Certo: ") + texto); return new Border { Style = (Style)w.FindResource("Fio"), BorderThickness = new Thickness(0, 0, 0, fio ? 1 : 0), Padding = fio ? new Thickness(0, 10, 0, 10) : new Thickness(0, 0, 0, 10), Child = d };
    }
    // estado da tela da ISO: "vazia", "conferindo", "certa" ou "recusada" (com o motivo)
    void MostrarIso(string estado, Recusa r) {
        bool ok = estado == "certa", mal = estado == "recusada"; E<DockPanel>("IsoVazia").Visibility = estado == "vazia" ? Visibility.Visible : Visibility.Collapsed; E<StackPanel>("IsoArquivo").Visibility = estado == "vazia" ? Visibility.Collapsed : Visibility.Visible; E<ScrollViewer>("P2").ScrollToTop(); Rodape(); if (estado == "vazia") return;
        E<TextBlock>("IsoTitulo").Text = ok ? "Sua ISO passou em tudo" : mal ? r.Titulo : "Conferindo a sua ISO"; E<TextBlock>("IsoTexto").Text = ok ? "É a ISO oficial, na versão certa. O arquivo original não é alterado." : mal ? r.Texto : "Leva alguns segundos. O arquivo original não é alterado.";
        E<TextBlock>("IsoNome").Text = Path.GetFileName(iso); E<TextBlock>("IsoNome").ToolTip = iso; var d = E<TextBlock>("IsoDetalhe"); d.Text = ok ? (isoInfo == "" ? "Pronta para usar" : isoInfo) : mal ? r.Curto : "Aguarde..."; d.FontWeight = mal ? FontWeights.SemiBold : FontWeights.Normal; d.SetResourceReference(TextBlock.ForegroundProperty, mal ? "Err" : "Mut");
        var l = E<Border>("IsoLinha"); l.SetResourceReference(Border.BackgroundProperty, mal ? "Bg" : "Side"); l.SetResourceReference(Border.BorderBrushProperty, mal ? "Err" : "Side"); E<Border>("IsoIcone").Child = Traco(mal ? Alerta : Disco, 32, ok ? "Ok" : mal ? "Err" : "Mut", 1.7);
        E<Button>("BtTrocar").Visibility = ok || mal ? Visibility.Visible : Visibility.Collapsed; E<StackPanel>("IsoSalvar").Visibility = ok ? Visibility.Visible : Visibility.Collapsed; E<Button>("BtBaixar").Visibility = mal && r.Baixar ? Visibility.Visible : Visibility.Collapsed;
        var p = E<StackPanel>("Checagens"); p.Children.Clear(); p.Margin = mal ? new Thickness(0, 20, 0, 0) : new Thickness(20, 16, 0, 0); if (mal && r.Falhou != null) p.Children.Add(LinhaProva(Xis, "Err", r.Falhou, true, true));
        for (int i = 0; i < Provas.Length; i++) if (!mal) p.Children.Add(LinhaProva(ok ? Certo : Menos, ok ? "Ok" : "Ctl", Provas[i], false, mal)); else if (r.Passou.Contains(i)) p.Children.Add(LinhaProva(Certo, "Ok", Provas[i], false, mal));
        if (pagina == 2) Focar("IsoTitulo"); Anunciar(E<TextBlock>("IsoTitulo").Text + ". " + E<TextBlock>("IsoTexto").Text);
    }
    void TirarIso() { if (proc != null) return; iso = null; isoOk = false; isoInfo = ""; if (!pastaEscolhida) destino = null; MostrarDestino(); E<TextBox>("Sha").Text = ""; MostrarIso("vazia", null); }
    void Conferir(string f) {
        if (proc != null) { Avisar("Espere terminar a conferência."); return; }
        iso = f; isoOk = false; isoInfo = ""; E<TextBox>("Sha").Text = ""; destino = Livre(pastaEscolhida && destino != null ? destino : Path.Combine(Path.GetDirectoryName(f), NomeIso)); MostrarDestino(); MostrarIso("conferindo", null);
        Rodar(new Dictionary<string, object> { { "acao", "conferir" }, { "windows", dez ? "10" : "11" }, { "iso", f } }, (ok, erro) => { isoOk = ok; MostrarIso(ok ? "certa" : "recusada", ok ? null : new Recusa(erro, dez)); });
    }

    // ---------- montagem ----------
    void Montar() {
        string sha = Regex.Replace(E<TextBox>("Sha").Text, @"\s", ""); if (sha != "" && !Regex.IsMatch(sha, "^[0-9A-Fa-f]{64}$")) { Avisar("O SHA-256 precisa ter 64 letras e números. Cole de novo ou deixe vazio."); return; }
        if (!File.Exists(iso)) { Avisar("A ISO oficial não está mais no lugar. Escolha de novo."); TirarIso(); return; }
        destino = Livre(destino); MostrarDestino(); var fora = itens.Values.Where(i => !Vale(i)).ToList();
        string resumo = fora.Count == 0 ? "Limpeza total" : "Personalizado; " + fora.Count + (fora.Count == 1 ? " item deixado" : " itens deixados") + " de fora: " + string.Join("; ", fora.Select(i => i.Nome).ToArray());
        montando = true; etapaVista = -1; Avancar(1, 0); E<TextBlock>("Porcento").Text = "0%"; mostrado = 0; palco.Cortar(0); E<TextBlock>("MontaTitulo").Text = "Montando a sua ISO"; E<TextBlock>("MontaSub").Text = "Leva alguns minutos. Pode continuar usando o PC."; Ir(3);
        SetThreadExecutionState(0x80000001); w.TaskbarItemInfo.ProgressState = TaskbarItemProgressState.Normal;
        relogio = new DispatcherTimer { Interval = TimeSpan.FromMilliseconds(60) }; relogio.Tick += (s, e) => Pintar(); relogio.Start();
        Rodar(new Dictionary<string, object> { { "acao", "montar" }, { "windows", dez ? "10" : "11" }, { "iso", iso }, { "saida", destino }, { "sha256", sha }, { "dono", Process.GetCurrentProcess().Id }, { "resumo", resumo }, { "desligar", fora.Select(i => i.Id).ToArray() } }, (ok, erro) => {
            montando = false; relogio.Stop(); SetThreadExecutionState(0x80000000); w.TaskbarItemInfo.ProgressState = TaskbarItemProgressState.None; if (fechar) { w.Close(); return; }
            string resto = Path.ChangeExtension(destino, ".parcial.iso"); bool sobrou = !ok && File.Exists(resto); if (sobrou) try { File.Delete(resto); sobrou = false; } catch { }
            string sobra = sobrou ? " Sobrou um arquivo incompleto, que você pode apagar: " + resto : "";
            if (ok) { E<TextBlock>("FimNome").Text = Path.GetFileName(destino); E<TextBlock>("FimPasta").Text = "Em " + Pasta(destino) + ", com o relatório ao lado"; E<TextBlock>("FimPasta").ToolTip = Path.GetDirectoryName(destino); Ir(4); if (!w.IsActive) Piscar(); }
            else if (erro.Contains("cancelada")) { Ir(2); Avisar("Montagem cancelada." + (sobrou ? sobra : " Nada ficou pela metade no disco.")); }
            else { E<TextBlock>("MontaTitulo").Text = "Não deu para montar a ISO"; E<TextBlock>("MontaSub").Text = Traduzir(erro) + sobra; Focar("MontaTitulo"); Anunciar("Não deu para montar a ISO. " + E<TextBlock>("MontaSub").Text); E<TextBlock>("Porcento").Text = "Parou"; Etapas(etapaVista, true); Passos(); Rodape(); } });
    }
    // etapas do Montar-ISO.ps1 -> faixa da barra geral (pelo tempo medio de cada uma)
    static readonly double[] De = { 0, 0, 1, 24, 27, 62 }, Ate = { 0, 1, 24, 27, 62, 100 }; int etapaVista = -1;
    void Avancar(int etapa, int pct) {
        if (etapa < 1 || etapa > 5) return; alvo = De[etapa] + (Ate[etapa] - De[etapa]) * Math.Min(100, pct) / 100; int n = etapa == 1 ? 0 : etapa <= 3 ? 1 : etapa - 2; if (n != etapaVista) { etapaVista = n; Etapas(n, false); Anunciar(NomesEtapas[n]); }
    }
    static readonly string[] NomesEtapas = { "Preparando seus ajustes", "Conferindo a ISO oficial", "Gravando a ISO nova", "Conferindo arquivo por arquivo" };
    void Etapas(int n, bool parou) {
        var p = E<StackPanel>("Etapas"); p.Children.Clear(); var t = NomesEtapas;
        for (int i = 0; i < 4; i++) {
            var d = new DockPanel(); var c = Traco(i < n ? Certo : i > n ? Menos : parou ? Xis : Direita, 18, i < n ? "Ok" : i > n ? "Ctl" : parou ? "Err" : "Acc", 2.4); c.Margin = new Thickness(0, 0, 12, 0); d.Children.Add(c);
            var e = Tx(i < n ? "Feito" : i > n ? "" : parou ? "Parou aqui" : "Agora", 14, i == n && parou ? "Err" : "Mut", false); DockPanel.SetDock(e, Dock.Right); e.Margin = new Thickness(12, 0, 0, 0); d.Children.Add(e); d.Children.Add(Tx(t[i], 14, i > n ? "Mut" : "Fg", i == n)); p.Children.Add(new Border { Style = (Style)w.FindResource("Fio"), Padding = new Thickness(0, 12, 0, 12), Child = d });
        }
    }
    void Pintar() { mostrado += (alvo - mostrado) * 0.12; E<TextBlock>("Porcento").Text = (int)Math.Min(99, Math.Round(mostrado)) + "%"; E<ProgressBar>("Barra").Value = mostrado; w.TaskbarItemInfo.ProgressValue = mostrado / 100; palco.Cortar(mostrado); }
    public static string Traduzir(string e) {
        var m = Regex.Match(e, @"^A ISO esta em (\S+)\. "); if (m.Success) return "O idioma dela é " + m.Groups[1].Value + ", e precisa ser inglês dos Estados Unidos (en-US). Data, moeda e teclado brasileiros já vêm configurados.";
        m = Regex.Match(e, @"identifica como build ([\d.]+), e o (.+) e a (\d+)"); if (m.Success) return "Ela é da build " + m.Groups[1].Value + ", e o Sharp Window usa o " + m.Groups[2].Value + " (" + m.Groups[3].Value + ").";
        m = Regex.Match(e, @"Falta espaco em (\S+): sao necessarios (\S+) GB"); if (m.Success) return "Falta espaço no disco " + m.Groups[1].Value.Substring(0, 1) + ". São necessários " + m.Groups[2].Value + " GB livres.";
        if (e.Contains("ja foi modificada")) return "Ela já foi modificada. Use a ISO oficial da Microsoft.";
        if (e.Contains("assinatura valida")) return "Os arquivos dela não têm a assinatura da Microsoft. Use a ISO oficial.";
        if (e.Contains("Nao parece uma ISO") || e.Contains("nao tem sources")) return "Não parece uma ISO de instalação do Windows.";
        if (e.Contains("edicao Pro")) return "Ela não tem a edição Pro, usada pelo Sharp Window.";
        if (e.Contains("64 bits")) return "Ela precisa ser de 64 bits.";
        if (e.Contains("SHA-256 NAO bate")) return "O SHA-256 não bate com o código informado. A ISO está corrompida ou não é a oficial. Baixe de novo no site da Microsoft.";
        if (e.Contains("usa FAT32")) return "Essa unidade usa FAT32, que não aceita arquivos acima de 4 GB. Escolha outra pasta.";
        if (e.Contains("A pasta de saida nao existe")) return "A pasta escolhida para salvar não existe mais. Escolha outra.";
        if (e.Contains("Ja existe:")) return "Já existe um arquivo com esse nome na pasta. Volte e tente de novo.";
        if (Estragada(e)) return "O arquivo está incompleto ou corrompido. Baixe de novo no site da Microsoft.";
        if (e.Contains("letra de unidade")) return "O Windows não conseguiu abrir a ISO como uma unidade. Reinicie o PC e tente de novo.";
        if (e.Contains("being used by another process") || e.Contains("sendo usado por outro processo")) return "Outro programa está usando o arquivo. Feche-o e tente de novo.";
        if (e.Contains("Sem permissao para gravar") || Regex.IsMatch(e, "Access to the path .* is denied|Acesso (ao caminho .* foi )?negado")) return "O Windows não deixa gravar nessa pasta. Volte e escolha outra em Alterar.";
        return "Detalhe do erro: " + e;
    }
    public static bool Estragada(string e) { return Regex.IsMatch(e, "corrupt|unreadable|corrompid|ileg[ií]vel|incompleta ou danificada", RegexOptions.IgnoreCase); }

    // ---------- ponte com os scripts ----------
    void Preparar() { // extrai de novo a cada uso, para rodar sempre os scripts que vieram no aplicativo
        if (dirMotor == null) dirMotor = Path.Combine(Path.GetTempPath(), "SharpWindow-" + Guid.NewGuid().ToString("N")); Directory.CreateDirectory(dirMotor);
        foreach (var n in new[] { "Motor.ps1", "Aplicar-Ajustes.ps1", "Montar-ISO.ps1", "MontadorIso.psm1", dez ? "w10/ajustes.json" : "w11/ajustes.json", dez ? "w10/autounattend-montador.xml" : "w11/autounattend-montador.xml" }) using (var s = Recurso(n)) using (var f = File.Create(Path.Combine(dirMotor, Path.GetFileName(n)))) s.CopyTo(f);
    }
    // pastas deixadas por uma queda do aplicativo ou do PC
    static void LimparAntigas() {
        System.Threading.ThreadPool.QueueUserWorkItem(x => { try { foreach (var d in Directory.GetDirectories(Path.GetTempPath(), "SharpWindow-*")) if (Regex.IsMatch(Path.GetFileName(d), "^SharpWindow-[0-9a-f]{32}$") && Directory.GetLastWriteTimeUtc(d) < DateTime.UtcNow.AddDays(-1)) try { Directory.Delete(d, true); } catch { } } catch { } });
    }
    void Rodar(Dictionary<string, object> pedido, Action<bool, string> fim) {
        try {
            Preparar(); string c = Path.Combine(dirMotor, "cancelar"); if (File.Exists(c)) File.Delete(c); File.WriteAllText(Path.Combine(dirMotor, "pedido.json"), new JavaScriptSerializer().Serialize(pedido), new UTF8Encoding(false));
            var p = new Process { StartInfo = new ProcessStartInfo(Path.Combine(Environment.SystemDirectory, @"WindowsPowerShell\v1.0\powershell.exe"), "-NoProfile -NonInteractive -ExecutionPolicy Bypass -File \"" + Path.Combine(dirMotor, "Motor.ps1") + "\"") { UseShellExecute = false, CreateNoWindow = true, RedirectStandardOutput = true, RedirectStandardError = true, StandardOutputEncoding = new UTF8Encoding(false) } }; p.StartInfo.EnvironmentVariables.Remove("PSModulePath"); // aberto pelo PowerShell 7, herdaria modulos que o 5.1 nao carrega
            bool ok = false; string erro = "O PowerShell parou antes de terminar."; var ruido = new StringBuilder();
            p.ErrorDataReceived += (s, e) => { if (e.Data != null) lock (ruido) ruido.Append(e.Data).Append(' '); };
            p.OutputDataReceived += (s, e) => {
                if (e.Data == null) { p.WaitForExit(500); w.Dispatcher.BeginInvoke(new Action(() => { proc = null; if (!ok && erro.StartsWith("O PowerShell") && ruido.Length > 0) erro += " " + ruido; fim(ok, erro); })); return; }
                string l = e.Data; var m = Regex.Match(l, @"^#P (\d+) (\d+)$");
                if (m.Success) w.Dispatcher.BeginInvoke(new Action(() => { if (montando) Avancar(int.Parse(m.Groups[1].Value), int.Parse(m.Groups[2].Value)); }));
                else if (l == "#OK") ok = true; else if (l.StartsWith("#ERRO ")) erro = l.Substring(6);
                else if (l.StartsWith("#INFO ")) { var i = Regex.Match(l, @"build ([\d.]+)"); if (i.Success) isoInfo = "Build " + i.Groups[1].Value; } };
            proc = p; p.Start(); p.BeginOutputReadLine(); p.BeginErrorReadLine();
        } catch (Exception x) { proc = null; fim(false, x.Message); }
    }
    void Cancelar() { try { File.WriteAllText(Path.Combine(dirMotor, "cancelar"), ""); } catch { } E<Button>("BtVoltar").IsEnabled = false; E<TextBlock>("MontaSub").Text = "Cancelando e apagando o arquivo incompleto..."; }
    void AoFechar(object s, System.ComponentModel.CancelEventArgs e) {
        if (!montando) return; e.Cancel = true; if (fechar) return;
        if (MessageBox.Show(w, "A ISO ainda está sendo montada. Cancelar e sair?", "Sharp Window", MessageBoxButton.YesNo, MessageBoxImage.Question) != MessageBoxResult.Yes) return;
        if (montando) { fechar = true; Cancelar(); } else e.Cancel = false; // terminou com a pergunta aberta
    }
    void Limpar() { if (dirMotor == null) return; try { if (proc != null) proc.WaitForExit(8000); Directory.Delete(dirMotor, true); } catch { } }
    void Piscar() { var i = new FLASHWINFO { hwnd = new WindowInteropHelper(w).Handle, dwFlags = 14, uCount = 4 }; i.cbSize = (uint)Marshal.SizeOf(i); FlashWindowEx(ref i); }
    [StructLayout(LayoutKind.Sequential)] struct FLASHWINFO { public uint cbSize; public IntPtr hwnd; public uint dwFlags, uCount, dwTimeout; }
    [DllImport("user32.dll")] static extern bool FlashWindowEx(ref FLASHWINFO i);
    [DllImport("user32.dll")] static extern bool SetForegroundWindow(IntPtr h); [DllImport("user32.dll")] static extern bool IsIconic(IntPtr h); [DllImport("user32.dll")] static extern bool ShowWindow(IntPtr h, int c);
    [StructLayout(LayoutKind.Sequential)] struct RET { public int L, T, R, B; }
    [StructLayout(LayoutKind.Sequential)] struct MONITOR { public int Tam; public RET Tudo, Util; public int Marcas; }
    [StructLayout(LayoutKind.Sequential)] struct LIMITES { public int Rx, Ry, MaxL, MaxA, MaxX, MaxY, MinL, MinA, TrL, TrA; }
    [DllImport("user32.dll")] static extern IntPtr MonitorFromWindow(IntPtr h, int f); [DllImport("user32.dll")] static extern bool GetMonitorInfo(IntPtr m, ref MONITOR i);
    // Janela sem moldura maximizada cobriria a barra de tarefas: limita a area util do monitor
    IntPtr Mensagem(IntPtr h, int msg, IntPtr wp, IntPtr lp, ref bool feito) {
        if (msg != 0x24) return IntPtr.Zero; var i = new MONITOR(); i.Tam = Marshal.SizeOf(i); if (!GetMonitorInfo(MonitorFromWindow(h, 2), ref i)) return IntPtr.Zero;
        var l = (LIMITES)Marshal.PtrToStructure(lp, typeof(LIMITES)); var u = i.Util; bool cheia = u.B == i.Tudo.B && u.T == i.Tudo.T && u.L == i.Tudo.L && u.R == i.Tudo.R; // barra que se esconde: deixa 1 px para ela voltar
        l.MaxX = u.L - i.Tudo.L; l.MaxY = u.T - i.Tudo.T; l.MaxL = u.R - u.L; l.MaxA = u.B - u.T - (cheia ? 1 : 0); l.TrL = Math.Max(l.TrL, l.MaxL); l.TrA = Math.Max(l.TrA, l.MaxA);
        var k = PresentationSource.FromVisual(w).CompositionTarget.TransformToDevice; l.MinL = (int)(w.MinWidth * k.M11); l.MinA = (int)(w.MinHeight * k.M22); Marshal.StructureToPtr(l, lp, false); feito = true; return IntPtr.Zero;
    }
    [DllImport("kernel32.dll")] static extern uint SetThreadExecutionState(uint f);
    [DllImport("dwmapi.dll")] static extern int DwmSetWindowAttribute(IntPtr h, int a, ref int v, int t);
}
