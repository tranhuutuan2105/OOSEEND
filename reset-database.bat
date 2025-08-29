@echo off
echo ========================================
echo Reset Database - QR Code System
echo ========================================
echo.

echo Dang xoa va tao lai database...
echo.

REM Thay doi thong tin ket noi database o day
set DB_HOST=localhost
set DB_PORT=3306
set DB_USER=root
set DB_PASS=

echo Thong tin ket noi:
echo Host: %DB_HOST%
echo Port: %DB_PORT%
echo User: %DB_USER%
echo.

echo Buoc 1: Xoa database cu (neu co)...
mysql -h %DB_HOST% -P %DB_PORT% -u %DB_USER% -p%DB_PASS% -e "DROP DATABASE IF EXISTS qr_attendance;"

if %ERRORLEVEL% EQU 0 (
    echo ✅ Xoa database thanh cong!
) else (
    echo ❌ Loi khi xoa database!
    pause
    exit /b 1
)

echo.
echo Buoc 2: Tao database moi...
mysql -h %DB_HOST% -P %DB_PORT% -u %DB_USER% -p%DB_PASS% < src\main\resources\database.sql

if %ERRORLEVEL% EQU 0 (
    echo.
    echo ========================================
    echo Reset database thanh cong!
    echo ========================================
    echo.
    echo Database da duoc tao moi voi:
    echo - Truong max_students (mac dinh 100 sinh vien)
    echo - Trang thai FULL thay vi USED
    echo.
    echo Bay gio moi ma QR co the duoc quet boi toi da 100 sinh vien!
    echo.
) else (
    echo.
    echo ========================================
    echo Reset database that bai!
    echo ========================================
    echo.
    echo Vui long kiem tra:
    echo 1. MySQL server co dang chay khong?
    echo 2. Thong tin ket noi database co dung khong?
    echo 3. User co quyen tao/xoa database khong?
    echo.
)

pause
