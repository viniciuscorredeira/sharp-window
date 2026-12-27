# Política de segurança

## Versões com correção

Só a [versão mais recente](https://github.com/viniciuscorredeira/sharp-window/releases/latest) recebe correções.

## Relatar uma falha

**Não abra uma issue pública.** Use o [relato privado do GitHub](https://github.com/viniciuscorredeira/sharp-window/security/advisories/new), que só os mantenedores veem. Conte:

- a versão do Sharp Window e a do Windows;
- o arquivo ou o ajuste envolvido;
- como reproduzir e o que alguém conseguiria fazer com a falha.

Não há prazo garantido de resposta.

## O que conta como falha

- Um script do projeto que permita a outro usuário ou programa ganhar privilégios.
- Um download feito sem a conferência que a documentação promete.
- Um pacote publicado diferente do que está no repositório.

## O que já é conhecido

Estas são escolhas do projeto, explicadas nos [avisos](README.md#avisos-importantes):

- a Integridade da Memória e o Credential Guard ficam desligados;
- a conta criada é administradora, e a senha é opcional;
- o atalho "Ativar o Windows + Office" executa um script de terceiros, só depois da confirmação;
- o Windows 10 não recebe mais correções da Microsoft.

Falhas do próprio Windows, do Edge ou do Office devem ser relatadas à [Microsoft](https://msrc.microsoft.com/).

## Conferir se o arquivo é o original

Cada versão publica o SHA-256 do `SharpWindow.exe` e do `autounattend.xml`. Compare com o do seu arquivo:

```powershell
Get-FileHash .\SharpWindow.exe
Get-FileHash E:\autounattend.xml
```

O aplicativo ainda não tem assinatura digital. Se preferir, [compile você mesmo](montador/README.md#compilar-e-testar): o compilador já vem no Windows.
