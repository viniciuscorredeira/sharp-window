# Scripts do montador da ISO

Os scripts que o [aplicativo Sharp Window](../../montador/README.md) usa para montar a ISO. Também funcionam sozinhos, pela linha de comando.

> [!TIP]
> **Só quer montar a sua ISO?** [Baixe o aplicativo](https://github.com/viniciuscorredeira/sharp-window/releases/latest/download/SharpWindow.exe): ele faz tudo isto com telas e deixa você escolher os itens.

[← Página do Windows 11](../README.md) · [Guia de formatação](../2-docs/Guia-Formatacao.md) · [Avisos importantes](../../README.md#avisos-importantes)

> **Situação: aprovado em máquina virtual em 27/12/2026** (Hyper-V, UEFI, Secure Boot e TPM ligados). A ISO instalou sozinha, 87 dos 88 itens do verificador passaram e o Windows Update levou o sistema da 26300.10251 para a 26300.10253. O item restante é esperado: a tarefa pós-internet se apaga ao concluir.
>
> Esse teste usou a revisão 10 dos ajustes. A revisão 11 (Fluent New Tab por atalho) foi aprovada no mesmo dia em outra VM, com o mesmo resultado no verificador; nela, o Windows Update não foi repetido.
>
> **Ainda não testado:** pendrive em um PC real, boot BIOS antigo e atualização para a próxima versão anual do Windows.

## Como usar sem o aplicativo

Monta sempre a Limpeza total. Para o Windows 10 22H2, use o `Montar-ISO.cmd` da pasta `windows-10\6-montador`.

1. Baixe o Windows 11 26H2 no [site da Microsoft](https://www.microsoft.com/software-download/windows11), em **English (United States)**, 64 bits. Serve a ISO direta ou a da Media Creation Tool.
2. [Baixe este repositório](https://github.com/viniciuscorredeira/sharp-window/archive/refs/heads/main.zip), extraia o `.zip` inteiro e abra a pasta `windows-11\6-montador`.
3. Dê dois cliques em **`Montar-ISO.cmd`** e escolha a ISO.
4. Se a página da Microsoft mostrar um código SHA-256 para a ISO, cole quando for pedido. A Media Creation Tool não tem esse código: só aperte Enter.
5. Espere alguns minutos. A `Sharp-Window-26H2.iso` aparece na mesma pasta, com um relatório ao lado.

Não precisa de administrador nem de instalar nada. São necessários uns 9 GB livres.

**Gravar no pendrive:** siga o [guia do Rufus](../../GUIA-RUFUS.md), sem o passo 5, e, na janela de personalização do Windows, **desmarque todas as opções**; elas podem conflitar com os ajustes da ISO.

## Antes de instalar, saiba que

- **A Microsoft Store é removida**, junto com os outros aplicativos da [lista de funcionalidades](../../FUNCIONALIDADES.md).
- **O Windows não vem ativado.** Use a sua licença do Windows 11 Pro.
- **Você escolhe o disco.** O instalador não apaga nada sozinho, mas a instalação limpa apaga o disco que você escolher. Faça backup.
- **A ISO é para instalação limpa**, não para atualizar um Windows já instalado.
- **As atualizações continuam ligadas.** O Windows Update não é bloqueado nem preso à 26H2.
- **A ISO é para uso próprio.** Os termos da Microsoft não permitem publicar cópias do Windows; compartilhe o montador, não a ISO.

## O que o montador confere

| Quando | O quê |
|---|---|
| Antes | Código SHA-256 (se informado), assinatura da Microsoft no instalador e no boot, versão 26H2, 64 bits, inglês, edição Pro e se a ISO já foi modificada |
| Depois | Todos os arquivos da ISO nova são idênticos aos da oficial; a única diferença é o `autounattend.xml` na raiz |

A imagem do Windows (`install.wim` ou `install.esd`) não é alterada. Os ajustes são aplicados durante a instalação.

## Para quem quer modificar

| Arquivo | Função |
|---|---|
| `Montar-ISO.ps1` | O montador. Opções: `-IsoOriginal`, `-Saida`, `-Sha256`, `-Xml`, `-AceitarOutraVersao`. Com `-Windows 10`, usa a ISO e o XML do Windows 10 22H2. As opções `-SoConferir`, `-Progresso`, `-Cancelar` e `-Resumo` são usadas pelo [aplicativo](../../montador/README.md) |
| `Aplicar-Ajustes.ps1` | Gera um XML personalizado, sem os itens desligados |
| `ajustes.json` | A lista de itens e o que cada um controla no XML |
| `MontadorIso.psm1` | Funções de leitura, gravação e conferência da ISO (IMAPI2, que já vem no Windows) |
| `autounattend-montador.xml` | O XML da ISO: igual ao oficial, sem o atalho de ativação e sem o papel de parede. **Não editar à mão** |
| `Gerar-XML.ps1` | Gera esse XML a partir de `4-gerador\base\base-gerada.xml`. Com `-Windows 10`, gera o do Windows 10 |
| [`TesteMontador.ps1`](../5-testes/TesteMontador.ps1) | Testa o montador com ISOs de mentira |

**Testar na VM** (Hyper-V, como administrador):

```powershell
..\5-testes\CriarVM-Teste.ps1 -IsoWindows 'C:\caminho\Sharp-Window-26H2.iso' -IsoPronta -Nome 'Teste-ISO'
```

Para conferir os 88 itens dentro da VM, gere a ISO do verificador com `..\5-testes\CriarIsoVerificador.ps1`, coloque-a no DVD da VM e dê dois cliques em `Verificar.cmd`. O `VerificarEdge.cmd`, no mesmo disco, confere só o Edge em detalhes.
