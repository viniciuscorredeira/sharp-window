# Guia de formatação: Windows 10 Pro 22H2

Do pendrive ao PC pronto para uso, com a ISO montada pelo Sharp Window ou com o `autounattend.xml` avulso. Vale para a revisão 6 dos ajustes.

[← Página do Windows 10](../README.md) · [Funcionalidades](../../FUNCIONALIDADES.md) · [Avisos importantes](../../README.md#avisos-importantes)

> [!WARNING]
> **O Windows 10 não recebe mais correções de segurança.** O suporte normal acabou em 14/10/2025, e a extensão para uso doméstico (ESU), em 13/10/2026. O antivírus ainda recebe definições, mas falhas do sistema não são mais corrigidas. Prefira o [Windows 11](../../windows-11/README.md) sempre que o PC permitir.

## Sumário

1. [Antes de começar](#1-antes-de-começar)
2. [Durante a instalação](#2-durante-a-instalação)
3. [Depois da instalação](#3-depois-da-instalação)
4. [Ajustes manuais de latência](#4-ajustes-manuais-de-latência)
5. [Se algo der errado](#5-se-algo-der-errado)
6. [O que muda em relação ao Windows 11](#6-o-que-muda-em-relação-ao-windows-11)
7. [Microsoft Edge](#7-microsoft-edge)
8. [O que esperar no dia a dia](#8-o-que-esperar-no-dia-a-dia)
9. [Testar antes em máquina virtual](#9-testar-antes-em-máquina-virtual)

---

## 1. Antes de começar

> [!TIP]
> **Montou a ISO com o [aplicativo Sharp Window](../../README.md#como-usar)?** No item 2, grave a `Sharp-Window-W10-22H2.iso` com o Rufus, e pule o item 3: o XML já está dentro dela. O resto do guia é igual. A ISO vem sem o atalho de ativação e sem o papel de parede e, se você desligou itens em Personalizar, eles ficam como vêm de fábrica.

1. **Faça backup** de tudo o que importa no disco do Windows. Exporte os favoritos do navegador: no Edge, **Ctrl+Shift+O** → **...** → **Exportar favoritos**.
2. **Crie o pendrive** com a [Media Creation Tool do Windows 10](https://www.microsoft.com/software-download/windows10) ou com o Rufus.
   - Escolha **English (United States)**, Windows 10, 64 bits.
   - No Rufus, siga o [guia com fotos](../../GUIA-RUFUS.md) e **desmarque todas as personalizações do Windows**. Elas criam outro arquivo de resposta, que conflita com este.
3. **Copie o `autounattend.xml` para a raiz do pendrive**, junto das pastas `boot`, `efi` e `sources`.
   - No [pacote da versão](https://github.com/viniciuscorredeira/sharp-window/releases/latest), o arquivo já vem com o nome certo.
   - Se pegar o `autounattend-oficial.xml` direto do repositório, renomeie para `autounattend.xml`.
   - Deixe **só um** XML na raiz.
4. **Na BIOS, ligue a virtualização da CPU** (SVM na AMD, VT-x na Intel). TPM e Secure Boot não são exigidos, mas deixe ligados se existirem, porque alguns anti-cheats pedem.
5. **Desconecte o cabo de rede.**

## 2. Durante a instalação

1. **Dê boot pelo pendrive.**
2. **Escolha o disco.** Selecione **somente o disco do Windows**, apague as partições **dele** e clique em **Next**. Não mexa nos outros discos.
3. **Digite o nome do computador:** até 15 caracteres, com letras, números e hífen. Use um nome diferente do da sua conta.
4. Se aparecer a tela de rede, clique em **I don't have internet** e depois em **Continue with limited setup**.
5. **Crie a sua conta.** Ela já nasce como administradora. A senha é opcional: em branco, a conta fica sem senha.
6. O Windows entra sozinho. Espere um ou dois minutos até a área de trabalho estabilizar.

## 3. Depois da instalação

1. **Conecte a internet.** O painel **"Configurando seu PC"** instala o Visual C++, o DirectX e o Office básico, em 15 a 40 minutos. Fechar o painel não interrompe nada; o atalho **Progresso da instalação** o reabre.
2. **Quando terminar, aperte R** para reiniciar.
3. **Abra o Edge de novo.** Ele é atualizado sozinho em segundo plano ([por quê](#7-microsoft-edge)). Se não reiniciou, feche todas as janelas dele e abra outra vez.
4. **Entre no Office** com a conta que tem a sua licença.
5. **Use os atalhos opcionais, se quiser:**
   - **Instalar Português (Brasil):** instala o idioma sem trocar o do Windows.
   - **Instalar WSL + Ubuntu:** clique, reinicie e clique de novo.
   - **Instalar Fluent New Tab:** veja [como ligar a extensão](#7-microsoft-edge).
   - **Ativar o Windows + Office:** roda um script de terceiros. Leia os [avisos](../../README.md#avisos-importantes) antes.

### Confira o resultado

Baixe o [Verificar.ps1](../5-testes/Verificar.ps1), abra o PowerShell como administrador na pasta dele e rode:

```powershell
powershell -ExecutionPolicy Bypass -File .\Verificar.ps1
```

São 88 verificações. Só **"Tarefa PosFormatacao registrada"** deve falhar: a rotina terminou e apagou a própria tarefa. Se você já instalou o WSL, "Recursos do WSL desligados" também falha, e é normal.

## 4. Ajustes manuais de latência

São os mesmos do Windows 11: driver de vídeo completo, taxa de atualização máxima do monitor, taxa variável, modo de baixa latência, limite de FPS e sobreposições. Siga a [lista do guia do Windows 11](../../windows-11/2-docs/Guia-Formatacao.md#4-ajustes-manuais-de-latência).

## 5. Se algo der errado

**A instalação travou.** Aperte **Shift+F10** para abrir o Prompt de Comando, renomeie o XML no pendrive e reinicie. A instalação volta a ser a manual. Exemplo, se o pendrive for `D:`:

```bat
ren D:\autounattend.xml desligado.xml
```

**Apareceu "Security Violation" no boot.** A ISO do Windows 10 traz um arquivo de inicialização antigo, que PCs atualizados podem recusar. Desligue o Secure Boot na BIOS, instale e ligue de novo.

**Alguma instalação falhou.** Cada etapa tenta até 3 vezes, nos logons seguintes. Os registros ficam em:

| Arquivo | O que registra |
|---|---|
| `C:\ProgramData\PosFormatacao\PosInternet.log` | Visual C++, DirectX, Office, DNS e placa de rede |
| `C:\ProgramData\AtualizarEdge\AtualizarEdge.log` | Atualização do Edge |
| `C:\ProgramData\LimpezaTemp\Limpeza.log` | Limpeza diária |
| `C:\Windows\Setup\Scripts\*.log` | Etapas da instalação |

**Continua sem funcionar.** [Abra uma issue](https://github.com/viniciuscorredeira/sharp-window/issues/new/choose). Antes de colar um log, apague o nome do computador e o da conta.

## 6. O que muda em relação ao Windows 11

| Só no Windows 11 | Só no Windows 10 |
|---|---|
| Barra de tarefas à esquerda e "Finalizar tarefa" | Menu Iniciar sem blocos |
| Menu de contexto clássico (o 10 já é assim) | Barra sem "Notícias e interesses", "Reunir agora", Cortana e Pessoas |
| `sudo` e bloqueio do Recall e da IA do Paint e do Bloco de Notas | Windows Update preso no 22H2, sem oferta do Windows 11 |
| DNS criptografado no sistema | Edge antigo da ISO atualizado sozinho |
| Proteção do LSA | |

- **DNS:** o Windows 10 não tem DNS criptografado no sistema, então fica o DNS comum do Google. Para criptografar, use a opção de DNS seguro do navegador.
- **Proteção do LSA:** no Windows 10, ela grava uma trava no firmware difícil de desfazer, e por isso ficou de fora.

O restante é igual. A lista completa, com uma coluna para cada Windows, está em [FUNCIONALIDADES.md](../../FUNCIONALIDADES.md).

## 7. Microsoft Edge

O Edge vem pronto para o dia a dia: sem IA, sem propaganda, com o Google como buscador e sem ficar aberto em segundo plano.

- **Atualização automática:** a ISO traz um Edge de 2021. Quando a internet é conectada, uma tarefa chama o atualizador oficial da Microsoft e se apaga ao terminar. Uma janela antiga já vem aberta no primeiro logon: feche **todas** alguns minutos depois e abra de novo.
- **uBlock Origin Lite** se instala sozinho depois dessa atualização e bloqueia anúncios e rastreadores. Dá para desligar, mas não desinstalar. Se não aparecer, abra `edge://settings/help` e clique em **Reiniciar** no fim da atualização.
- **Login bloqueado:** não dá para entrar com conta Microsoft no Edge, porque isso faria o navegador ignorar boa parte das políticas. Leve os favoritos por exportar e importar.
- **"Gerenciado pela sua organização"** é como o Edge indica que há políticas. A lista está em `edge://policy`.

**Para ligar o Fluent New Tab**, a nova guia personalizável:

1. Abra o atalho **Instalar Fluent New Tab**, clique em **Obter** e em **Adicionar extensão**.
2. O Edge desliga a extensão em seguida e mostra um aviso. Clique em **Ativar** **nesse aviso** e ligue o interruptor na página que abre. O "Ativar" da página da loja não basta.
3. Abra uma nova guia e escolha **Manter alterações**.

## 8. O que esperar no dia a dia

- **Sem Microsoft Store e sem Xbox.** Jogos que exigem conta Xbox não entram, nem pela Steam.
- **Sem notificações** na tela e sem o ditado por voz (Win+H).
- **Alguns jogos e anti-cheats recentes** não suportam mais o Windows 10.
- **Recursos novos do WSL** podem chegar só no Windows 11.
- **Para liberar a troca para o Windows 11** pelo Windows Update, apague os valores `TargetReleaseVersion`, `ProductVersion` e `TargetReleaseVersionInfo` em `HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate`. O recomendado, porém, é formatar com a versão do Windows 11.

## 9. Testar antes em máquina virtual

Dá para ver tudo funcionando no Hyper-V antes de formatar o PC. Siga o [roteiro de teste](Roteiro-Teste-Final.md).
