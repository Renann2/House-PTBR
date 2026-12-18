@echo off
title House - Remover traducao PT-BR
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0arquivos\instalar.ps1" -Desinstalar
echo.
pause
