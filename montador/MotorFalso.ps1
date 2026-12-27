# MotorFalso.ps1 - imita o Motor.ps1 para testar as telas em segundos, sem ISO de verdade. NAO vai no aplicativo publicado.
# A resposta depende do nome do arquivo escolhido (pode ser um .iso vazio): certa.iso, versao.iso, trocada.iso (do outro Windows), idioma.iso, modificada.iso,
# assinatura.iso, outra.iso, semPro.iso, 32bits.iso, corrompida.iso; e na montagem: falha.iso, espaco.iso, lenta.iso (qualquer outro nome: da certo).
[Console]::OutputEncoding = New-Object Text.UTF8Encoding($false)
$S = Split-Path -Parent $MyInvocation.MyCommand.Path
function Say($t) { [Console]::Out.WriteLine($t); [Console]::Out.Flush() }
$p = [IO.File]::ReadAllText((Join-Path $S 'pedido.json')) | ConvertFrom-Json
$n = [IO.Path]::GetFileNameWithoutExtension($p.iso)
$dez = $p.windows -eq '10'; $alvo = if ($dez) { 'o Windows 10 22H2 e a 19045' } else { 'o Windows 11 26H2 e a 26300' }
$recusas = @{
  versao = "Esta ISO se identifica como build $(if ($dez) { '19041.1288' } else { '26200.1' }), e $alvo. Para usar mesmo assim, por sua conta: -AceitarOutraVersao"
  trocada = "Esta ISO se identifica como build $(if ($dez) { '26300.10251' } else { '19041.3803' }), e $alvo. Para usar mesmo assim, por sua conta: -AceitarOutraVersao"
  idioma = 'A ISO esta em pt-BR. O Sharp Window usa a versao English (United States); o formato e o teclado brasileiros ja vem configurados.'
  modificada = 'Esta ISO ja foi modificada (contem autounattend.xml). Use a ISO oficial da Microsoft.'
  assinatura = 'O arquivo setup.exe nao tem uma assinatura valida da Microsoft. Use a ISO oficial.'
  outra = 'Nao parece uma ISO de instalacao do Windows (falta boot\etfsboot.com).'
  semPro = 'A ISO nao tem a edicao Pro, usada pelo Sharp Window.'
  '32bits' = 'A ISO precisa ser de 64 bits (x64).'
  corrompida = 'The disc image file is corrupted.'
}
if ($p.acao -eq 'conferir') {
  Start-Sleep -Milliseconds 900
  if ($recusas[$n]) { Say "#ERRO $($recusas[$n])"; exit 1 }
  Say "#INFO Windows $($p.windows) Pro, build $(if ($dez) { '19041.3803' } else { '26300.10251' }), idioma en-US"; Say '#OK'; exit
}
$ms = if ($n -eq 'lenta') { 400 } else { 40 }
foreach ($e in 1..5) { foreach ($k in 0..10) {
  if (Test-Path (Join-Path $S 'cancelar')) { Say '#ERRO Montagem cancelada.'; exit 1 }
  if ($e -eq 1 -and $n -eq 'espaco') { Say '#ERRO Falta espaco em C:\: sao necessarios 8,1 GB livres.'; exit 1 }
  if ($e -eq 4 -and $k -eq 6 -and $n -eq 'falha') { Say '#ERRO The process cannot access the file because it is being used by another process.'; exit 1 }
  Say "#P $e $($k * 10)"; Start-Sleep -Milliseconds $ms
} }
Say '#OK'
