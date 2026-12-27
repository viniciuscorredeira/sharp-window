@echo off
rem Clique duplo: escolhe a ISO oficial e gera a ISO do Windows Clean.
powershell.exe -NoProfile -ExecutionPolicy Bypass -STA -File "%~dp0Montar-ISO.ps1" %*
set ERRO=%ERRORLEVEL%
echo.
pause
exit /b %ERRO%
