# Sharp Window para Windows 10 Pro 22H2

Os mesmos ajustes da [versão para Windows 11](../windows-11/README.md), adaptados ao Windows 10.

[← Página inicial](../README.md) · [Guia de formatação](2-docs/Guia-Formatacao.md) · [Funcionalidades](../FUNCIONALIDADES.md) · [Novidades](../CHANGELOG.md)

> [!WARNING]
> **O Windows 10 não recebe mais correções de segurança da Microsoft.** Use o Windows 11 sempre que o PC permitir.

## Como usar

1. [Baixe o pacote para o pendrive](https://github.com/viniciuscorredeira/sharp-window/releases/latest/download/Windows-Clean-Windows-10-Pro-22H2-pendrive.zip).
2. Siga o [guia de formatação](2-docs/Guia-Formatacao.md).
3. Leia os [avisos importantes](../README.md#avisos-importantes) antes de instalar.

## Situação

| Item | Estado |
|---|---|
| Revisão dos ajustes | 6, de 27/12/2026 |
| Teste em máquina virtual | ✅ 87 de 88 verificações, e 90 de 90 no Edge. A falha é esperada: a tarefa pós-internet se apaga ao terminar |
| Como foi testada | Com o mesmo XML do pacote e a ISO oficial em inglês |
| Ainda não testado | Revisão 6 em um PC real e o atalho de ativação |

O histórico completo está na [especificação](2-docs/Especificacao-Funcional.md#7-histórico).

## O que muda em relação ao Windows 11

- **Sai o que só existe no 11:** barra à esquerda, widgets, `sudo`, Recall e IA do Paint e do Bloco de Notas.
- **Entra o que só o 10 precisa:** Iniciar sem blocos e barra sem "Notícias e interesses", Cortana, Pessoas e "Reunir agora".
- **O Windows Update fica no 22H2** e não oferece o Windows 11.
- **O DNS do Google não é criptografado**, porque o Windows 10 não tem esse recurso no sistema.
- **O Edge antigo da ISO se atualiza sozinho**, para o uBlock Origin Lite poder se instalar.

## Pastas

| Pasta | Conteúdo |
|---|---|
| [1-pendrive](1-pendrive) | O XML oficial, pronto para copiar. Não edite à mão |
| [2-docs](2-docs) | [Guia](2-docs/Guia-Formatacao.md), [especificação](2-docs/Especificacao-Funcional.md) e [roteiro de teste](2-docs/Roteiro-Teste-Final.md) |
| [3-fontes](3-fontes) | Scripts que vão dentro do XML |
| [4-gerador](4-gerador) | `build.ps1`, que monta o XML, e o papel de parede |
| [5-testes](5-testes) | Verificador, criação de VM e testes simulados |

Para mudar alguma coisa, comece pelo [guia de contribuição](../CONTRIBUTING.md) e pelo [CLAUDE.md](CLAUDE.md), que descreve o fluxo técnico.
