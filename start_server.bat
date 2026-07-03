@echo off
title Ikhwan Gadget Solution - Backend Server
color 0A
cls

echo ================================================
echo   IKHWAN GADGET SOLUTION - SERVICE MANAGER
echo   Backend Server Node.js
echo ================================================
echo.

REM Deteksi IP Address otomatis
echo [INFO] Mendeteksi IP Address...
for /f "tokens=2 delims=:" %%a in ('ipconfig ^| findstr "IPv4" ^| findstr /v "127.0.0.1" ^| findstr /v "169.254"') do (
    set IP_RAW=%%a
    goto :found_ip
)
:found_ip
set CURRENT_IP=%IP_RAW: =%

echo.
echo [OK] IP Address komputer ini: %CURRENT_IP%
echo [OK] Backend URL: http://%CURRENT_IP%:3000
echo.
echo ================================================
echo   PASTIKAN HP terhubung ke WiFi yang SAMA!
echo   Buka browser HP, ketik:
echo   http://%CURRENT_IP%:3000/servis
echo ================================================
echo.
echo [INFO] Menjalankan server...
echo [INFO] Tekan Ctrl+C untuk menghentikan server
echo.

cd /d "%~dp0backend"
node server.js

pause
