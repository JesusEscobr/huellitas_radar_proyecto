@echo off
setlocal
title Huellitas Radar - Inicio del proyecto
cd /d "%~dp0"

echo ============================================================
echo   HUELLITAS RADAR - Inicializacion del proyecto
echo ============================================================
echo.

rem ---------- 0. Verificar herramientas ----------
where flutter >nul 2>nul
if errorlevel 1 (
  echo [ERROR] No se encontro "flutter" en el PATH.
  echo         Agrega la carpeta flutter\bin al PATH de Windows y vuelve a intentar.
  goto :error
)
where dart >nul 2>nul
if errorlevel 1 (
  echo [ERROR] No se encontro "dart" en el PATH.
  goto :error
)

rem ---------- 1. Generar carpeta android si no existe ----------
if not exist "android\app\src\main\AndroidManifest.xml" (
  echo [1/5] Generando la plataforma Android con flutter create...
  copy /y "lib\main.dart" "%TEMP%\hr_main.dart" >nul
  copy /y "pubspec.yaml" "%TEMP%\hr_pubspec.yaml" >nul
  call flutter create . --platforms=android --project-name huellitas_radar --org com.huellitas
  if errorlevel 1 goto :error
  copy /y "%TEMP%\hr_main.dart" "lib\main.dart" >nul
  copy /y "%TEMP%\hr_pubspec.yaml" "pubspec.yaml" >nul
  if exist "test\widget_test.dart" del /q "test\widget_test.dart"
) else (
  echo [1/5] Plataforma Android ya existe. OK
)

rem ---------- 2. Permisos en AndroidManifest.xml ----------
echo [2/5] Configurando permisos de Android (Internet, Camara, GPS, HTTP)...
powershell -NoProfile -ExecutionPolicy Bypass -File "scripts\parchar_manifest.ps1"
if errorlevel 1 goto :error

rem ---------- 3. Dependencias ----------
echo [3/5] Instalando dependencias de la app (flutter pub get)...
call flutter pub get
if errorlevel 1 goto :error

echo       Instalando dependencias del servidor (dart pub get)...
pushd server
call dart pub get
if errorlevel 1 (
  popd
  goto :error
)
popd

rem ---------- 4. Base de datos ----------
echo.
echo [4/5] Base de datos PostgreSQL
set "DB_HOST=localhost"
set "DB_PORT=5432"
set "DB_NAME=huellitas_db"
set "DB_USER=postgres"
set "DB_PASS=postgres"
set /p DB_PASS="  Contrasena del usuario postgres (Enter = postgres): "
if "%DB_PASS%"=="" set "DB_PASS=postgres"

set "CREAR_BD=S"
set /p CREAR_BD="  Crear/reiniciar la base y cargar datos de prueba? (S/N, Enter = S) [borra reportes existentes]: "

if /i "%CREAR_BD%"=="S" (
  where psql >nul 2>nul
  if errorlevel 1 (
    echo       [AVISO] psql no esta en el PATH. Ejecuta database\huellitas_db.sql manualmente con pgAdmin.
  ) else (
    set "PGPASSWORD=%DB_PASS%"
    psql -h %DB_HOST% -p %DB_PORT% -U %DB_USER% -tc "SELECT 1 FROM pg_database WHERE datname='%DB_NAME%'" | findstr "1" >nul || psql -h %DB_HOST% -p %DB_PORT% -U %DB_USER% -c "CREATE DATABASE %DB_NAME%"
    psql -h %DB_HOST% -p %DB_PORT% -U %DB_USER% -d %DB_NAME% -f "database\huellitas_db.sql"
    if errorlevel 1 (
      echo       [ERROR] No se pudo cargar el script SQL. Revisa usuario, contrasena y que PostgreSQL este encendido.
      goto :error
    )
  )
) else (
  echo       Se omite la base de datos.
)

rem ---------- 5. Servidor ----------
echo.
echo [5/5] Iniciando el servidor API en una ventana nueva (puerto 3000)...
start "Huellitas API (puerto 3000)" /D "%~dp0server" cmd /k dart run bin\server.dart
timeout /t 6 /nobreak >nul

powershell -NoProfile -Command "try { (Invoke-WebRequest -UseBasicParsing http://localhost:3000/api/salud -TimeoutSec 5).Content } catch { 'No hubo respuesta del servidor. Revisa la ventana Huellitas API.' }"
echo.
echo ------------------------------------------------------------
echo  API local:      http://localhost:3000/api/reportes
echo  Emulador:       usa http://10.0.2.2:3000 (valor por defecto en la app)
echo  Telefono real:  cambia ApiService.baseUrl por una de estas IPs:
for /f "tokens=2 delims=:" %%a in ('ipconfig ^| findstr /c:"IPv4"') do echo                  http://%%a:3000
echo ------------------------------------------------------------
echo.

set "EJECUTAR=N"
set /p EJECUTAR="Ejecutar la app ahora con flutter run? (S/N, Enter = N): "
if /i "%EJECUTAR%"=="S" (
  call flutter run
)

echo.
echo Listo. Puedes abrir esta carpeta en Android Studio.
pause
exit /b 0

:error
echo.
echo Se detuvo por un error. Revisa los mensajes anteriores.
pause
exit /b 1
