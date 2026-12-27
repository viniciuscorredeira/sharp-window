# Histórico de mudanças

O que mudou em cada versão publicada do Sharp Window. O formato segue o [Keep a Changelog](https://keepachangelog.com/pt-BR/1.1.0/).

Cada Windows tem a sua própria **revisão** dos ajustes, com o histórico técnico na especificação do [Windows 11](windows-11/2-docs/Especificacao-Funcional.md#10-histórico-de-revisões) e do [Windows 10](windows-10/2-docs/Especificacao-Funcional.md#7-histórico).

| Versão | Data | Windows 11 | Windows 10 |
|---|---|---|---|
| [2.0.0](#200---2026-12-27) | 27/12/2026 | Revisão 11 | Revisão 6 |
| [1.3.0](#130---2026-12-27) | 27/12/2026 | Revisão 11 | Revisão 6 |
| [1.2.0](#120---2026-12-27) | 27/12/2026 | Revisão 11 | Revisão 5 |
| [1.1.0](#110---2026-12-14) | 14/12/2026 | Revisão 10 | Revisão 4 |
| [1.0.0](#100---2026-12-11) | 11/12/2026 | Revisão 9 | Revisão 3 |

## [2.0.0] - 2026-12-27

O Sharp Window virou um aplicativo. Os XMLs são os mesmos da 1.3.0.

### Alterado

- **O aplicativo passa a ser a forma principal de usar o projeto.** O XML avulso continua disponível, como opção avançada.
- **Novo nome: Sharp Window.** Até a 1.3.0, o projeto se chamava Windows Clean. Os pacotes já publicados mantêm o nome antigo no arquivo.
- O montador agora salva a ISO como `Sharp-Window-26H2.iso`, com o rótulo `SHARP_WINDOW_26H2`.
- README, guias e páginas de cada versão reescritos para quem chega ao projeto pela primeira vez.

### Adicionado

- **Aplicativo Sharp Window** ([`montador/`](montador/README.md)): monta a ISO do Windows 11 26H2 ou do Windows 10 22H2 com a Limpeza total ou com grupos e itens escolhidos pela pessoa.
- O montador também aceita a ISO do Windows 10 22H2 (`-Windows 10` ou `windows-10\6-montador\Montar-ISO.cmd`).
- O montador para se o aplicativo for fechado, testa se pode gravar na pasta antes de começar e, se for cancelado no fim, não deixa a ISO no disco.
- Logo do projeto.
- [Guia do Rufus](GUIA-RUFUS.md), com foto de cada tela e todas as configurações para o Windows 11 e o Windows 10.
- Este histórico, o [guia de contribuição](CONTRIBUTING.md), a [política de segurança](SECURITY.md) e os modelos de issue e de pull request.

## [1.3.0] - 2026-12-27

### Adicionado

- **Windows 10:** o Edge antigo da ISO é atualizado sozinho quando a internet é conectada, pelo atualizador oficial da Microsoft (W10-F16).

### Corrigido

- **Windows 10:** o uBlock Origin Lite não se instalava enquanto o Edge não fosse atualizado, porque a extensão exige uma versão mais nova que a da ISO.

## [1.2.0] - 2026-12-27

### Adicionado

- [Montador da ISO](windows-11/6-montador/README.md) do Windows 11 26H2, que gera no próprio PC uma ISO já com os ajustes.
- `VerificarEdge.ps1`, que confere as políticas e as extensões do Edge item por item.

### Alterado

- O Fluent New Tab virou um atalho opcional nas duas versões, porque o Edge recusa a instalação automática de extensões que trocam a nova guia (F-206 e W10-F15).

## [1.1.0] - 2026-12-14

### Alterado

- O uBlock Origin Lite entrou no lugar do uBlock Origin, que usa um formato antigo de extensão (Manifest V2) e deixou de ser instalado pelo Edge.

## [1.0.0] - 2026-12-11

### Adicionado

- Primeira versão pública, com pacotes para o Windows 11 Pro e o Windows 10 Pro 22H2.

[2.0.0]: https://github.com/viniciuscorredeira/sharp-window/compare/v1.3.0...v2.0.0
[1.3.0]: https://github.com/viniciuscorredeira/sharp-window/compare/v1.2.0...v1.3.0
[1.2.0]: https://github.com/viniciuscorredeira/sharp-window/compare/v1.1.0...v1.2.0
[1.1.0]: https://github.com/viniciuscorredeira/sharp-window/compare/v1.0.0...v1.1.0
[1.0.0]: https://github.com/viniciuscorredeira/sharp-window/releases/tag/v1.0.0
