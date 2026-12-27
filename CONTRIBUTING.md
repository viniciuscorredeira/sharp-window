# Como contribuir

Obrigado pelo interesse. Relatos de problema, sugestões e correções são bem-vindos.

## Relatar um problema

[Abra uma issue](https://github.com/viniciuscorredeira/sharp-window/issues/new/choose) e escolha o modelo. Ajuda muito informar:

- a versão do Sharp Window e a do Windows;
- em que etapa aconteceu;
- o que o verificador mostrou, se o Windows chegou a instalar.

**Antes de colar um log, apague os seus dados.** Os arquivos trazem o nome do computador e o da conta. Eles ficam em:

| Arquivo | O que registra |
|---|---|
| `C:\ProgramData\PosFormatacao\PosInternet.log` | Visual C++, DirectX, Office, DNS e placa de rede |
| `C:\ProgramData\AtualizarEdge\AtualizarEdge.log` | Atualização do Edge (só no Windows 10) |
| `C:\Windows\Setup\Scripts\*.log` | Etapas da instalação |

Falha de segurança **não** vai em issue pública: siga a [política de segurança](SECURITY.md).

## Sugerir um ajuste

Diga qual problema ele resolve e traga uma fonte: documentação da Microsoft, medição ou teste. Veja antes [o que ficou de fora de propósito](FUNCIONALIDADES.md#18--o-que-ficou-de-fora-de-propósito).

Um ajuste entra se tiver efeito comprovado, puder ser desfeito e não depender de um hardware específico.

## Mudar o código

O XML é **gerado por script**. Não edite à mão os arquivos de `1-pendrive/`, `4-gerador/base/` nem o `autounattend-montador.xml`.

1. Leia o `CLAUDE.md` da versão ([Windows 11](windows-11/CLAUDE.md) ou [Windows 10](windows-10/CLAUDE.md)). Ele traz o fluxo completo e as armadilhas conhecidas.
2. Mude o script em `3-fontes/` ou as opções em `4-gerador/build.ps1`.
3. Gere o XML em uma pasta temporária:
   ```powershell
   cd windows-11\4-gerador
   .\build.ps1 -Out $env:TEMP\novo.xml
   ```
4. Compare com `4-gerador/base/base-gerada.xml`. Só pode mudar o que você pretendia, além da identificação da versão do gerador.
5. Atualize os XMLs:
   - **Windows 10:** a saída do build já é o XML oficial.
   - **Windows 11:** o oficial leva também o atalho de ativação. Siga o passo 4 do [CLAUDE.md](windows-11/CLAUDE.md) e rode `6-montador/Gerar-XML.ps1` para atualizar o XML do montador.
6. Acrescente a verificação em `5-testes/Verificar.ps1`.
7. Teste em uma máquina virtual, seguindo o roteiro do [Windows 11](windows-11/2-docs/Roteiro-Teste-Final.md) ou do [Windows 10](windows-10/2-docs/Roteiro-Teste-Final.md). **Nunca teste no seu próprio Windows.**
8. Atualize a documentação: a especificação da versão (item, tamanho, SHA-256 e histórico), o [FUNCIONALIDADES.md](FUNCIONALIDADES.md) e o [CHANGELOG.md](CHANGELOG.md).

### Regras dos arquivos

- Os scripts `*-Extra` e os que vão dentro do XML são **ASCII puro**, sem acentos.
- As quebras de linha não podem mudar: os códigos SHA-256 publicados dependem delas. O `.gitattributes` já cuida disso no Git; confira se o seu editor não as converte.
- Os scripts rodam no **Windows PowerShell 5.1**, que já vem no Windows.
- Não inclua dados pessoais, nomes de computador nem chaves de produto.

## Enviar o pull request

Crie uma branch a partir da `main`, faça uma mudança por pull request e preencha o modelo. Se você não testou em VM, diga isso: não impede o envio, mas a mudança só entra depois do teste.

Ao contribuir, você concorda em publicar o seu código sob a [licença MIT](LICENSE).
