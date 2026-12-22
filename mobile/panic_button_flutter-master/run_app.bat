@echo off
setlocal
set "JAVA_HOME=C:\Program Files\Android\Android Studio\jbr"
echo [1/3] Verificando dispositivos conectados...
adb devices

echo.
echo [2/3] Limpiando cache (PUB GET)...
call flutter pub get

echo [3/3] Buscando dispositivo...
for /f "tokens=1" %%i in ('adb devices ^| findstr /v "List" ^| findstr "device"') do (
    set "DEVICE_ID=%%i"
    goto :found
)

:found
if "%DEVICE_ID%"=="" (
    echo [!] No se encontro ningun dispositivo conectado por ADB.
    pause
    exit /b
)

echo.
echo [+] Usando dispositivo: %DEVICE_ID%
echo [+] Lanzamiento iniciado el: %DATE% a las %TIME%
echo [+] Lanzando aplicacion...
call flutter run -d %DEVICE_ID%
echo.
echo [+] Lanzamiento finalizado el: %DATE% a las %TIME%

pause
