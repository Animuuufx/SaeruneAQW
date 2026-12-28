@echo off
title Suck MElator

if not exist "lib\mysql-connector-j-26.10.0.jar" (
    echo MySQL Connector/J 26.10.0 is not installed.
    echo Run install-mysql-connector.bat first.
    pause
    exit /b 1
)

if not exist "lib\protobuf-java-4.36.1.jar" (
    echo Protocol Buffers 4.36.1 is missing.
    echo Run install-mysql-connector.bat first.
    pause
    exit /b 1
)

"..\jre\bin\java.exe" -server ^
-Xms512m -Xmx2g ^
-XX:+UseG1GC ^
-XX:MaxGCPauseMillis=200 ^
-XX:+ParallelRefProcEnabled ^
-XX:+UnlockExperimentalVMOptions ^
-XX:+DisableExplicitGC ^
-cp ".;sfsExtensions;lib/jdbc-helper-0.3.1.jar;lib/commons-math3-3.2.jar;lib/HikariCP-java7-2.4.13.jar;lib/activation.jar;lib/commons-beanutils.jar;lib/commons-collections-3.2.jar;lib/commons-dbcp-1.2.1.jar;lib/commons-lang-2.3.jar;lib/commons-logging-1.1.jar;lib/commons-pool-1.2.jar;lib/concurrent.jar;lib/ezmorph-1.0.3.jar;lib/h2.jar;lib/js.jar;lib/json-lib-2.1-jdk15.jar;lib/json.jar;lib/jsr173_1.0_api.jar;lib/jysfs.jar;lib/jython.jar;lib/nanoxml-2.2.1.jar;lib/wrapper.jar;lib/xbean.jar;lib/javamail/imap.jar;lib/javamail/mailapi.jar;lib/javamail/pop3.jar;lib/javamail/smtp.jar;lib/jetty/jetty.jar;lib/jetty/jetty-util.jar;lib/jetty/jstl.jar;lib/jetty/multipartrequest.jar;lib/jetty/servlet-api.jar;lib/jetty/standard.jar;lib/jsp-2.1/commons-el-1.0.jar;lib/jsp-2.1/core-3.1.0.jar;lib/jsp-2.1/jsp-2.1.jar;lib/jsp-2.1/jsp-api-2.1.jar;lib/jsp-2.1/jstl.jar;lib/jsp-2.1/standard.jar;lib/lsc.jar;lib/commons-io-1.4.jar;lib/commons-lang3-3.3.2.jar;lib/mysql-connector-j-26.10.0.jar;lib/protobuf-java-4.36.1.jar;lib/guava-18.0.jar" ^
-Dfile.encoding=UTF-8 ^
-Djava.util.logging.config.file=logging.properties ^
-Dgui=true ^
it.gotoandplay.smartfoxserver.SmartFoxServer

if /I not "%SAERUNE_CONTROL_PANEL%"=="1" pause