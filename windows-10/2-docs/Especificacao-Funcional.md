# Especificação funcional: Windows 10 Pro 22H2

[← Página do Windows 10](../README.md) · [Guia de formatação](Guia-Formatacao.md) · [Funcionalidades](../../FUNCIONALIDADES.md)

## 1. Identificação

| Campo | Valor |
|---|---|
| Artefato | `1-pendrive\autounattend-oficial.xml` |
| Sistema | Windows 10 Pro 22H2 (build 19045), x64, instalação em inglês (en-US) com formato e teclado brasileiros |
| Tamanho | 551.307 bytes |
| SHA-256 | `B8FADA5B876FC9912801BD11DC36047982A5F5726A1C139EDF485EC61319BE32` |
| Base do build | `4-gerador\base\base-gerada.xml`: **idêntica** ao oficial (mesmo tamanho e hash) |
| Codificação | ASCII puro, sem BOM, CRLF |
| Origem | gerador https://schneegans.de/windows/unattend-generator/ via `4-gerador\build.ps1` + scripts de `3-fontes` |
| Situação | **Aprovado para uso** (revisão 3 aprovada em VM em 10/12/2026; revisões 4 e 5, uBlock Origin Lite e Fluent New Tab por atalho, e 6, Edge atualizado sozinho, aprovadas em VM em 27/12/2026) |

## 2. Relação com o projeto do Windows 11

Este projeto foi criado em 10/12/2026 a partir do `windows-11`, revisão 7 (aprovada em VM no mesmo dia). **Toda funcionalidade F-xxx da especificação do Windows 11 vale aqui**, com as exceções da seção 3. Os IDs próprios deste projeto usam o prefixo **W10-F**.

Diferença de processo: aqui o XML gerado pelo build **já é o oficial**. O atalho "Ativar o Windows + Office", que no Windows 11 foi colado à mão num XML de formato antigo, vem do `3-fontes\PrimeiroLogon-Extra.ps1` (item 5).

## 3. Diferenças funcionais

### 3.1 Funcionalidades do Windows 11 que não entram

| Item do Windows 11 | Motivo |
|---|---|
| Barra de tarefas à esquerda (`LeftTaskbar`) | Só existe no Windows 11 |
| "Finalizar tarefa" na barra (`ShowEndTask`) | Só existe no Windows 11 |
| Widgets (`DisableWidgets`, políticas `Dsh`) | No Windows 10 o equivalente é "Notícias e interesses" (W10-F04) |
| Menu de contexto clássico (`ClassicContextMenu`) | O Windows 10 já usa o menu clássico |
| Pastas Explorador/Configurações no Iniciar (`StartFolders*`) | O gerador avisa que não tem efeito no Windows 10 |
| Pins do Iniciar vazios (`StartPinsMode=Empty`) | Substituído por `StartTilesMode=Empty` (W10-F02). `StartPinsMode=Default` continua na consulta porque o site exige o campo |
| `sudo` do Windows | Só existe no Windows 11 24H2+ |
| Recall/Click to Do, IA do Paint e do Bloco de Notas | Só existem no Windows 11 |
| `HideRecommendedSection`, `ShowOrHideMostUsedApps` | Políticas do Iniciar do Windows 11 |
| Galeria fora do Explorador | A Galeria só existe no Windows 11 |
| Proteção do LSA (`RunAsPPL=2`) | O valor 2 (sem trava UEFI) não existe no Windows 10; o valor 1 grava trava no firmware, difícil de desfazer. Fora até o usuário decidir |
| DNS criptografado (DoH) do sistema | O Windows 10 22H2 não tem DoH no sistema; fica o DNS comum do Google (W10-F07) |
| Variante sem requisitos (`-SemRequisitos`) | O Windows 10 não exige TPM nem Secure Boot |

### 3.2 Funcionalidades próprias do Windows 10

