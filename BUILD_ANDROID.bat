@echo off
REM ============================================
REM OnNice User App - Android Build Script (Windows)
REM ============================================

setlocal enabledelayedexpansion

:menu
cls
echo.
echo ╔════════════════════════════════════════════════╗
echo ║  OnNice User App - Android Build Menu          ║
echo ╚════════════════════════════════════════════════╝
echo.
echo 1) Kiem tra cai dat (flutter doctor)
echo 2) Cai dat dependencies (flutter pub get)
echo 3) Build APK Debug
echo 4) Build APK Release
echo 5) Build App Bundle (AAB)
echo 6) Clean build
echo 7) Chay app tren thiet bi
echo 8) Cai APK len thiet bi
echo 9) Xem logs
echo 0) Thoat
echo.
set /p choice="Chon tuy chon (0-9): "

if "%choice%"=="1" goto check_flutter
if "%choice%"=="2" goto install_deps
if "%choice%"=="3" goto build_debug
if "%choice%"=="4" goto build_release
if "%choice%"=="5" goto build_aab
if "%choice%"=="6" goto clean_build
if "%choice%"=="7" goto run_app
if "%choice%"=="8" goto install_apk
if "%choice%"=="9" goto view_logs
if "%choice%"=="0" goto end
goto menu

:check_flutter
cls
echo.
echo Kiem tra cai dat Flutter...
echo.
flutter doctor -v
pause
goto menu

:install_deps
cls
echo.
echo Cai dat dependencies...
echo.
call flutter pub get
if %errorlevel% equ 0 (
    echo.
    echo [OK] Dependencies da duoc cai dat!
) else (
    echo.
    echo [ERROR] That bai khi cai dat dependencies!
)
pause
goto menu

:build_debug
cls
echo.
echo Build APK Debug...
echo.
call flutter build apk
if %errorlevel% equ 0 (
    echo.
    echo [OK] Build thanh cong!
    echo APK: build\app\outputs\flutter-apk\app-debug.apk
) else (
    echo.
    echo [ERROR] Build that bai!
)
pause
goto menu

:build_release
cls
echo.
echo Build APK Release...
echo.
if not exist "android\key.properties" (
    echo.
    echo [WARNING] File android\key.properties khong tim thay!
    echo.
    echo Vui long tao signing key truoc:
    echo.
    echo keytool -genkey -v -keystore %%userprofile%%\key.jks ^
    echo   -keyalg RSA -keysize 2048 -validity 10950 ^
    echo   -alias onice_user_key
    echo.
    echo Sau do tao android\key.properties voi noi dung:
    echo.
    echo storePassword=^<password^>
    echo keyPassword=^<password^>
    echo keyAlias=onice_user_key
    echo storeFile=C:\path\to\key.jks
    echo.
) else (
    call flutter build apk --release
    if !errorlevel! equ 0 (
        echo.
        echo [OK] Build thanh cong!
        echo APK: build\app\outputs\flutter-apk\app-release.apk
    ) else (
        echo.
        echo [ERROR] Build that bai!
    )
)
pause
goto menu

:build_aab
cls
echo.
echo Build App Bundle (AAB)...
echo.
if not exist "android\key.properties" (
    echo.
    echo [WARNING] File android\key.properties khong tim thay!
    echo Vui long tao signing key truoc (xem build_release)
    echo.
) else (
    call flutter build appbundle --release
    if !errorlevel! equ 0 (
        echo.
        echo [OK] Build thanh cong!
        echo AAB: build\app\outputs\bundle\release\app-release.aab
    ) else (
        echo.
        echo [ERROR] Build that bai!
    )
)
pause
goto menu

:clean_build
cls
echo.
echo Clean build...
echo.
call flutter clean
cd android
call gradlew.bat clean
cd ..
call flutter pub get
echo.
echo [OK] Clean hoan tat!
pause
goto menu

:run_app
cls
echo.
echo Chay app tren thiet bi...
echo.
call flutter devices
echo.
call flutter run
pause
goto menu

:install_apk
cls
echo.
echo Cai APK...
echo.
echo 1) Cai APK Debug
echo 2) Cai APK Release
echo.
set /p apk_choice="Chon (1-2): "

if "%apk_choice%"=="1" (
    set "APK_PATH=build\app\outputs\flutter-apk\app-debug.apk"
) else if "%apk_choice%"=="2" (
    set "APK_PATH=build\app\outputs\flutter-apk\app-release.apk"
) else (
    echo [ERROR] Lua chon khong hop le!
    pause
    goto menu
)

if exist "!APK_PATH!" (
    call adb install -r "!APK_PATH!"
    echo.
    echo [OK] Cai dat hoan tat!
) else (
    echo [ERROR] File APK khong tim thay: !APK_PATH!
)
pause
goto menu

:view_logs
cls
echo.
echo Xem logs...
echo Nhan Ctrl+C de thoat
echo.
call flutter logs
goto menu

:end
exit /b
