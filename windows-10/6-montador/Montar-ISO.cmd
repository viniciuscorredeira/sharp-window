@echo off
rem Clique duplo: escolhe a ISO oficial do Windows 10 22H2 e gera a ISO do Sharp Window. Usa o montador do Windows 11.
powershell.exe -NoProfile -ExecutionPolicy Bypass -STA -File "%~dp0..\..\windows-11\6-montador\Montar-ISO.ps1" -Windows 10 %*
set ERRO=%ERRORLEVEL%
echo.
pause
exit /b %ERRO%
