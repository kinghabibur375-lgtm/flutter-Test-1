#!/bin/bash

echo "🚀 INFINITY AI Flutter Project Setup"
echo "===================================="

# Check Flutter installation
if ! command -v flutter &> /dev/null; then
    echo "❌ Flutter not found. Please install Flutter first:"
    echo "   https://docs.flutter.dev/get-started/install"
    exit 1
fi

echo "✅ Flutter detected: $(flutter --version | head -n1)"

# Install dependencies
echo "📦 Installing dependencies..."
flutter pub get

if [ $? -eq 0 ]; then
    echo "✅ Dependencies installed successfully"
else
    echo "❌ Failed to install dependencies"
    exit 1
fi

# Check for Android setup
echo "🤖 Checking Android setup..."
if command -v adb &> /dev/null; then
    echo "✅ Android Debug Bridge found"
else
    echo "⚠️  ADB not found - Android Studio may not be installed"
fi

# Verify API key configuration  
if grep -q "AIzaSyDR5Sn_iPWF4anMs6D0ckoRkAekSb8H4ss" lib/models/ai_assistant.dart; then
    echo "✅ Gemini API key configured"
else
    echo "❌ API key not found in ai_assistant.dart"
fi

echo ""
echo "🎯 INFINITY AI Setup Complete!"
echo "==============================="
echo ""
echo "📱 To run your app:"
echo "   flutter run"
echo ""
echo "🔧 Available commands:"
echo "   flutter run --debug     # Debug mode"
echo "   flutter run --release   # Release mode"  
echo "   flutter build apk       # Build Android APK"
echo "   flutter build ios       # Build iOS app"
echo ""
echo "🤖 Your INFINITY AI Assistant features:"
echo "   ✅ Voice recognition & text-to-speech"
echo "   ✅ Advanced AI chat with Gemini Pro"  
echo "   ✅ Image analysis with vision AI"
echo "   ✅ AR capabilities & 3D interactions"
echo "   ✅ Analytics dashboard & monitoring"
echo "   ✅ Task automation & file operations"
echo ""
echo '👑 "Greetings, My King!" - Your AI Assistant awaits!'
