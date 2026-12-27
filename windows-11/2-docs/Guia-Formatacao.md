# Guia de formatação: Windows 11 Pro

Do pendrive ao PC pronto para uso, com a ISO montada pelo Sharp Window ou com o `autounattend.xml` avulso. Vale para a revisão 11 dos ajustes.

[← Página do Windows 11](../README.md) · [Funcionalidades](../../FUNCIONALIDADES.md) · [Avisos importantes](../../README.md#avisos-importantes)

## Sumário

1. [Antes de começar](#1-antes-de-começar)
2. [Durante a instalação](#2-durante-a-instalação)
3. [Depois da instalação](#3-depois-da-instalação)
4. [Ajustes manuais de latência](#4-ajustes-manuais-de-latência)
5. [Dev Drive para projetos (opcional)](#5-dev-drive-para-projetos-opcional)
6. [Se algo der errado](#6-se-algo-der-errado)
7. [O que já vem ajustado](#7-o-que-já-vem-ajustado)
8. [O que esperar no dia a dia](#8-o-que-esperar-no-dia-a-dia)
9. [Testar antes em máquina virtual](#9-testar-antes-em-máquina-virtual)

---

## 1. Antes de começar

> [!TIP]
> **Montou a ISO com o [aplicativo Sharp Window](../../README.md#como-usar)?** No item 2, grave a `Sharp-Window-26H2.iso` com o Rufus, e pule o item 3: o XML já está dentro dela. O resto do guia é igual. A ISO vem sem o atalho de ativação e sem o papel de parede e, se você desligou itens em Personalizar, eles ficam como vêm de fábrica.

1. **Faça backup** de tudo o que importa no disco do Windows. Exporte os favoritos do navegador: no Edge, **Ctrl+Shift+O** → **...** → **Exportar favoritos**.
2. **Crie o pendrive** com a [Media Creation Tool](https://www.microsoft.com/software-download/windows11) da Microsoft ou com o Rufus.
   - O idioma precisa ser **English (United States)**. Com "English International" ou português, a instalação pode dar erro.
   - No Rufus, siga o [guia com fotos](../../GUIA-RUFUS.md) e **desmarque todas as personalizações do Windows**. Elas criam outro arquivo de resposta, que conflita com este.
3. **Copie o `autounattend.xml` para a raiz do pendrive**, junto das pastas `boot`, `efi` e `sources`.
   - No [pacote da versão](https://github.com/viniciuscorredeira/sharp-window/releases/latest), o arquivo já vem com o nome certo.
   - Se pegar o `autounattend-oficial.xml` direto do repositório, renomeie para `autounattend.xml`.
   - Deixe **só um** XML na raiz.
4. **Na BIOS, confira três itens:**
   - virtualização da CPU ligada (SVM na AMD, VT-x na Intel);
   - TPM ligado (fTPM na AMD, PTT na Intel);
   - Secure Boot ligado.
5. **Desconecte o cabo de rede.**

## 2. Durante a instalação

1. **Dê boot pelo pendrive.**
2. **Escolha o disco.** Selecione **somente o disco do Windows**, apague as partições **dele** e clique em **Next**. Não mexa nos outros discos.
3. **Digite o nome do computador:** até 15 caracteres, com letras, números e hífen. Use um nome diferente do da sua conta.
4. Se aparecer "Let's connect you to a network", clique em **I don't have internet**.
5. **Crie a sua conta** em "Who's going to use this device?". São até 20 caracteres, sem `\ / [ ] : ; | = , + * ? < > "`. Ela já nasce como administradora.
6. **Senha:** é opcional. Em branco, a conta fica sem senha e o Windows não faz perguntas de segurança.
7. O Windows entra sozinho na sua conta. Espere um ou dois minutos até a área de trabalho estabilizar.

## 3. Depois da instalação

### Conecte a internet

O painel **"Configurando seu PC"** já está aberto e percebe a conexão sozinho. Ele instala o Visual C++, o DirectX e o Office básico, e no fim ajusta o DNS e a placa de rede. Leva de 15 a 40 minutos.

- Fechar o painel **não** interrompe nada. Para reabrir, use o atalho **Progresso da instalação**.
- Quando terminar, aperte **R** para reiniciar.
- Entre no Office com a conta que tem a sua licença.

### Atalhos opcionais

**Instalar Português (Brasil).** Instala o pacote de idioma pelo Windows Update, em 15 a 40 minutos, sem mostrar porcentagem. Não troca o idioma do Windows e mantém os seus teclados. No fim, explica como trocar o idioma de exibição, se você quiser.

**Instalar WSL + Ubuntu.** Os recursos do Linux vêm desligados, para o hipervisor não ficar ativo à toa.

1. Clique no atalho e aceite o pedido de administrador. Ele liga os recursos e pergunta se pode reiniciar.
2. Depois de reiniciar, clique **de novo**. A instalação leva de 5 a 15 minutos.
3. Abra o Terminal e crie o seu usuário Linux:

   ```powershell
   wsl -d Ubuntu
   ```

Se aparecer **"Forbidden (403)"**, o GitHub recusou o download pelo limite de consultas por hora. O atalho tenta outro caminho, pela Microsoft. Se os dois falharem, espere uma hora e clique de novo.

**Instalar Fluent New Tab.** Veja [como ligar a extensão](#microsoft-edge).

**Ativar o Windows + Office.** Roda um script de terceiros. Leia os [avisos](../../README.md#avisos-importantes) antes. Se este PC já teve o Windows Pro ativado, ele costuma reativar sozinho pela licença digital quando entra na internet, e o atalho não é necessário.

### Confira o resultado

Baixe o [Verificar.ps1](../5-testes/Verificar.ps1), abra o PowerShell como administrador na pasta dele e rode:

```powershell
powershell -ExecutionPolicy Bypass -File .\Verificar.ps1
```

São 88 verificações. Só **"Tarefa PosFormatacao registrada"** deve falhar: a rotina terminou e apagou a própria tarefa. Se você já instalou o WSL, "Recursos do WSL desligados" também falha, e é normal.

## 4. Ajustes manuais de latência

São os que mais fazem diferença, e o XML não consegue aplicar porque dependem do driver e do monitor.

- [ ] **Driver de vídeo completo**, pelo site da NVIDIA, da AMD ou da Intel. O Windows Update só traz um básico. Escolha a instalação personalizada e deixe de fora o que não usa.
- [ ] **Driver do chipset**, pelo site do fabricante da placa-mãe.
- [ ] **Taxa de atualização máxima em cada monitor:** Configurações → Sistema → Tela → Tela avançada. O Windows costuma começar em 60 Hz, e este é o maior ganho real.
- [ ] **Taxa variável** (FreeSync ou G-SYNC Compatible), no menu do monitor e depois no painel do driver.
- [ ] **Modo de baixa latência** no painel do driver (Anti-Lag na AMD, Low Latency Mode na NVIDIA). Se o jogo tiver Reflex ou Anti-Lag 2, prefira a opção do jogo.
- [ ] **Limite de FPS uns 3 abaixo da taxa do monitor**, por exemplo 141 em um de 144 Hz. Prefira o limitador do próprio jogo.
- [ ] **Sobreposições desligadas** nos programas que você não usa: Discord, Steam, Epic Games e driver de vídeo.

## 5. Dev Drive para projetos (opcional)

É um volume feito para código. O antivírus o verifica em modo de desempenho, então instalar pacotes, clonar repositórios e compilar fica mais rápido. Não use para jogos nem arquivos comuns.

1. Abra Configurações → Sistema → Armazenamento → Configurações avançadas de armazenamento → Discos e volumes → **Criar Dev Drive**.
2. Escolha **Criar novo VHD**, que guarda tudo em um arquivo e não mexe nas partições. Marque "Expansão dinâmica" para ele só ocupar o que usar.
3. Reserve pelo menos **50 GB**, de preferência em um SSD.
4. Dê uma letra, por exemplo `X:`, e um nome.
5. Confira se ele é confiável ("trusted"), no PowerShell como administrador:

   ```powershell
   fsutil devdrv query X:
   ```

6. Coloque os repositórios nele e, se quiser, aponte para lá os caches de pacotes:

   ```powershell
   npm config set cache X:\caches\npm --global
   ```

   ```powershell
   setx PIP_CACHE_DIR X:\caches\pip
   ```

## 6. Se algo der errado

**A instalação travou.** Aperte **Shift+F10** para abrir o Prompt de Comando, renomeie o XML no pendrive e reinicie. A instalação volta a ser a manual. Exemplo, se o pendrive for `D:`:

```bat
ren D:\autounattend.xml desligado.xml
```

**Alguma instalação falhou.** Cada etapa tenta até 3 vezes, nos logons seguintes, e depois desiste. Os registros ficam em:

| Arquivo | O que registra |
|---|---|
| `C:\ProgramData\PosFormatacao\PosInternet.log` | Visual C++, DirectX, Office, DNS e placa de rede |
| `C:\ProgramData\LimpezaTemp\Limpeza.log` | Limpeza diária |
| `C:\Windows\Setup\Scripts\*.log` | Etapas da instalação |

**Continua sem funcionar.** [Abra uma issue](https://github.com/viniciuscorredeira/sharp-window/issues/new/choose). Antes de colar um log, apague o nome do computador e o da conta.

| Situação | O que fazer |
|---|---|
| Sem internet em hotel, empresa ou Wi-Fi com página de login | Essas redes bloqueiam DNS criptografado. Em Configurações → Rede e Internet → (sua placa) → Atribuição de servidor DNS, escolha **Automático (DHCP)** |
| Adaptador de rede novo sem o DNS do Google | O ajuste vale para as placas presentes na instalação. Configure no mesmo lugar |
| Um jogo ou anti-cheat pede a Integridade da Memória | Segurança do Windows → Segurança do dispositivo → Isolamento de núcleo |
| O Menu Iniciar ainda tem atalhos fixados | Pode acontecer em ISOs mais novas. Desafixe à mão |
| A caixa de pesquisa apareceu na barra | Clique com o botão direito na barra → Configurações → Pesquisa → Ocultar |

## 7. O que já vem ajustado

Resumo por tema. A lista completa está em [FUNCIONALIDADES.md](../../FUNCIONALIDADES.md), e os detalhes técnicos, na [especificação](Especificacao-Funcional.md).

### Latência

| Ajuste | Efeito |
|---|---|
| USB sem suspensão e sem economia de link | Mouse e teclado não "cochilam" entre um movimento e outro |
| PCIe sem economia de link | Placa de vídeo, SSD e rede respondem sem precisar acordar |
| Placa de rede sem economia, sem moderação de interrupção e sem Flow Control | Menos atraso e variação, com um pouco mais de uso de CPU. O Wake-on-LAN não é alterado |
| Atalhos de Teclas de Filtragem e de Alternância desligados | Segurar Shift ou Num Lock não tira o foco do jogo |
| Botão Xbox e View + Menu do controle sem função no sistema | Nada abre por cima do jogo |
| Integridade da Memória e Credential Guard desligados | Mais FPS, com menos proteção ([aviso](../../README.md#avisos-importantes)) |

Se você instalar o WSL2, o hipervisor dele fica ligado. As Informações do Sistema podem então mostrar "Segurança baseada em virtualização: em execução" sem nenhum serviço ativo. É normal.

Ajustes populares sem efeito comprovado ficaram [de fora de propósito](../../FUNCIONALIDADES.md#18--o-que-ficou-de-fora-de-propósito).

### Conforto para programar

- Menu do botão direito clássico, e o Explorador abre em "Este Computador".
- Histórico da área de transferência com **Win+V**, sem nuvem.
- `sudo` no terminal comum, com o pedido de administrador na mesma janela.
- `ssh-agent` ligado: rode `ssh-add` uma vez, e o Git usa a chave. Em uma conta nova, crie antes a pasta `.ssh`.
- Tecla segurada repete mais cedo, e o Num Lock já vem ligado no login.

### Microsoft Edge

O Edge vem pronto para o dia a dia: sem IA, sem propaganda, com o Google como buscador e sem ficar aberto em segundo plano.

- **uBlock Origin Lite** se instala sozinho e bloqueia anúncios e rastreadores. Dá para desligar, mas não desinstalar. Ele substitui o uBlock Origin clássico, que usa um formato antigo de extensão que o Edge deixou de instalar.
- **Login bloqueado:** não dá para entrar com conta Microsoft no Edge, porque isso faria o navegador ignorar boa parte das políticas. Leve os favoritos por exportar e importar.
- **"Gerenciado pela sua organização"** é como o Edge indica que há políticas. A lista está em `edge://policy`.

**Para ligar o Fluent New Tab**, a nova guia personalizável:

1. Abra o atalho **Instalar Fluent New Tab**, clique em **Obter** e em **Adicionar extensão**.
2. O Edge desliga a extensão em seguida e mostra um aviso. Clique em **Ativar** **nesse aviso** e ligue o interruptor na página que abre. O "Ativar" da página da loja não basta.
3. Abra uma nova guia e escolha **Manter alterações**.

### Privacidade

A telemetria fica no mínimo que o Windows Pro permite. Ficam desligados o ID de anúncio, o histórico de atividades, a pesquisa na nuvem, o Relatório de Erros, a sincronização de configurações, o Localizar Meu Dispositivo e as sugestões de aplicativos.

## 8. O que esperar no dia a dia

- **Sem Microsoft Store.** Aplicativos da loja só instalam se você a reinstalar.
- **Sem Xbox.** Jogos que exigem conta Xbox não entram, nem pela Steam (Forza, Sea of Thieves, Minecraft Launcher, Halo). Dá para reinstalar o componente.
- **Sem notificações** na tela.
- **Sem itens recentes** no Explorador, no Iniciar e no botão direito dos ícones da barra. Para voltar: Configurações → Personalização → Iniciar.
- **Sem o ditado por voz (Win+H)**, efeito colateral de desligar a coleta de voz.
- **Sem imagens do dia** (Spotlight) na tela de bloqueio.
- **O PC gasta alguns watts a mais** parado, porque a economia de energia fica desligada.
- **O Windows Update** pode, raramente, reiniciar sozinho mesmo com a proteção ligada.
- **O Office pode trazer o OneDrive de volta.** Se acontecer, desinstale em Configurações → Aplicativos.

## 9. Testar antes em máquina virtual

Dá para ver tudo funcionando no Hyper-V antes de formatar o PC. Siga o [roteiro de teste](Roteiro-Teste-Final.md).
