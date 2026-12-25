@echo off
setlocal
cd /d "%~dp0"

where cargo >nul 2>nul
if errorlevel 1 (
    echo Rust and Cargo were not found in PATH.
    echo Install the stable Rust toolchain from https://rustup.rs/
    pause
    exit /b 1
)

if not exist ".env" (
    copy ".env.example" ".env" >nul
    echo Created Emulator\.env. Edit DATABASE_URL and server settings before running.
)

echo Checking Rust dependencies...
cargo check
if errorlevel 1 (
    echo.
    echo Setup check failed. Review the Cargo output above.
    pause
    exit /b 1
)

echo.
echo Saerune Rust emulator dependencies are ready.
pause
