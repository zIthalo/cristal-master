@echo off
cd /d "%~dp0"
rem Remove a marca de "arquivo baixado da Internet" dos scripts (evita o Aviso de seguranca do PowerShell).
powershell -NoProfile -Command "Unblock-File -Path '%~dp0iniciar.ps1','%~dp0docs\*.ps1','%~dp0mock\*.ps1','%~dp0mvnw.cmd' -ErrorAction SilentlyContinue" >nul 2>&1
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0iniciar.ps1" %*
pause
