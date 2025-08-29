@echo off
echo ========================================
echo    QR Attendance System - Database Setup
echo ========================================
echo.

echo Checking MySQL connection...
mysql -u root -p -e "SELECT 1;" >nul 2>&1
if %errorlevel% neq 0 (
    echo ERROR: Cannot connect to MySQL. Please make sure:
    echo 1. MySQL is installed and running
    echo 2. MySQL root password is set correctly
    echo 3. MySQL is in your PATH
    echo.
    pause
    exit /b 1
)

echo MySQL connection OK!
echo.

echo Creating database and tables...
mysql -u root -p < src\main\resources\database.sql

if %errorlevel% equ 0 (
    echo.
    echo ========================================
    echo    Database setup completed successfully!
    echo ========================================
    echo.
    echo Database: qr_attendance
    echo Tables created:
    echo - attendance_sessions
    echo - qr_code_slots  
    echo - students
    echo - attendance_records
    echo.
    echo Sample data inserted:
    echo - 5 students
    echo - 2 attendance sessions
    echo - 8 QR code slots
    echo.
) else (
    echo.
    echo ERROR: Database setup failed!
    echo Please check MySQL connection and try again.
    echo.
)

pause
