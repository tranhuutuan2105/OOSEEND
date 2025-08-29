@echo off
echo ========================================
echo    QR Attendance System - Build & Deploy
echo ========================================
echo.

echo Building project with Maven...
call mvn clean package

if %errorlevel% neq 0 (
    echo.
    echo ERROR: Build failed! Please check Maven configuration.
    pause
    exit /b 1
)

echo.
echo Build completed successfully!
echo.

echo Copying WAR file to Tomcat webapps...
if exist "C:\apache-tomcat-9.0.107\webapps\springmvc-qrcode.war" (
    del "C:\apache-tomcat-9.0.107\webapps\springmvc-qrcode.war"
)
if exist "C:\apache-tomcat-9.0.107\webapps\springmvc-qrcode" (
    rmdir /s /q "C:\apache-tomcat-9.0.107\webapps\springmvc-qrcode"
)

copy "target\springmvc-qrcode-0.0.1-SNAPSHOT.war" "C:\apache-tomcat-9.0.107\webapps\springmvc-qrcode.war"

if %errorlevel% equ 0 (
    echo.
    echo ========================================
    echo    Deployment completed successfully!
    echo ========================================
    echo.
    echo Application deployed to:
    echo http://localhost:8080/springmvc-qrcode/
    echo.
    echo Please start Tomcat server if not already running.
    echo.
) else (
    echo.
    echo ERROR: Deployment failed!
    echo Please check Tomcat installation path.
    echo.
)

pause
