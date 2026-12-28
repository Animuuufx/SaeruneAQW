@echo off
setlocal EnableExtensions
title Saerune - Install MySQL Connector

cd /d "%~dp0"
set "LIB=%~dp0lib"
set "MYSQL_TMP=%TEMP%\saerune-mysql-connector-%RANDOM%.jar"
set "PROTOBUF_TMP=%TEMP%\saerune-protobuf-%RANDOM%.jar"

echo.
echo Saerune Java database driver installer
echo --------------------------------------
echo This downloads Connector/J 26.10.0 and its Protocol Buffers runtime.
echo It does not connect to, modify, or delete your MySQL database.
echo The old Connector/J 5.1.36 JAR will be kept as a disabled backup.
echo.

if not exist "%LIB%" (
    echo ERROR: Emulator Server lib folder was not found:
    echo %LIB%
    pause
    exit /b 1
)

where curl.exe >nul 2>nul
if errorlevel 1 (
    echo ERROR: curl.exe was not found. Windows 10/11 normally includes curl.
    pause
    exit /b 1
)

echo Downloading MySQL Connector/J 26.10.0...
curl.exe --fail --location --retry 3 --silent --show-error ^
    --output "%MYSQL_TMP%" ^
    "https://repo.maven.apache.org/maven2/com/mysql/mysql-connector-j/26.10.0/mysql-connector-j-26.10.0.jar"
if errorlevel 1 (
    echo ERROR: MySQL Connector/J download failed.
    goto :failed
)

echo Downloading Protocol Buffers 4.36.1...
curl.exe --fail --location --retry 3 --silent --show-error ^
    --output "%PROTOBUF_TMP%" ^
    "https://repo.maven.apache.org/maven2/com/google/protobuf/protobuf-java/4.36.1/protobuf-java-4.36.1.jar"
if errorlevel 1 (
    echo ERROR: Protocol Buffers download failed.
    goto :failed
)

for %%F in ("%MYSQL_TMP%") do if %%~zF LSS 100000 (
    echo ERROR: Connector/J download looks incomplete.
    goto :failed
)
for %%F in ("%PROTOBUF_TMP%") do if %%~zF LSS 100000 (
    echo ERROR: Protocol Buffers download looks incomplete.
    goto :failed
)

if exist "%LIB%\mysql-connector-java-5.1.36.jar" (
    if not exist "%LIB%\mysql-connector-java-5.1.36.jar.disabled" (
        echo Keeping a backup of the old Connector/J 5.1.36...
        ren "%LIB%\mysql-connector-java-5.1.36.jar" "mysql-connector-java-5.1.36.jar.disabled"
        if errorlevel 1 (
            echo ERROR: Could not back up the old driver. No new files were installed.
            goto :failed
        )
    )
)

echo Installing the updated JDBC driver...
move /Y "%MYSQL_TMP%" "%LIB%\mysql-connector-j-26.10.0.jar" >nul
if errorlevel 1 (
    echo ERROR: Could not install Connector/J.
    goto :failed
)

move /Y "%PROTOBUF_TMP%" "%LIB%\protobuf-java-4.36.1.jar" >nul
if errorlevel 1 (
    echo ERROR: Could not install Protocol Buffers.
    echo Connector/J was installed, but its runtime dependency is missing.
    pause
    exit /b 1
)

echo.
echo SUCCESS: Updated MySQL JDBC driver installed.
echo.
echo You can now launch the emulator with start.bat.
echo Confirm Emulator\Server\conf\aqworld.conf still has the correct:
echo   database.host
echo   database.port
echo   database.name
echo   database.user
echo   database.pass
echo.
pause
exit /b 0

:failed
if exist "%MYSQL_TMP%" del "%MYSQL_TMP%" >nul 2>nul
if exist "%PROTOBUF_TMP%" del "%PROTOBUF_TMP%" >nul 2>nul
echo.
echo The installer stopped. Your database was not touched.
pause
exit /b 1
