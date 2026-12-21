@echo off
setlocal
cd /d "%~dp0"

if exist "E:\PHP\v8.5.13\php.exe" set "PATH=E:\PHP\v8.5.13;%PATH%"

if not exist ".env" (
    echo .env does not exist. Run setup.bat first.
    pause
    exit /b 1
)

php artisan migrate
if errorlevel 1 (
    echo Migration failed. Check that the database exists and .env is correct.
    pause
    exit /b 1
)

php artisan db:seed
if errorlevel 1 (
    echo Migrations completed, but seeding failed.
    pause
    exit /b 1
)

echo.
echo Saerune database tables and initial game settings are ready.
pause
