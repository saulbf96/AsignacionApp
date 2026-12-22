@echo off
rem Instalador de Asignación Inbursa (versión ligera, sin .NET incluido).
rem Se usa un .cmd en lugar de un .exe porque Smart App Control bloquea instaladores .exe sin firma digital.
chcp 65001 >nul
title Instalar Asignación Inbursa
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0archivos\Instalar.ps1"
echo.
pause
