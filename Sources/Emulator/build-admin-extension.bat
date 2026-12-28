@echo off
setlocal

for %%I in ("%~dp0..\..") do set "REPO_ROOT=%%~fI"
set "SOURCE_DIR=%REPO_ROOT%\Sources\Emulator\src"
set "SERVER_DIR=%REPO_ROOT%\Emulator\Server"
set "OUTPUT_DIR=%SERVER_DIR%\javaExtensions"

where javac.exe >nul 2>&1
if errorlevel 1 (
    echo.
    echo ERROR: javac.exe was not found.
    echo Install a Java JDK 8 or newer and add its bin folder to PATH.
    echo The bundled Emulator\jre is a runtime and does not include javac.
    echo.
    pause
    exit /b 1
)

if not exist "%SERVER_DIR%\lib\jysfs.jar" (
    echo ERROR: SmartFoxServer library not found at:
    echo %SERVER_DIR%\lib\jysfs.jar
    pause
    exit /b 1
)

if not exist "%OUTPUT_DIR%" mkdir "%OUTPUT_DIR%"
set "CLASSPATH=%OUTPUT_DIR%;%SERVER_DIR%\lib\*;%REPO_ROOT%\Sources\Emulator\lib\*"

echo Building Saerune admin-control extension classes...
javac.exe -encoding UTF-8 -source 1.8 -target 1.8 -cp "%CLASSPATH%" -d "%OUTPUT_DIR%" "%SOURCE_DIR%\aqworlds\Suck_MElator.java" "%SOURCE_DIR%\aqworlds\admin\AdminControlServer.java"
if errorlevel 1 (
    echo.
    echo BUILD FAILED. Review the compiler output above.
    pause
    exit /b 1
)

echo.
echo Build completed. Updated classes are in:
echo %OUTPUT_DIR%
echo.
pause
exit /b 0