| ID | Funcionalidade | Como | Validação |
|---|---|---|---|
| W10-F01 | Edição e versão | Chave genérica do Pro do gerador; mídia oficial en-US | VM-A: build 19045 |
| W10-F02 | Menu Iniciar sem blocos | `StartTilesMode=Empty` (gerador grava `LayoutModification.xml` vazio no perfil padrão) | VM-A |
| W10-F03 | Iniciar sem "Mais usados" | `Start_TrackProgs=0` no perfil padrão; "Adicionados recentemente" continua pela política `HideRecentlyAddedApps` | VM-A |
| W10-F04 | Barra sem "Notícias e interesses" e sem "Reunir agora" | Políticas `Windows Feeds\EnableFeeds=0` e `HideSCAMeetNow=1` | VM-A |
| W10-F05 | Barra sem botões da Cortana e de Pessoas | `ShowCortanaButton=0` e `People\PeopleBand=0` no perfil padrão | VM-A |
| W10-F06 | Windows Update preso no 22H2 | Políticas `TargetReleaseVersion=1`, `ProductVersion="Windows 10"`, `TargetReleaseVersionInfo=22H2` | VM-A |
| W10-F07 | DNS do Google sem DoH | `PosInternet.ps1` grava 8.8.8.8/8.8.4.4 e os IPv6 do Google em todas as placas físicas, sem os comandos de DoH | VM-A |
| W10-F08 | Atalho "Ativar o Windows + Office" | `PrimeiroLogon-Extra.ps1` item 5; script do atalho gravado em ASCII (sem acentos, para não aparecerem trocados no PowerShell 5.1) | VM-A: atalho e script existem (não foi clicado, de propósito) |
| W10-F09 | Apps do Windows 10 removidos | As mesmas opções do gerador; no 10 elas também tiram Paint 3D, Visualizador 3D, Skype, Portal de Realidade Mista e OneNote | VM-A |

| W10-F10 | Janela do nome do computador em português | Igual à F-191 do Windows 11 (o `build.ps1` troca os textos do `GetComputerName.ps1`) | VM-A (revisão 2) |
| W10-F11 | Atalho "Ativar" avisa se faltar o Office | Igual à F-192 do Windows 11, no `PrimeiroLogon-Extra.ps1` item 5 | VM-A (revisão 2) |
| W10-F12 | Edge com sugestões de pesquisa | Igual à F-193 do Windows 11: política recomendada `SearchSuggestEnabled=1` | VM-A (revisão 2) |
| W10-F13 | Painel de progresso não congela com clique | O `Progresso.ps1` desliga a "Edição Rápida" do console do Windows 10 (conhost) só na janela do painel. Com ela ligada, um clique na janela entra em modo de seleção e congela a tela (a instalação continuava; só o painel parava, como visto pelo usuário). No Windows 11 o painel abre no Terminal, que não tem esse problema | VM-A (revisão 2) |
| W10-F14 | Edge otimizado | Igual às F-200 a F-205 do Windows 11 (revisão 9): 76 políticas travadas (sem IA, desempenho, sem recursos desnecessários, login bloqueado, privacidade com diagnóstico 0), Google por `ManagedSearchEngines`, sugestões recomendadas, uBlock Origin Lite (desde a revisão 4; antes, o uBlock Origin clássico, que deixou de instalar por ser Manifest V2) automático. Mesmo bloco no `Sistema-Extra.cmd`. A Fluent New Tab saiu daqui na revisão 5 (W10-F15) | VM-A (revisão 3) |
| W10-F15 | Atalho "Instalar Fluent New Tab" | Igual à F-206 do Windows 11: atalho opcional na área de trabalho que abre a extensão na loja do Edge, porque o Edge recusa por política extensão que troca a nova guia em PC doméstico. A pessoa ainda precisa ligá-la em `edge://extensions`, pelo aviso do Edge. `PrimeiroLogon-Extra.ps1` item 6 | VM-A (revisão 5) |
| W10-F16 | Edge atualizado sozinho | A ISO traz o Edge 92 (2021) e o uBlock Origin Lite exige o 128. A tarefa agendada `AtualizarEdge` (SYSTEM) começa no primeiro logon, espera a internet, chama o atualizador oficial que já vem com o Edge (`MicrosoftEdgeUpdate.exe`, modo silencioso) e se apaga quando a versão chega a 128 ou mais. Se não conseguir, tenta de novo quando o PC ligar, até 5 vezes. Não fecha o Edge: se estiver aberto, a versão nova vale ao reabrir. A pasta do script só aceita escrita de SYSTEM e Administradores. Fonte `3-fontes\AtualizarEdge.ps1` (base64, marcador `ATUALIZAR_EDGE_BASE64`), registrada no `PrimeiroLogon-Extra.ps1` item 7. Log: `C:\ProgramData\AtualizarEdge\AtualizarEdge.log` | VM-A (revisão 6) |

