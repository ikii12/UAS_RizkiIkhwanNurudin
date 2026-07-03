@echo off
title Ikhwan Gadget Solution - Build dan Install APK
color 0B
cls

echo ================================================
echo   IKHWAN GADGET SOLUTION - BUILD ^& INSTALL APK
echo   Script ini akan:
echo   1. Deteksi IP otomatis
echo   2. Update kode Flutter
echo   3. Build APK Release
echo   4. Install ke HP (USB harus tersambung)
echo ================================================
echo.

REM ---- STEP 1: Deteksi IP ----
echo [STEP 1/4] Mendeteksi IP Address...

set CURRENT_IP=
for /f "tokens=2 delims=:" %%a in ('ipconfig ^| findstr "IPv4" ^| findstr /v "127.0.0.1" ^| findstr /v "169.254"') do (
    set IP_RAW=%%a
    goto :found_ip
)
:found_ip
set CURRENT_IP=%IP_RAW: =%

if "%CURRENT_IP%"=="" (
    echo [ERROR] Tidak bisa mendeteksi IP. Pastikan terhubung ke WiFi.
    pause
    exit /b 1
)

echo [OK] IP Address ditemukan: %CURRENT_IP%
echo.

REM ---- STEP 2: Update api_service.dart ----
echo [STEP 2/4] Mengupdate IP di api_service.dart...

set API_FILE=%~dp0frontend\lib\services\api_service.dart
set TEMP_FILE=%TEMP%\api_service_temp.dart

REM Tulis ulang file dengan IP baru
(
for /f "delims=" %%i in (%API_FILE%) do (
    set "line=%%i"
    setlocal enabledelayedexpansion
    set "newline=!line!"
    REM Ganti baris yang mengandung baseUrl
    echo !newline! | findstr /c:"const String baseUrl" >nul 2>&1
    if !errorlevel!==0 (
        echo const String baseUrl = 'http://%CURRENT_IP%:3000/servis';
    ) else (
        echo !newline!
    )
    endlocal
)
) > "%TEMP_FILE%"

copy /y "%TEMP_FILE%" "%API_FILE%" >nul
echo [OK] baseUrl diupdate ke: http://%CURRENT_IP%:3000/servis
echo.

REM ---- STEP 3: Build APK ----
echo [STEP 3/4] Building APK Release (harap tunggu 5-10 menit)...
echo.

cd /d "%~dp0frontend"
call flutter build apk --release

if %errorlevel% neq 0 (
    echo.
    echo [ERROR] Build gagal! Periksa error di atas.
    pause
    exit /b 1
)

echo.
echo [OK] Build APK berhasil!
echo.

REM ---- STEP 4: Install ke HP ----
echo [STEP 4/4] Menginstall APK ke HP...
echo [INFO] Pastikan:
echo        - HP tersambung via USB
echo        - USB Debugging sudah aktif di HP
echo        - Izinkan instalasi dari komputer ini (jika ada popup di HP)
echo.

call flutter install --release

if %errorlevel% neq 0 (
    echo.
    echo [WARN] Install otomatis gagal. Install manual:
    echo        APK ada di: %~dp0frontend\build\app\outputs\flutter-apk\app-release.apk
    echo        Copy file tersebut ke HP dan install manual.
    echo.
) else (
    echo.
    echo [OK] APK berhasil diinstall di HP!
)

echo.
echo ================================================
echo   SELESAI! Langkah selanjutnya:
echo   1. Cabut USB dari HP
echo   2. Jalankan start_server.bat
echo   3. Pastikan HP dan laptop 1 WiFi
echo   4. Buka app di HP dan test!
echo ================================================
echo.
pause
