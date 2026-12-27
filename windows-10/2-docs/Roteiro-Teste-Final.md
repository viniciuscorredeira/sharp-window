# Roteiro de teste em VM: Windows 10 Pro 22H2

Testa o XML em uma máquina virtual do Hyper-V antes de formatar o PC de verdade.

[← Página do Windows 10](../README.md) · [Guia de formatação](Guia-Formatacao.md) · [Especificação](Especificacao-Funcional.md)

## Preparação (uma vez)

- Hyper-V ligado no PC (PowerShell como Administrador: `Enable-WindowsOptionalFeature -Online -FeatureName Microsoft-Hyper-V-All -All` e reiniciar).
- [ISO do Windows 10](https://www.microsoft.com/software-download/windows10) em inglês (Estados Unidos), pela Media Creation Tool.
- 8 GB de RAM livres e uns 40 GB de disco.
- ISO do verificador, com o `Verificar.ps1` (88 verificações) e o `VerificarEdge.ps1`. Para criar, rode na pasta do repositório:

  ```powershell
  Set-ExecutionPolicy -Scope Process Bypass -Force
  $tmp = New-Item -ItemType Directory "$env:TEMP\verificar-w10"
  Copy-Item .\windows-10\5-testes\Verificar.ps1, .\windows-11\5-testes\VerificarEdge.ps1 $tmp
  New-Item -ItemType Directory .\bancada\windows-10 -Force | Out-Null
  Import-Module .\windows-11\6-montador\MontadorIso.psm1
  New-IsoWindows -Origem $tmp.FullName -Destino "$PWD\bancada\windows-10\verificar.iso" -Rotulo VERIFICAR
  Remove-Item $tmp -Recurse
  ```

## Fase 0: criar a VM

Todos os comandos no **seu PC**, no PowerShell **como Administrador** e na pasta do repositório.

Se já existir uma VM de teste, apague. **Isso é definitivo:**

```powershell
Stop-VM -Name Teste-W10 -TurnOff -Force -ErrorAction SilentlyContinue; Remove-VM -Name Teste-W10 -Force -ErrorAction SilentlyContinue; Remove-Item 'C:\Users\Public\Documents\Hyper-V\Teste-W10' -Recurse -Force -ErrorAction SilentlyContinue
```

Crie a VM:

```powershell
powershell.exe -ExecutionPolicy Bypass -File .\windows-10\5-testes\CriarVM-Teste.ps1 -IsoWindows "$env:USERPROFILE\Downloads\Windows10.iso" -Nome Teste-W10
```

Troque o caminho pelo da sua ISO. O nome `Teste-W10` evita conflito com a VM do Windows 11 (`Teste-XML`). Se o Hyper-V der "object was not found" ou "The file exists", sobrou registro ou disco de uma VM apagada: reinicie o PC e apague a pasta dela em `C:\Users\Public\Documents\Hyper-V`.

## Fase 1: instalação (sem internet)

1. Ligue a VM e aperte uma tecla em "Press any key to boot from CD".
2. Escolha o disco, digite o nome do PC e crie a conta (senha em branco). Se aparecer a tela de rede: "I don't have internet" → "Continue with limited setup".
3. Espere a área de trabalho. Confira de olho: papel de parede, barra só com Explorador e Edge (sem pesquisa, clima, Cortana), Iniciar sem blocos, atalhos "Ativar o Windows + Office" e "Instalar Fluent New Tab", painel de progresso aberto.

## Fase 2: verificador sem internet

No seu PC, troque o DVD do XML pela ISO do verificador:

```powershell
Get-VMDvdDrive -VMName Teste-W10 | Where-Object { $_.Path -like '*autounattend.iso' } | Set-VMDvdDrive -Path (Resolve-Path .\bancada\windows-10\verificar.iso).Path
```

Dentro da VM, no PowerShell **como Administrador**:

```powershell
powershell.exe -ExecutionPolicy Bypass -File "$((Get-Volume -FileSystemLabel VERIFICAR).DriveLetter):\Verificar.ps1"
```

**Esperado:** 87 de 88 OK; só falha "DNS do Google IPv4 + IPv6" (só é configurado depois da internet).

A área de transferência não funciona na sessão básica do Hyper-V: use Clipboard → Type clipboard text para digitar comandos, e tire print (Win+Shift+S) do resultado.

## Fase 3: internet e rotina pós-internet

No seu PC:

```powershell
Connect-VMNetworkAdapter -VMName Teste-W10 -SwitchName 'Default Switch'
```

O painel instala Visual C++, DirectX e Office. Em paralelo, o Edge é atualizado; o andamento fica em `C:\ProgramData\AtualizarEdge\AtualizarEdge.log`. Quando terminar, aperte **[R]** para reiniciar. Não clique no atalho "Ativar".

## Fase 4: verificador final

Rode o verificador de novo, como na fase 2.

**Esperado:** 87 de 88 OK; só falha "Tarefa PosFormatacao registrada". Isso é bom: a rotina terminou e apagou a própria tarefa.

**Edge:** abra o Edge uma vez, espere um minuto e rode o `VerificarEdge.ps1` do mesmo disco. **Esperado:** 90 de 90 OK, com o uBlock Origin Lite ligado em `edge://extensions`.

Extras (opcionais):
- Atalho "Instalar Português (Brasil)": deve instalar o pacote sem trocar o idioma.
- Limpeza diária: `Start-ScheduledTask LimpezaTemporarios; Start-Sleep 10; Get-Content C:\ProgramData\LimpezaTemp\Limpeza.log` deve gravar uma linha nova.

## Limpeza depois do teste

```powershell
Stop-VM -Name Teste-W10 -TurnOff -Force; Remove-VM -Name Teste-W10 -Force; Remove-Item 'C:\Users\Public\Documents\Hyper-V\Teste-W10' -Recurse -Force
```
