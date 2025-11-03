#!/bin/bash

# Script de construcción para API Store
# Ejecuta todos los pasos necesarios para preparar la aplicación

echo "🚀 Iniciando construcción de API Store..."

# Limpiar dependencias anteriores
echo "🧹 Limpiando proyecto..."
flutter clean

# Instalar dependencias
echo "📦 Instalando dependencias..."
flutter pub get

# Generar código automático
echo "⚙️  Generando código automático..."
dart run build_runner build --delete-conflicting-outputs

# Analizar código
echo "🔍 Analizando código..."
flutter analyze

# Ejecutar tests
echo "🧪 Ejecutando tests..."
flutter test

echo "✅ Construcción completada!"
echo ""
echo "Para ejecutar la aplicación:"
echo "flutter run"
echo ""
echo "Para ejecutar en web:"
echo "flutter run -d chrome"
echo ""
echo "Para construir APK:"
echo "flutter build apk"