Legenda: **VM-A** = aprovado no teste em VM da seção 5; **XML** = conferido no arquivo, falta a VM.

## 4. Verificador

`5-testes\Verificar.ps1`: **88 verificações** (82 na revisão 1; a revisão 2 somou "Edge com sugestões de pesquisa" e "Atalho Ativar avisa se faltar o Office"; a revisão 3 somou "Edge otimizado", "Google como buscador" e "uBlock Origin e Fluent New Tab", que na revisão 4 virou "uBlock Origin Lite e Fluent New Tab" e na revisão 5 "uBlock Origin Lite automatico"; a revisão 6 somou "Win10: Edge atualizado ou na fila"). O `5-testes\TesteAtualizarEdge.ps1` testa a lógica da W10-F16 com tudo simulado (10 casos). Em relação às 83 do Windows 11:
- saíram barra à esquerda, Finalizar tarefa, DoH, menu clássico, pastas do Iniciar, Galeria e sudo; a lista de políticas perdeu as 2 de Widgets (22 itens) e o pacote A perdeu Recall/Click to Do, Paint, Bloco de Notas, `HideRecommendedSection` e `RunAsPPL` (16 itens);
- entraram 6 verificações "Win10:" (W10-F02, F04, F05, F06, build 19045, F08);
- "Iniciar sem Mais usados/Recentes" passou a olhar `Start_TrackProgs`;
- a lista de apps removidos ganhou os do Windows 10.

Para a ISO do aplicativo: `-Montador` deixa de fora o que só existe no XML do pendrive, e `-Manteve` recebe os itens que a pessoa desligou (`Store`, `Xbox`, `Paint3D`, `WordPad`, `IniciarVazio`, `SemWidgets` e `TemaEscuro`) e confere que eles ficaram como a Microsoft entrega. Sem esses parâmetros, continuam as 88.

O `TesteDns.ps1` do Windows 11 não foi trazido: ele testa DoH.

## 5. Teste em máquina virtual (10/12/2026)

Artefato: revisão 1 (SHA-256 `930A4FC2...046870DACD`), em VM nova `Teste-W10` (geração 2, TPM e Secure Boot ligados), mídia oficial da Microsoft em inglês, com a `verificar10.iso`. Roteiro: [Roteiro-Teste-Final.md](Roteiro-Teste-Final.md).

| Fase | Resultado |
|---|---|
| 1. Instalação | Aprovado (só disco, nome do PC e conta foram respondidos) |
| 2. Primeiro logon sem internet | Aprovado: 81 de 82 OK; só "DNS do Google" falhou (esperado) |
| 3. Internet e rotina pós-internet | Aprovado: o painel e a tarefa com `conhost --headless` funcionaram no Windows 10 |
| 4. Verificação final | Aprovado: 81 de 82 OK; só "Tarefa PosFormatacao registrada" falhou (esperado: a tarefa se apaga ao terminar) |
| Extra: atalho "Instalar Português (Brasil)" | Aprovado: `Install-Language` funcionou no Windows 10 |

