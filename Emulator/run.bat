@echo off
setlocal
cd /d "%~dp0"

where cargo >nul 2>nul
if errorlevel 1 (
    echo Rust and Cargo were not found in PATH.
    pause
    exit /b 1
)

if not exist ".env" (
    echo Emulator\.env is missing. Run setup.bat and configure the database first.
    pause
    exit /b 1
)

cargo run --release
if errorlevel 1 (
    echo.
    echo Emulator stopped with an error.
    pause
    exit /b 1
)
