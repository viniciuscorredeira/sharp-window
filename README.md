<div align="center">

<img src="assets/logo.png" width="168" alt="Logo do Sharp Window: uma janela de vidro com uma faixa limpa">

# Sharp Window

**Instalação limpa e automática do Windows 11 e do Windows 10.**

Um arquivo de resposta (`autounattend.xml`) que instala e configura o **Windows 11 Pro** ou o **Windows 10 Pro 22H2**.<br>
Você escolhe o disco, o nome do PC e a conta. O resto é automático.

[![Versão](https://img.shields.io/github/v/release/viniciuscorredeira/sharp-window?label=vers%C3%A3o&color=0078D4)](https://github.com/viniciuscorredeira/sharp-window/releases/latest)
![Windows 11 Pro](https://img.shields.io/badge/Windows%2011-Pro-0078D4)
![Windows 10 Pro 22H2](https://img.shields.io/badge/Windows%2010-Pro%2022H2-0078D4)
[![Licença MIT](https://img.shields.io/badge/licen%C3%A7a-MIT-2ea44f)](LICENSE)

**[Baixar](#baixar)** · **[Como usar](#como-usar)** · **[Funcionalidades](FUNCIONALIDADES.md)** · **[Avisos](#avisos-importantes)** · **[Novidades](CHANGELOG.md)**

</div>

---

## O que é

Quando o instalador do Windows encontra um arquivo chamado `autounattend.xml` na raiz do pendrive, ele segue as respostas desse arquivo em vez de perguntar tudo. O Sharp Window é um desses arquivos, feito para um PC pessoal de **programação e jogos**.

- **Parte da ISO oficial da Microsoft.** O projeto não distribui o Windows nem altera a imagem dele.
- **É genérico.** Não depende da marca do processador, da placa de vídeo ou da placa-mãe.
- **É testado.** As revisões atuais passaram por instalação completa em máquina virtual, com 88 verificações automáticas.
- **É aberto.** Cada ajuste está [listado](FUNCIONALIDADES.md), e os scripts embutidos no XML estão neste repositório.

## Destaques

| Área | O que você ganha |
|---|---|
| 🧹 **Sistema limpo** | Sem Copilot, Xbox, Teams, OneDrive, widgets, notícias e propaganda |
| 🎮 **Jogos** | Modo de Jogo, agendamento de GPU por hardware, mouse sem aceleração, USB e PCIe sem economia de energia |
| 👨‍💻 **Programação** | Modo de desenvolvedor, caminhos longos, `ssh-agent`, `sudo` (Windows 11) e atalho para instalar WSL + Ubuntu |
| 🔒 **Privacidade** | Telemetria no mínimo, sem ID de anúncio, sem Bing no Iniciar, DNS criptografado (Windows 11) |
| 🌐 **Edge** | Sem IA e sem propaganda, Google como buscador e uBlock Origin Lite instalado |
| 📦 **Pós-instalação** | Visual C++, DirectX e Office básico instalados sozinhos quando a internet é conectada |
| 🛡️ **Segurança** | Windows Update e Defender continuam ligados ([o que é desligado](#avisos-importantes)) |

👉 **[Lista completa, item por item](FUNCIONALIDADES.md)**

## Baixar

| | Windows 11 Pro | Windows 10 Pro 22H2 |
|---|---|---|
| **Pacote para o pendrive** | [⬇️ **Baixar**](https://github.com/viniciuscorredeira/sharp-window/releases/latest/download/Windows-Clean-Windows-11-Pro-pendrive.zip) | [⬇️ **Baixar**](https://github.com/viniciuscorredeira/sharp-window/releases/latest/download/Windows-Clean-Windows-10-Pro-22H2-pendrive.zip) |
| **Guia passo a passo** | [Abrir](windows-11/2-docs/Guia-Formatacao.md) | [Abrir](windows-10/2-docs/Guia-Formatacao.md) |
| **Requisitos** | TPM 2.0 e Secure Boot, os normais do Windows 11 | PC de 64 bits que rode o Windows 10 |
| **Revisão dos ajustes** | 11 | 6 |
| **Atualizações de segurança** | ✅ Sim | ❌ Encerradas pela Microsoft |

**Na dúvida, use o Windows 11.**

> [!TIP]
> **Prefere uma ISO única?** O [montador](windows-11/6-montador/README.md) cria, no seu PC, uma ISO do Windows 11 26H2 já com os ajustes. Ela sai sem o atalho de ativação e sem o papel de parede. Só o montador é publicado, nunca a ISO pronta.

## Como usar

> [!WARNING]
> **A instalação apaga o disco que você escolher.** Faça backup antes e exporte os favoritos do navegador.

1. **Baixe a ISO oficial** em **inglês (Estados Unidos)**, para o [Windows 11](https://www.microsoft.com/software-download/windows11) ou o [Windows 10](https://www.microsoft.com/software-download/windows10), e grave no pendrive com a Media Creation Tool ou o Rufus.
   No Rufus, siga as [configurações com fotos](#configurar-o-rufus): uma opção marcada por engano atrapalha a instalação.
2. **Baixe o pacote** da mesma versão do Windows, na [tabela acima](#baixar), e extraia o `.zip`.
3. **Copie o `autounattend.xml` para a raiz do pendrive**, junto das pastas `boot`, `efi` e `sources`. Não mude o nome do arquivo.
4. **Desconecte o cabo de rede** e não conecte o Wi-Fi até aparecer a área de trabalho.
5. **Dê boot pelo pendrive.** O instalador só para em três momentos: disco, nome do computador e conta. A senha pode ficar em branco.
6. **Na área de trabalho, conecte a internet.** O painel **"Configurando seu PC"** instala o Visual C++, o DirectX e o Office. No fim, aperte **R** para reiniciar.
7. **Instale os drivers** de vídeo e de chipset pelos sites dos fabricantes.

O Windows fica em inglês, com formato, teclado e horário do Brasil. O português é um [atalho opcional](#atalhos).

<details>
<summary><b>Ver as etapas em um diagrama</b></summary>

```mermaid
flowchart LR
    A[Boot pelo pendrive] --> B[Você escolhe o disco]
    B --> C[O Windows copia<br/>os arquivos e reinicia]
    C --> D[Você digita<br/>o nome do PC]
    D --> E[Remove os apps<br/>e aplica os ajustes]
    E --> F[Você cria a conta]
    F --> G[Área de trabalho]
    G --> H[Você conecta a internet]
    H --> I[Visual C++, DirectX<br/>e Office]
    I --> J[Reinicia: pronto]
```

</details>

### Configurar o Rufus

Escolha a ISO em **SELECIONAR** e deixe a tela assim:

| Configuração | Windows 11 | Windows 10 |
|---|---|---|
| **Opções da Imagem** | Instalação padrão do Windows | Instalação padrão do Windows |
| **Esquema de partição** | GPT | GPT |
| **Sistema de destino** | UEFI (não CSM) | UEFI (não CSM) |
| **Sistema de arquivos** | NTFS | FAT32 |
| **Tamanho do cluster** | O padrão | O padrão |

Depois de clicar em **INICIAR**, o Rufus abre a janela de personalização com opções já marcadas. **Desmarque todas** antes do **OK**, porque elas criam outro arquivo de resposta, que conflita com este:

<img src="assets/rufus/2-personalizacao-windows-11.png" width="640" alt="Janela de personalização do Rufus: errado com opções marcadas, certo com tudo desmarcado">

👉 **[Guia completo do Rufus, com foto de cada tela](GUIA-RUFUS.md)**

### Conferir o download e a instalação

**Antes de instalar:** compare o código abaixo com o SHA-256 publicado na [página da versão](https://github.com/viniciuscorredeira/sharp-window/releases/latest). Troque `E:` pela letra do pendrive.

```powershell
Get-FileHash E:\autounattend.xml
```

**Depois de instalar:** baixe o verificador do [Windows 11](windows-11/5-testes/Verificar.ps1) ou do [Windows 10](windows-10/5-testes/Verificar.ps1) e rode como administrador. Ele só lê as configurações e mostra OK ou FALHOU em cada item.

```powershell
powershell -ExecutionPolicy Bypass -File .\Verificar.ps1
```

É normal **"Tarefa PosFormatacao registrada"** aparecer como FALHOU no fim: a tarefa se apaga quando termina.

<a id="atalhos"></a>
## Atalhos na área de trabalho

Todos são opcionais. Se não quiser usar algum, é só apagar.

| Atalho | O que faz | Some sozinho? |
|---|---|---|
| **Progresso da instalação** | Reabre o painel "Configurando seu PC" | Sim, quando tudo é instalado |
| **Instalar Português (Brasil)** | Instala o idioma; depois você decide se troca | Sim, depois de instalar |
| **Instalar WSL + Ubuntu** | O 1º clique liga os recursos e reinicia; o 2º instala o Linux | Sim, depois de instalar |
| **Instalar Fluent New Tab** | Abre a extensão de nova guia na loja do Edge ([como ligar](windows-11/2-docs/Guia-Formatacao.md#microsoft-edge)) | Não |
| **Ativar o Windows + Office** | Roda um script de terceiros, só se você confirmar. Leia os [avisos](#avisos-importantes) | Não |

## Avisos importantes

Leia antes de instalar. São escolhas do projeto que mudam o que o PC faz.

- **A Microsoft Store e o Xbox são removidos.** Jogos que exigem conta Xbox não entram, nem pela Steam. Dá para reinstalar os dois depois.
- **A Integridade da Memória (VBS/HVCI) fica desligada**, para ganhar desempenho em jogos. É uma camada a menos de proteção contra ataques ao kernel. Dá para religar em Segurança do Windows → Segurança do dispositivo → Isolamento de núcleo.
- **O Edge não aceita login com conta Microsoft.** Os favoritos vão por exportar e importar.
- **Notificações, Restauração do Sistema e hibernação ficam desligadas.**
- **O DNS é o do Google.** No Windows 11 ele é sempre criptografado, e redes que bloqueiam isso (empresas, hotéis) ficam sem internet até você voltar o DNS para automático.
- **O atalho "Ativar o Windows + Office" não é da Microsoft.** Ele baixa e executa o projeto de terceiros [Microsoft Activation Scripts](https://github.com/massgravel/Microsoft-Activation-Scripts) (`get.activated.win`). Ativar sem licença válida pode violar os termos de uso, e a responsabilidade é de quem usa. Nada roda sem você clicar e confirmar com **S**. Se você tem licença, apague o atalho.
- **O papel de parede é de terceiros.** A imagem padrão (Kame House, de Dragon Ball) pertence aos seus autores e não está coberta pela licença MIT deste projeto.
- **O Windows 10 não recebe mais correções de segurança.** Use o 11 sempre que o PC permitir.

## Perguntas frequentes

<details>
<summary><b>Por que ficar sem internet durante a instalação?</b></summary>

O projeto foi montado e testado assim. Sem rede, o Windows não pede conta online nem baixa nada no meio da instalação. Conecte quando a área de trabalho aparecer.
</details>

<details>
<summary><b>Por que a ISO precisa ser em inglês?</b></summary>

O XML foi montado e testado para a ISO em inglês (Estados Unidos). Com outro idioma, partes da instalação podem falhar. Data, moeda, teclado e fuso já ficam brasileiros.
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

Para as duas versões: [guia do Rufus](GUIA-RUFUS.md) · [funcionalidades](FUNCIONALIDADES.md) · [histórico de mudanças](CHANGELOG.md) · [como contribuir](CONTRIBUTING.md) · [segurança](SECURITY.md)

<details>
<summary><b>Estrutura do repositório</b></summary>

```text
sharp-window/
├── README.md              você está aqui
├── FUNCIONALIDADES.md     tudo o que o XML faz, item por item
├── GUIA-RUFUS.md          como gravar o pendrive, com fotos
├── CHANGELOG.md           o que mudou em cada versão
├── CONTRIBUTING.md        como relatar problemas e propor mudanças
├── SECURITY.md            como relatar uma falha de segurança
├── assets/                logo, capa e fotos dos guias
├── windows-11/
│   ├── 1-pendrive/        o XML pronto para usar
│   ├── 2-docs/            guia, especificação e roteiro de teste
│   ├── 3-fontes/          scripts que vão dentro do XML
│   ├── 4-gerador/         build.ps1, que monta o XML
│   ├── 5-testes/          verificadores e criação de VM
│   └── 6-montador/        gera a ISO do Windows 11 26H2
└── windows-10/            mesma organização, sem o montador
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