Não exercitados: o atalho "Ativar o Windows + Office" (de propósito), o atalho do WSL e os ajustes manuais de latência.

### 5.1 Teste da revisão 2 (10/12/2026)

Artefato: revisão 2 (SHA-256 `F8EB4DA2...ADB200C8`), em VM nova `Teste-W10`, com a `verificar10-r2.iso` (84 verificações). Resultado relatado pelo usuário: tudo funcionando. Conferidos: janela do nome do computador em português (inclusive a mensagem de nome inválido), aviso do Office no atalho Ativar antes de o Office existir (respondido N), painel de progresso continuando a atualizar depois de clicar dentro dele, sugestões de pesquisa no Edge e o verificador nas duas fases.

### 5.2 Teste da ISO do aplicativo (27/12/2026)

ISO montada pelo aplicativo a partir da ISO oficial do Windows 10 22H2, no modo Personalizar, com 7 itens desligados (Microsoft Store, Xbox, Paint 3D, WordPad, Tema escuro, Sem Notícias e interesses e Iniciar sem blocos). VM nova `Teste-App10`, geração 2, com TPM e Secure Boot ligados.

| Fase | Resultado |
|---|---|
| Instalação | Aprovado: só disco, nome do PC e conta foram respondidos |
| Sem internet | `Verificar.ps1 -Montador -Manteve ...`: 92 de 93; só "DNS do Google" (esperado) |
| Com internet, no fim | 92 de 93; só "Tarefa PosFormatacao registrada" (esperado) |
| Edge | Foi do 92 para o 159 sozinho, e o uBlock Origin Lite apareceu ligado ao abrir o Edge novo. `VerificarEdge.ps1`: só "WebView2 instalado" falhou. É o Office quem o instala, em segundo plano, e ele não tinha chegado cerca de 6 minutos depois do Office, nem ao reiniciar e abrir o Word. No teste da revisão 6 ele chegou (W10-10). Reconferir na próxima VM |
| Itens mantidos | Tema claro, botão de Notícias e blocos do Iniciar no lugar; Store, Paint 3D e WordPad abrem |

O que a pessoa encontra ao manter a Store e o Xbox, por causa da idade da ISO: a Store pede uma atualização na primeira vez e depois funciona; o Xbox da ISO (2019) fecha ao abrir até ser atualizado pela Store, e o atualizado avisa que foi aposentado e manda baixar o aplicativo novo.

Não conferido: o painel da Game Bar (o processo inicia, mas nada apareceu na VM, que não tem placa de vídeo).

## 6. Pendências

