@echo off
set DIR=%~dp0
set JAVA_CMD=java
set CLASSPATH=%DIR%\gradle\wrapper\gradle-wrapper.jar

"%JAVA_CMD%" -classpath "%CLASSPATH%" org.gradle.wrapper.GradleWrapperMain %*
