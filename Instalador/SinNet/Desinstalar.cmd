@echo off
rem Desinstala Asignación Inbursa: quita accesos directos, el registro en "Aplicaciones instaladas" y la carpeta de la app.
chcp 65001 >nul
title Desinstalar Asignación Inbursa
tasklist /fi "imagename eq AsignacionApp.exe" | find /i "AsignacionApp.exe" >nul
if not errorlevel 1 (
    echo.
    echo   Asignación Inbursa está abierta. Ciérrela y vuelva a intentar.
    echo.
    pause
    exit /b 1
)
choice /c SN /n /m "¿Desea desinstalar Asignación Inbursa? (S/N): "
if errorlevel 2 exit /b 0
for /f "usebackq delims=" %%D in (`powershell -NoProfile -Command "[Environment]::GetFolderPath('Desktop')"`) do del /q "%%D\Asignación Inbursa.lnk" 2>nul
del /q "%APPDATA%\Microsoft\Windows\Start Menu\Programs\Asignación Inbursa.lnk" 2>nul
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Uninstall\AsignacionApp" /f >nul 2>nul
echo   Asignación Inbursa se desinstaló.
cd /d "%TEMP%"
rem Borra la carpeta de la app (incluido este archivo) al terminar
(goto) 2>nul & rd /s /q "%~dp0"
