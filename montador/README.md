# Aplicativo Sharp Window

Programa para Windows que monta uma ISO já limpa e configurada a partir da ISO oficial da Microsoft. A pessoa usa a **Limpeza total** ou escolhe **Personalizar** para ligar e desligar grupos e itens.

[← Página inicial](../README.md) · [Baixar](https://github.com/viniciuscorredeira/sharp-window/releases/latest/download/SharpWindow.exe) · [Como usar](../README.md#como-usar)

Funciona com o Windows 11 26H2 e com o Windows 10 22H2.

É um único `SharpWindow.exe`, sem instalação e sem administrador. Usa o .NET Framework 4.8 e o PowerShell que já vêm no Windows. Nada muda no PC em que ele roda: ele só grava a ISO nova e um relatório.

## Como funciona

1. As telas estão em `Janela.xaml` e a lógica em `SharpWindow.cs`.
2. A lista de ajustes vem do `ajustes.json` de cada sistema ([Windows 11](../windows-11/6-montador/ajustes.json) e [Windows 10](../windows-10/6-montador/ajustes.json)): cada item diz o nome, a explicação, a funcionalidade (F-xxx) e o que ele controla no XML.
3. Ao conferir a ISO e ao montar, o programa extrai os scripts para uma pasta temporária e chama o `Motor.ps1`, que roda:
   - [`Aplicar-Ajustes.ps1`](../windows-11/6-montador/Aplicar-Ajustes.ps1): parte do XML da Limpeza total e tira só o que pertence aos itens desligados;
   - [`Montar-ISO.ps1`](../windows-11/6-montador/Montar-ISO.ps1): confere a ISO oficial, grava a nova e compara arquivo por arquivo.

Com tudo ligado, o XML é idêntico, byte a byte, ao `autounattend-montador.xml` do sistema escolhido.

Os scripts são os mesmos para os dois sistemas; só a lista e o XML mudam. Ao trocar de Windows na primeira tela, cada um guarda as escolhas feitas.

## Desenho das telas

- Fundo liso, sem vidro, sombra ou degradê. Cantos de 5 px nos botões e 8 px nas áreas; espaços em múltiplos de 4.
- O azul só entra no que é clicável ou está selecionado. A prévia da área de trabalho é a única parte colorida.
- As cores dos temas escuro e claro ficam em `Escuro` e `Claro`, no `SharpWindow.cs`. Mantenha o contraste mínimo de 4,5 no texto e 3 nos controles.
- A janela vai de 780 x 540 até a tela cheia: a prévia some abaixo de 1080 de largura e cresce nas telas grandes (`Medidas()`).
- Todo controle novo precisa funcionar pelo teclado e ter nome para leitor de tela.

## Compilar e testar

Não precisa instalar nada: o compilador já vem no Windows. Os três testes de lista e de telas aceitam `-Windows 10`. Rode no máximo dois testes de telas ao mesmo tempo: com mais, a acessibilidade do Windows falha.

```powershell
.\Compilar.ps1
```

| Teste | O que confere |
|---|---|
| [`TesteAjustes.ps1`](../windows-11/5-testes/TesteAjustes.ps1) | Cada item e grupo desligado, tudo desligado e combinações sorteadas |
| [`TesteMontador.ps1`](../windows-11/5-testes/TesteMontador.ps1) | O montador, com ISOs de mentira |
| [`TesteApp.ps1`](TesteApp.ps1) | O aplicativo de verdade: usa as telas, muda o tamanho da janela e fotografa. Com `-Iso` e `-Destino`, monta uma ISO real; com `-CancelarEm 93`, cancela perto do fim e procura sobras |
| [`TesteTelas.ps1`](TesteTelas.ps1) | Todas as recusas de ISO, falhas, cancelamento e fim, com um motor falso (`MotorFalso.ps1`), sem ISO de verdade |

Os dois últimos usam o `Robo.ps1`, que mexe nas telas pela acessibilidade do Windows, sem ocupar o mouse.

Esses testes conferem o XML e a ISO. O resultado no Windows instalado só se confirma em máquina virtual: até agora, foram testadas uma ISO do Windows 11 que mantém a Store e o Xbox e uma do Windows 10 que mantém 7 itens. Para conferir outra parecida, use `CriarIsoVerificador.ps1 -Manteve 'Store,Xbox'`.

As fotos do README saem do [`Fotos.ps1`](Fotos.ps1): rode de novo quando uma tela mudar.

## Incluir ou mudar um item

1. Mude o `ajustes.json` (o do Windows 11, o do 10 ou os dois). As regras (`linha`, `linhaExata`, `bloco`, `trecho`, `troca` e `arquivo`) estão explicadas no início do `Aplicar-Ajustes.ps1`.
2. Rode o `TesteAjustes.ps1` (com `-Windows 10` para a lista do 10). Se a base do XML mudar e uma regra não achar exatamente o que espera, o motor para com erro em vez de gerar um XML errado.
3. Compile e rode o `TesteApp.ps1`.
