@echo off
setlocal
cd /d "%~dp0"

if exist "E:\PHP\v8.5.13\php.exe" set "PATH=E:\PHP\v8.5.13;%PATH%"

where php >nul 2>nul
if errorlevel 1 (
    echo PHP was not found in PATH.
    echo Add your PHP 8.5 folder to PATH and retry.
    pause
    exit /b 1
)

where composer >nul 2>nul
if errorlevel 1 (
    echo Composer was not found in PATH.
    pause
    exit /b 1
)

if not exist ".env" (
    copy ".env.example" ".env" >nul
    echo Created .env from .env.example.
) else (
    echo Existing .env found. It was left unchanged.
)

composer install
if errorlevel 1 (
    echo Composer install failed.
    pause
    exit /b 1
)

php artisan key:generate
if errorlevel 1 (
    echo Key generation failed. Check your PHP and Composer setup.
    pause
    exit /b 1
)

echo.
echo Dependencies are installed.
echo Edit .env with your MySQL database details, then run migrate.bat.
pause
