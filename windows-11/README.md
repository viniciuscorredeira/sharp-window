# Sharp Window para Windows 11 Pro

Instalação automática do **Windows 11 Pro** para um PC de programação e jogos: baixa latência, pouca coisa em segundo plano e mais privacidade.

[← Página inicial](../README.md) · [Guia de formatação](2-docs/Guia-Formatacao.md) · [Funcionalidades](../FUNCIONALIDADES.md) · [Novidades](../CHANGELOG.md)

## Duas formas de usar

| | Pacote para o pendrive | ISO gerada pelo montador |
|---|---|---|
| **Como funciona** | Você grava a ISO oficial e copia o `autounattend.xml` | O montador junta a ISO oficial e o XML em uma ISO só |
| **Versão do Windows** | A da ISO oficial que você baixar | 26H2 |
| **Atalho "Ativar o Windows + Office"** | Sim | Não |
| **Papel de parede do projeto** | Sim | Não |
| **Começar** | [Baixar o pacote](https://github.com/viniciuscorredeira/sharp-window/releases/latest/download/Windows-Clean-Windows-11-Pro-pendrive.zip) e seguir o [guia](2-docs/Guia-Formatacao.md) | [Abrir o montador](6-montador/README.md) |

Todos os outros ajustes são iguais. Leia os [avisos importantes](../README.md#avisos-importantes) antes de instalar.

## Situação

| Item | Estado |
|---|---|
| Revisão dos ajustes | 11, de 27/12/2026 |
| Teste em máquina virtual | ✅ 87 de 88 verificações, e 90 de 90 no Edge. A falha é esperada: a tarefa pós-internet se apaga ao terminar |
| Como foi testada | Pela ISO do montador. O XML do pendrive tem os mesmos ajustes, mais o atalho de ativação e o papel de parede |
| Ainda não testado | Revisão 11 em um PC real e o atalho de ativação |

O histórico completo está na [especificação](2-docs/Especificacao-Funcional.md#10-histórico-de-revisões).

## Pastas

| Pasta | Conteúdo |
|---|---|
| [1-pendrive](1-pendrive) | O XML oficial, pronto para copiar. Não edite à mão |
| [2-docs](2-docs) | Guia, especificação e roteiro de teste |
| [3-fontes](3-fontes) | Scripts que vão dentro do XML |
| [4-gerador](4-gerador) | `build.ps1`, que monta o XML, e o papel de parede |
| [5-testes](5-testes) | Verificadores, criação de VM e testes simulados |
| [6-montador](6-montador) | Gera a ISO do Windows 11 26H2 já com os ajustes |

## Documentos

| Documento | Para quê |
|---|---|
| [Guia de formatação](2-docs/Guia-Formatacao.md) | Instalar, passo a passo, e resolver problemas |
| [Especificação funcional](2-docs/Especificacao-Funcional.md) | Detalhe técnico de cada ajuste, riscos, testes e SHA-256 |
| [Funcionalidades e validação](2-docs/Funcionalidades-oficial.md) | Como cada item foi testado |
| [Roteiro de teste](2-docs/Roteiro-Teste-Final.md) | Testar em máquina virtual, fase por fase |
| [Pesquisa de melhorias](2-docs/Pesquisa-Melhorias-2026-12.md) | Estudo que originou as revisões 5 e 6 |

Para mudar alguma coisa, comece pelo [guia de contribuição](../CONTRIBUTING.md) e pelo [CLAUDE.md](CLAUDE.md), que descreve o fluxo técnico.