| ID | Item | Situação |
|---|---|---|
| W10-01 | Adaptar o verificador | **Resolvido** (seção 4) |
| W10-02 | Teste em VM | **Resolvido** (seção 5) |
| W10-03 | Atalho de Português e `conhost --headless` no Windows 10 | **Resolvido** (seção 5) |
| W10-04 | Documentação | **Resolvido** (este documento, o guia e o roteiro) |
| W10-06 | Revisão 2 (W10-F10 a W10-F13) | **Resolvido:** aprovado no teste em VM de 10/12/2026 (seção 5.1). |
| W10-07 | Revisão 3: Edge otimizado (W10-F14) | **Resolvida em 10/12/2026:** testada pelo usuário em VM; tudo funcionando. |
| W10-08 | Revisão 4: uBlock Origin Lite no lugar do uBlock Origin (W10-F14) | **Resolvida em 27/12/2026** (VM da revisão 5). O usuário viu em 14/12/2026 que o uBlock Origin não instalava (só a Fluent New Tab). No mesmo dia, no Windows 10 real dele, o mesmo valor de `ExtensionInstallForcelist` da revisão 4 instalou o uBlock Origin Lite sozinho. |
| W10-09 | Revisão 5: Fluent New Tab por atalho (W10-F15) | **Resolvida em 27/12/2026:** VM nova `Teste-W10` com a `verificar10-r5.iso`. `Verificar.ps1`: 86 de 87 sem internet (só o DNS) e 86 de 87 no fim (só "Tarefa PosFormatacao registrada"), os dois esperados. `VerificarEdge.ps1` (do Windows 11, mesmas políticas): 90 de 90 com o Edge atualizado. O atalho abriu a loja e a extensão seguiu ligada depois de reiniciar. **Atenção:** a ISO traz o Edge 92 (2021), que não instala o uBlock Origin Lite; ele só chega depois que o Edge se atualiza (na VM, foi para o 159 por `edge://settings/help`, em duas etapas). |
| W10-10 | Revisão 6: Edge atualizado sozinho (W10-F16) | **Resolvida em 27/12/2026:** VM nova `Teste-W10-R6` com a `verificar10-r6.iso`. Com a rede ligada, o Edge foi do 92 para o 159 em menos de 2 minutos, numa rodada só, e a tarefa se apagou. Depois de fechar as janelas antigas do Edge (uma já vem aberta no primeiro logon) e abrir de novo, o uBlock Origin Lite apareceu ligado. `Verificar.ps1` (como administrador): 87 de 88 sem internet (só o DNS) e 87 de 88 no fim (só "Tarefa PosFormatacao registrada"), os dois esperados. `VerificarEdge.ps1`: 90 de 90 no fim; antes de o Office terminar, falha "WebView2 instalado". As novas tentativas e a desistência só foram testadas com simulação. |
| W10-05 | Proteção do LSA no Windows 10 (`RunAsPPL=1`, com trava UEFI) | Aberto, decisão do usuário |

## 7. Histórico

| Data | Mudança |
|---|---|
| 10/12/2026 | Revisão 1: projeto criado a partir do Windows 11 revisão 7; opções e scripts adaptados (seção 3); verificador com 82 verificações. |
| 10/12/2026 | Revisão 1 aprovada em VM (seção 5); documentação escrita. |
| 10/12/2026 | Revisão 2: correções pedidas pelo usuário (W10-F10 a W10-F13). Verificador com 84 verificações. Revisão 1 guardada em `9-legado\revisao-1`. Teste em VM pendente (W10-06). |
| 10/12/2026 | Revisão 2 aprovada em VM (seção 5.1); W10-06 resolvida. |
| 10/12/2026 | Revisão 3: Edge otimizado (W10-F14), igual à revisão 9 do Windows 11. Verificador com 87 verificações. Revisão 2 guardada em `9-legado\revisao-2`. Teste em VM pendente (W10-07). |
| 10/12/2026 | Revisão 3 aprovada em VM pelo usuário; W10-07 resolvida. |
| 14/12/2026 | Revisão 4: uBlock Origin Lite no lugar do uBlock Origin (igual à revisão 10 do Windows 11). Verificador continua com 87. Revisão 3 guardada em `9-legado\revisao-3`. Teste em VM pendente (W10-08). |
| 27/12/2026 | Revisão 5: a Fluent New Tab sai da instalação automática e vira o atalho opcional da W10-F15 (igual à revisão 11 do Windows 11). Verificador continua com 87. Revisão 4 guardada em `9-legado\revisao-4`. |
| 27/12/2026 | Revisão 5 aprovada em VM; W10-08 e W10-09 resolvidas. Guia com o passo de atualizar o Edge. |
| 27/12/2026 | Revisão 6: o Edge antigo da ISO se atualiza sozinho (W10-F16). Verificador com 88 verificações. Revisão 5 guardada em `9-legado\revisao-5`. |
| 27/12/2026 | Revisão 6 aprovada em VM; W10-10 resolvida. |
| 27/12/2026 | O aplicativo do montador passa a aceitar o Windows 10, com lista própria de itens (`6-montador\ajustes.json`). XML do pendrive sem mudança. ISO do aplicativo aprovada em VM (seção 5.2). |
