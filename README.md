<div align="center">

<img src="assets/logo.png" width="132" alt="Logo do Sharp Window: uma janela de vidro com uma faixa limpa">

# Sharp Window

**O Windows do seu jeito, limpo desde a instalação.**

Um aplicativo que pega a ISO oficial da Microsoft e monta outra, já limpa e configurada.<br>
Você escolhe o que sai e o que fica. Para **Windows 11 Pro** e **Windows 10 Pro**.

<a href="https://github.com/viniciuscorredeira/sharp-window/releases/latest/download/SharpWindow.exe"><img src="assets/baixar.svg" height="56" alt="Baixar o Sharp Window"></a>

Grátis e de código aberto · menos de 1 MB · não precisa instalar · não pede administrador

[![Versão](https://img.shields.io/github/v/release/viniciuscorredeira/sharp-window?label=vers%C3%A3o&color=1F5FD6)](https://github.com/viniciuscorredeira/sharp-window/releases/latest)
[![Licença MIT](https://img.shields.io/badge/licen%C3%A7a-MIT-2ea44f)](LICENSE)

**[Como usar](#como-usar)** · **[O que muda](#o-que-muda)** · **[Avisos](#avisos-importantes)** · **[Dúvidas](#perguntas-frequentes)** · **[Novidades](CHANGELOG.md)**

</div>

<picture><source media="(prefers-color-scheme: dark)" srcset="assets/app/2-personalizar-escuro.png"><img src="assets/app/2-personalizar-claro.png" alt="Tela Personalizar: lista de itens com chaves para ligar e desligar e, ao lado, a prévia da área de trabalho"></picture>

## O que é

O Windows vem com dezenas de aplicativos, propagandas e recursos que muita gente nunca usa. O Sharp Window tira isso **antes de instalar**: em vez de limpar o PC depois, você já instala um Windows limpo.

- **Limpeza total:** tudo pronto, do jeito que testamos, para um PC de **programação e jogos**.
- **Personalizar:** ligue ou desligue grupos inteiros ou item por item. Quer manter a Microsoft Store e o Xbox? É só desligar a remoção.
- **Nada muda no PC em que ele roda.** O aplicativo só cria um arquivo ISO novo.
- **Confere tudo.** Só aceita a ISO oficial, com assinatura da Microsoft, e no fim compara a ISO nova com ela, arquivo por arquivo. A única diferença é o arquivo com os seus ajustes.
- **É aberto.** Cada ajuste está [documentado](FUNCIONALIDADES.md), e o código está neste repositório.

## Como usar

> [!WARNING]
> **Instalar o Windows apaga o disco que você escolher.** Faça backup antes e exporte os favoritos do navegador.

**Você vai precisar de:** um PC com Windows 10 ou 11, um pendrive de 16 GB ou mais e uns 9 GB livres no disco.

### 1. Baixe a ISO oficial

No site da Microsoft, em **English (United States)**, 64 bits: [Windows 11](https://www.microsoft.com/software-download/windows11) (versão 26H2) ou [Windows 10](https://www.microsoft.com/software-download/windows10) (versão 22H2). **Na dúvida, use o Windows 11:** o 10 não recebe mais correções de segurança gratuitas.

### 2. Monte a sua ISO

[Baixe o Sharp Window](https://github.com/viniciuscorredeira/sharp-window/releases/latest/download/SharpWindow.exe), abra e siga as telas. Leva alguns minutos.

| | |
|---|---|
| **Escolha o Windows**<br><picture><source media="(prefers-color-scheme: dark)" srcset="assets/app/1-windows-escuro.png"><img src="assets/app/1-windows-claro.png" width="400" alt="Primeira tela: escolha entre Windows 11 Pro e Windows 10 Pro"></picture> | **Decida o que muda**<br><picture><source media="(prefers-color-scheme: dark)" srcset="assets/app/2-limpeza-total-escuro.png"><img src="assets/app/2-limpeza-total-claro.png" width="400" alt="Segunda tela: tudo o que a Limpeza total inclui"></picture> |
| **Aponte a ISO oficial**<br><picture><source media="(prefers-color-scheme: dark)" srcset="assets/app/3-iso-escuro.png"><img src="assets/app/3-iso-claro.png" width="400" alt="Terceira tela: a ISO passou em todas as conferências"></picture> | **Pronto, é só gravar**<br><picture><source media="(prefers-color-scheme: dark)" srcset="assets/app/5-pronto-escuro.png"><img src="assets/app/5-pronto-claro.png" width="400" alt="Última tela: a ISO nova está pronta, com os passos para instalar"></picture> |

> [!NOTE]
> **Apareceu "O Windows protegeu o computador"?** O aplicativo ainda não tem assinatura digital, que é paga, e o Windows avisa sobre programas novos assim. Baixe só daqui, [confira o código](#conferir-o-download-e-a-instalação) se quiser, e clique em **Mais informações** → **Executar assim mesmo**.

### 3. Grave o pendrive e instale

1. Grave a ISO nova com o **Rufus** e **desmarque todas as opções** que ele oferecer: [guia com foto de cada tela](GUIA-RUFUS.md).
2. **Desconecte a internet** e ligue o PC pelo pendrive.
3. Escolha o disco, o nome do PC e a sua conta. O resto é automático.
4. Na área de trabalho, **conecte a internet**. O painel "Configurando seu PC" instala os últimos programas; no fim, aperte **R** para reiniciar.
5. Instale os drivers de vídeo e de chipset pelos sites dos fabricantes.

O Windows fica em inglês, com formato, teclado e horário do Brasil. O português é um [atalho opcional](#atalhos). Passo a passo completo: [Windows 11](windows-11/2-docs/Guia-Formatacao.md) · [Windows 10](windows-10/2-docs/Guia-Formatacao.md).

## O que muda

Esta é a Limpeza total. No modo Personalizar, você desliga o que não quiser.

| Área | O que você ganha |
|---|---|
| 🧹 **Sistema limpo** | Sem Copilot, Xbox, Teams, OneDrive, widgets, notícias e propaganda |
| 🎮 **Jogos** | Modo de Jogo, agendamento de GPU por hardware, mouse sem aceleração, USB e PCIe sem economia de energia |
| 👨‍💻 **Programação** | Modo de desenvolvedor, caminhos longos, `ssh-agent`, `sudo` (Windows 11) e atalho para instalar WSL + Ubuntu |
| 🔒 **Privacidade** | Telemetria no mínimo, sem ID de anúncio, sem Bing no Iniciar, DNS criptografado (Windows 11) |
| 🌐 **Edge** | Sem IA e sem propaganda, Google como buscador e uBlock Origin Lite instalado |
| 📦 **Pós-instalação** | Visual C++, DirectX e Office básico instalados sozinhos quando a internet é conectada |
| 🛡️ **Continua igual** | Windows Update, Defender, Fotos, Paint, Calculadora e Bloco de Notas |

👉 **[Lista completa, item por item](FUNCIONALIDADES.md)**

## Avisos importantes

Leia antes de instalar. São escolhas da Limpeza total que mudam o que o PC faz. No aplicativo, quase todas podem ser desligadas em **Personalizar**.

- **A Microsoft Store e o Xbox são removidos.** Jogos que exigem conta Xbox não entram, nem pela Steam. Dá para reinstalar os dois depois.
- **A Integridade da Memória (VBS/HVCI) fica desligada**, para ganhar desempenho em jogos. É uma camada a menos de proteção contra ataques ao kernel. Dá para religar em Segurança do Windows → Segurança do dispositivo → Isolamento de núcleo.
- **O Edge não aceita login com conta Microsoft.** Os favoritos vão por exportar e importar.
- **Notificações, Restauração do Sistema e hibernação ficam desligadas.**
- **O DNS é o do Google.** No Windows 11 ele é sempre criptografado, e redes que bloqueiam isso (empresas, hotéis) ficam sem internet até você voltar o DNS para automático.
- **O Windows não vem ativado.** Use a sua licença do Windows Pro.
- **A ISO montada é para uso próprio.** Os termos da Microsoft não permitem publicar cópias do Windows. Compartilhe o aplicativo, não a ISO.
- **O atalho "Ativar o Windows + Office" não é da Microsoft** e só existe no [pacote XML](#baixar). Ele baixa e executa o projeto de terceiros [Microsoft Activation Scripts](https://github.com/massgravel/Microsoft-Activation-Scripts) (`get.activated.win`). Ativar sem licença válida pode violar os termos de uso, e a responsabilidade é de quem usa. Nada roda sem você clicar e confirmar com **S**. Se você tem licença, apague o atalho.
- **O papel de parede do pacote XML é de terceiros.** A imagem (Kame House, de Dragon Ball) pertence aos seus autores e não está coberta pela licença MIT deste projeto.
- **O Windows 10 não recebe mais correções de segurança.** Use o 11 sempre que o PC permitir.

<a id="atalhos"></a>
## Atalhos na área de trabalho

Todos são opcionais. Se não quiser usar algum, é só apagar.

| Atalho | O que faz | Some sozinho? |
|---|---|---|
| **Progresso da instalação** | Reabre o painel "Configurando seu PC" | Sim, quando tudo é instalado |
| **Instalar Português (Brasil)** | Instala o idioma; depois você decide se troca | Sim, depois de instalar |
| **Instalar WSL + Ubuntu** | O 1º clique liga os recursos e reinicia; o 2º instala o Linux | Sim, depois de instalar |
| **Instalar Fluent New Tab** | Abre a extensão de nova guia na loja do Edge ([como ligar](windows-11/2-docs/Guia-Formatacao.md#microsoft-edge)) | Não |
| **Ativar o Windows + Office** | Só no [pacote XML](#baixar). Roda um script de terceiros, se você confirmar. Leia os [avisos](#avisos-importantes) | Não |

<a id="baixar"></a>
<a id="só-o-xml"></a>
## Opção avançada: só o XML

Para quem já usa `autounattend.xml` e prefere não montar uma ISO. Grave a ISO oficial no pendrive, copie o arquivo para a **raiz**, sem mudar o nome, e instale.

| | Windows 11 Pro | Windows 10 Pro 22H2 |
|---|---|---|
| **Pacote para o pendrive** | [Baixar](https://github.com/viniciuscorredeira/sharp-window/releases/latest/download/Windows-Clean-Windows-11-Pro-pendrive.zip) | [Baixar](https://github.com/viniciuscorredeira/sharp-window/releases/latest/download/Windows-Clean-Windows-10-Pro-22H2-pendrive.zip) |
| **Passo a passo** | [Guia](windows-11/2-docs/Guia-Formatacao.md) | [Guia](windows-10/2-docs/Guia-Formatacao.md) |
| **Revisão dos ajustes** | 11 | 6 |

Ele traz a Limpeza total e mais duas coisas que a ISO do aplicativo **não** tem: o atalho "Ativar o Windows + Office" e o papel de parede do projeto. Não dá para escolher itens.

## Conferir o download e a instalação

**O download:** compare com o SHA-256 publicado na [página da versão](https://github.com/viniciuscorredeira/sharp-window/releases/latest).

```powershell
Get-FileHash .\SharpWindow.exe
```

**A ISO montada:** o aplicativo já confere e grava um relatório ao lado dela.

**O Windows instalado:** baixe o verificador do [Windows 11](windows-11/5-testes/Verificar.ps1) ou do [Windows 10](windows-10/5-testes/Verificar.ps1) e rode como administrador. Ele só lê as configurações e mostra OK ou FALHOU em cada item. Com a ISO do aplicativo, use assim:

```powershell
powershell -ExecutionPolicy Bypass -File .\Verificar.ps1 -Montador
```

É normal **"Tarefa PosFormatacao registrada"** aparecer como FALHOU no fim: a tarefa se apaga quando termina. O que você manteve no modo Personalizar também aparece como FALHOU.

### O que já foi testado

| | Windows 11 | Windows 10 |
|---|---|---|
| **Limpeza total em máquina virtual** | ✅ | ✅ pelo pacote com os mesmos ajustes |
| **ISO personalizada em máquina virtual** | ✅ mantendo Store e Xbox | ✅ mantendo 7 itens, entre eles Store e Xbox |
| **PC de verdade, pelo pendrive** | Ainda não | Ainda não |

São mais de 100 itens por Windows, então nem toda combinação foi instalada. Todos os itens foram conferidos no arquivo gerado, um por um. Achou algo errado? [Conte para nós](https://github.com/viniciuscorredeira/sharp-window/issues/new/choose).

## Perguntas frequentes

<details>
<summary><b>O aplicativo muda alguma coisa no meu PC?</b></summary>

Não. Ele lê a ISO oficial, grava uma ISO nova e um relatório, e apaga os arquivos temporários ao fechar. Os ajustes só acontecem no PC em que você instalar o Windows.
</details>

<details>
<summary><b>Por que vocês não publicam a ISO pronta?</b></summary>

Porque os termos da Microsoft não permitem distribuir cópias do Windows. E montando no seu PC você sabe exatamente de onde ela veio.
</details>

<details>
<summary><b>Por que ficar sem internet durante a instalação?</b></summary>

O projeto foi montado e testado assim. Sem rede, o Windows não pede conta online nem baixa nada no meio da instalação. Conecte quando a área de trabalho aparecer.
</details>

<details>
<summary><b>Por que a ISO precisa ser em inglês?</b></summary>

O Sharp Window foi montado e testado para a ISO em inglês (Estados Unidos). Com outro idioma, partes da instalação podem falhar. Data, moeda, teclado e fuso já ficam brasileiros.
</details>

<details>
<summary><b>O Windows Update continua funcionando?</b></summary>

Sim. No Windows 11, o projeto não bloqueia atualizações nem prende o sistema a uma versão. No Windows 10, ele só impede a troca automática para o Windows 11.
</details>

<details>
<summary><b>Funciona em notebook?</b></summary>

Funciona, mas os ajustes são para desktop: o plano de energia máximo e o "nunca suspender" gastam mais bateria. Ajuste a energia depois.
</details>

<details>
<summary><b>Serve para atualizar um Windows já instalado?</b></summary>

Não. É para instalação limpa, dando boot pelo pendrive.
</details>

<details>
<summary><b>Por que o Edge diz "gerenciado pela sua organização"?</b></summary>

É como o Edge avisa que existem políticas configuradas, no caso as deste projeto. Ninguém controla o seu navegador. A lista completa aparece em `edge://policy`.
</details>

<details>
<summary><b>O uBlock Origin Lite não apareceu no Windows 10. E agora?</b></summary>

A ISO do Windows 10 traz um Edge de 2021, que se atualiza sozinho quando a internet é conectada. Espere alguns minutos, feche **todas** as janelas do Edge e abra de novo. Se não resolver, abra `edge://settings/help` e clique em **Reiniciar** no fim da atualização.
</details>

<details>
<summary><b>Posso usar em um PC de empresa?</b></summary>

Não é o objetivo. O projeto é para PC pessoal, com conta local e sem domínio.
</details>

<details>
<summary><b>A instalação travou. Como volto para a instalação normal?</b></summary>

Aperte **Shift+F10**, renomeie o arquivo no pendrive (por exemplo, `ren D:\autounattend.xml desligado.xml`) e reinicie. Depois, se puder, [relate o problema](https://github.com/viniciuscorredeira/sharp-window/issues/new/choose).
</details>

## Documentação

| Documento | Windows 11 | Windows 10 |
|---|---|---|
| Visão geral da versão | [Abrir](windows-11/README.md) | [Abrir](windows-10/README.md) |
| Guia de formatação | [Abrir](windows-11/2-docs/Guia-Formatacao.md) | [Abrir](windows-10/2-docs/Guia-Formatacao.md) |
| Especificação técnica e testes | [Abrir](windows-11/2-docs/Especificacao-Funcional.md) | [Abrir](windows-10/2-docs/Especificacao-Funcional.md) |
| Roteiro de teste em VM | [Abrir](windows-11/2-docs/Roteiro-Teste-Final.md) | [Abrir](windows-10/2-docs/Roteiro-Teste-Final.md) |

Para todos: [guia do Rufus](GUIA-RUFUS.md) · [funcionalidades](FUNCIONALIDADES.md) · [como o aplicativo funciona](montador/README.md) · [histórico de mudanças](CHANGELOG.md) · [como contribuir](CONTRIBUTING.md) · [segurança](SECURITY.md)

<details>
<summary><b>Estrutura do repositório</b></summary>

```text
sharp-window/
├── README.md              você está aqui
├── FUNCIONALIDADES.md     tudo o que muda, item por item
├── GUIA-RUFUS.md          como gravar o pendrive, com fotos
├── CHANGELOG.md           o que mudou em cada versão
├── CONTRIBUTING.md        como relatar problemas e propor mudanças
├── SECURITY.md            como relatar uma falha de segurança
├── assets/                logo, capa e fotos
├── montador/              o aplicativo
├── windows-11/
│   ├── 1-pendrive/        o XML pronto para usar
│   ├── 2-docs/            guia, especificação e roteiro de teste
│   ├── 3-fontes/          scripts que vão dentro do XML
│   ├── 4-gerador/         build.ps1, que monta o XML
│   ├── 5-testes/          verificadores e criação de VM
│   └── 6-montador/        scripts que montam a ISO e lista de itens
└── windows-10/            mesma organização
```

</details>

## Contribuir

Encontrou um problema ou tem uma ideia? [Abra uma issue](https://github.com/viniciuscorredeira/sharp-window/issues/new/choose). Para mudar o código, leia o [guia de contribuição](CONTRIBUTING.md): o XML é gerado por script e não deve ser editado à mão.

## Créditos e licença

- Base do XML: [Unattend Generator](https://schneegans.de/windows/unattend-generator/), de Christoph Schneegans.
- Extensões do Edge: [uBlock Origin Lite](https://github.com/uBlockOrigin/uBOL-home) e [Fluent New Tab](https://microsoftedge.microsoft.com/addons/detail/fluent-new-tab/hcohjkajcimobdddlnfnfhdfnbapondc), dos seus respectivos autores.
- Código e documentação deste repositório: [licença MIT](LICENSE).

O projeto se chamava **Windows Clean** até a versão 1.3.0. Os pacotes já publicados mantêm o nome antigo no arquivo.

Projeto independente, sem vínculo com a Microsoft. Windows, Office, Edge e Xbox são marcas da Microsoft.
