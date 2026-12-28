@echo off
setlocal
cd /d "%~dp0"
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%~dp0Install-Admin-Control.ps1"
if errorlevel 1 (
    echo.
    echo Installer stopped because of an error.
    pause
)
