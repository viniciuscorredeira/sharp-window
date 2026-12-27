# Como gravar o pendrive com o Rufus

Todas as configurações, tela por tela, para o Windows 11 e o Windows 10. Vale para qualquer PC com UEFI, que é o caso de quase todos os fabricados desde 2012.

[← Página inicial](README.md) · [Guia do Windows 11](windows-11/2-docs/Guia-Formatacao.md) · [Guia do Windows 10](windows-10/2-docs/Guia-Formatacao.md)

> [!IMPORTANT]
> **O ponto que mais dá erro:** na janela "Experiência do Usuário do Windows", **desmarque tudo**. O Rufus já abre com opções marcadas, e elas criam outro arquivo de resposta, que conflita com o `autounattend.xml`. [Veja a foto](#passo-3-desmarque-as-personalizações).

## Resumo

| Configuração | Windows 11 | Windows 10 |
|---|---|---|
| **Opções da Imagem** | Instalação padrão do Windows | Instalação padrão do Windows |
| **Esquema de partição** | GPT | GPT |
| **Sistema de destino** | UEFI (não CSM) | UEFI (não CSM) |
| **Sistema de arquivos** | NTFS | FAT32 |
| **Tamanho do cluster** | O padrão | O padrão |
| **Personalizações do Windows** | **Todas desmarcadas** | **Todas desmarcadas** |

## Antes de abrir o Rufus

- **Pendrive de 16 GB ou mais.** Tudo o que estiver nele será apagado.
- **A ISO que o [aplicativo Sharp Window](README.md#como-usar) montou.** Vai usar [só o XML](README.md#baixar)? Então é a ISO oficial em English (United States), 64 bits: [Windows 11](https://www.microsoft.com/software-download/windows11) ou [Windows 10](https://www.microsoft.com/software-download/windows10).
- **Rufus:** baixe só do [site oficial](https://rufus.ie/pt_BR/) ou do [GitHub do autor](https://github.com/pbatard/rufus/releases/latest). A versão portátil não precisa instalar.
- **Desconecte outros pendrives e HDs externos**, para não escolher o errado.

Na primeira vez, o Rufus pergunta se pode procurar atualizações. Tanto faz a resposta.

## Passo 1: preencha a tela principal

Clique em **SELECIONAR** e escolha a ISO **primeiro**: o Rufus ajusta quase todo o resto sozinho. Depois confira.

| Windows 11 | Windows 10 |
|---|---|
| ![Tela principal do Rufus com a ISO do Windows 11](assets/rufus/1-windows-11.png) | ![Tela principal do Rufus com a ISO do Windows 10](assets/rufus/1-windows-10.png) |

| Nº | Campo | Como deixar |
|---|---|---|
| 1 | **Dispositivo** | O seu pendrive. **Confira o nome e o tamanho:** ele será apagado |
| 2 | **Seleção de Boot** | A ISO que você escolheu em **SELECIONAR** |
| 3 | **Opções da Imagem** | **Instalação padrão do Windows** |
| 4 | **Esquema de partição** | **GPT** |
| 5 | **Sistema de destino** | **UEFI (não CSM)**. Muda sozinho com o esquema de partição |
| 6 | **Nome do volume** | Qualquer um. É só o nome que aparece no Explorador de Arquivos |
| 7 | **Sistema de arquivos** | O que o Rufus sugerir: **NTFS** no Windows 11, **FAT32** no Windows 10 |
| 8 | **Tamanho do cluster** | O que estiver marcado como **Padrão** |
| 9 | **INICIAR** | Clique só depois de conferir tudo |

As duas listas recolhidas, **propriedades avançadas do drive** e **opções avançadas de formatação**, ficam como vieram. Não precisa abrir.

<details>
<summary><b>O que há nas opções avançadas</b></summary>

| Opção | O que faz | Como deixar |
|---|---|---|
| Listar Discos Rígidos USB | Mostra também HDs externos na lista | **Desmarcada**, para não apagar um HD por engano |
| Opções de compatibilidade para BIOSs antigos | Ajuda PCs muito antigos a reconhecer o pendrive | Desmarcada |
| Habilitar validação de mídia UEFI | Confere os arquivos do pendrive a cada boot | Desmarcada |
| Formatação rápida | Formata em segundos | **Marcada** |
| Criar arquivos de nome estendido e ícone | Põe nome e ícone no pendrive | Tanto faz |
| Procurar blocos defeituosos | Testa o pendrive inteiro, o que demora bastante | Desmarcada, a não ser que você desconfie do pendrive |

</details>

<details>
<summary><b>Meu PC é antigo e só tem BIOS (sem UEFI)</b></summary>

Vale só para o Windows 10, porque o Windows 11 exige UEFI. Troque o **esquema de partição** para **MBR** e confira se o **sistema de destino** mudou para **BIOS (ou UEFI-CSM)**.

Para saber qual é o seu caso, abra **Informações do Sistema** no Windows e veja **Modo da BIOS**: "UEFI" ou "Herdado". O Sharp Window ainda não foi testado em PC só com BIOS.

</details>

## Passo 2: aviso de Secure Boot (Windows 10)

Com a ISO do Windows 10, o Rufus pode mostrar este aviso logo depois do **INICIAR**:

![Aviso do Rufus sobre carregador de inicialização UEFI revogado](assets/rufus/3-aviso-secure-boot.png)

A ISO traz um arquivo de inicialização antigo, que PCs atualizados podem recusar. Se a ISO veio **do site da Microsoft** ou foi montada pelo Sharp Window a partir dela, clique em **OK** e continue. Se ela veio de outro lugar, cancele e baixe a oficial.

Se o PC mostrar **"Security Violation"** ao dar boot, desligue o **Secure Boot** na BIOS, instale o Windows e ligue de novo.

## Passo 3: desmarque as personalizações

Esta janela aparece depois do **INICIAR**. No Windows 11, duas opções já vêm marcadas. **Desmarque todas** e clique em **OK**:

![Janela de personalização do Rufus com a ISO do Windows 11: errado com opções marcadas, certo com tudo desmarcado](assets/rufus/2-personalizacao-windows-11.png)

No Windows 10 a lista é menor. O certo é igual, tudo desmarcado:

![Janela de personalização do Rufus com a ISO do Windows 10, com tudo desmarcado](assets/rufus/2-personalizacao-windows-10.png)

> [!NOTE]
> **O Rufus lembra das últimas escolhas**, então no seu PC podem aparecer outras opções marcadas. O nome no campo da conta é o do seu usuário do Windows e não é usado com a opção desmarcada.

| Opção | Por que desmarcar |
|---|---|
| Remover a exigência de 4GB+ RAM, Secure Boot e TPM 2.0 | O Sharp Window para Windows 11 é feito para PCs que atendem aos requisitos |
| Remover a exigência de uma conta online da Microsoft | O XML já deixa criar uma conta local |
| Criar uma conta local com nome de usuário | Você cria a conta durante a instalação |
| Definir as opções regionais com os mesmos valores deste usuário | O XML já traz formato, teclado e horário do Brasil |
| Desativar a coleta de dados | O XML já reduz a telemetria e pula as perguntas |
| Desativar a encriptação automática BitLocker | O XML já impede que o disco seja criptografado sozinho |
| Melhorias QoL | O XML já remove o Copilot, o OneDrive e os outros aplicativos |
| Usar carregadores de inicialização assinados com "Windows CA 2023" | Só funciona em PCs que já receberam o certificado novo |
| Aplicar SkuSiPolicy.p7b na instalação | É uma trava avançada de segurança, que pode impedir o boot de mídias antigas |

> [!CAUTION]
> **Nunca marque uma opção "Silent" ou de instalação silenciosa.** Ela instala o Windows no primeiro disco que encontrar, **sem perguntar**, e pode apagar o disco errado.

## Passo 4: confirme e espere

O último aviso lembra que o pendrive será apagado. Confira o nome mais uma vez e clique em **OK**:

![Aviso do Rufus de que todos os dados do pendrive serão eliminados](assets/rufus/4-aviso-apagar.png)

A gravação leva alguns minutos, conforme a velocidade do pendrive. Quando a barra ficar **verde** com **PRONTO**, clique em **FECHAR**:

![Barra verde do Rufus com a palavra PRONTO](assets/rufus/5-pronto.png)

## Passo 5: copie o `autounattend.xml` (só para quem usa o pacote XML)

**Montou a ISO com o aplicativo? Pule este passo:** o arquivo já está dentro dela.

Abra o pendrive no Explorador de Arquivos e copie o `autounattend.xml` do [pacote](README.md#baixar) para a **raiz**, fora de qualquer pasta. Deve ficar assim, talvez com alguns arquivos a mais:

```text
Pendrive
├── boot
├── efi
├── sources
├── support
├── autorun.inf
├── autounattend.xml     ← o arquivo do Sharp Window
├── bootmgr
├── bootmgr.efi
└── setup.exe
```

**Pronto.** Desconecte o cabo de rede e siga o guia do [Windows 11](windows-11/2-docs/Guia-Formatacao.md#2-durante-a-instalação) ou do [Windows 10](windows-10/2-docs/Guia-Formatacao.md#2-durante-a-instalação).

## Se algo não aparecer igual

| Situação | O que fazer |
|---|---|
| O pendrive não aparece em **Dispositivo** | Troque de porta USB e abra o Rufus de novo |
| O Rufus está em outro idioma | Clique no **globo**, no canto de baixo, e escolha **Português do Brasil** |
| A janela de personalização não apareceu | Confira se a ISO é a oficial e se **Opções da Imagem** está em **Instalação padrão do Windows** |
| Marquei alguma opção sem querer | Grave de novo com tudo desmarcado. Apagar um arquivo do pendrive pode não bastar |
| O Windows perguntou coisas que não deveria | Veja se o `autounattend.xml` está na raiz e com esse nome exato |

---

Telas do Rufus 4.16, em português. O passo a passo foi conferido em 27/12/2026, com a gravação completa da ISO do Windows 11; no Windows 10, até a janela de personalização. Outras versões podem ter opções a mais: a regra continua a mesma, **tudo desmarcado**.
