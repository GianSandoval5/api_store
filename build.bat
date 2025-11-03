@echo off
REM Script de construcción para API Store (Windows)
REM Ejecuta todos los pasos necesarios para preparar la aplicación

echo 🚀 Iniciando construcción de API Store...

REM Limpiar dependencias anteriores
echo 🧹 Limpiando proyecto...
flutter clean

REM Instalar dependencias
echo 📦 Instalando dependencias...
flutter pub get

REM Generar código automático
echo ⚙️  Generando código automático...
dart run build_runner build --delete-conflicting-outputs

REM Analizar código
echo 🔍 Analizando código...
flutter analyze

REM Ejecutar tests
echo 🧪 Ejecutando tests...
flutter test

echo ✅ Construcción completada!
echo.
echo Para ejecutar la aplicación:
echo flutter run
echo.
echo Para ejecutar en web:
echo flutter run -d chrome
echo.
echo Para construir APK:
echo flutter build apk

pause