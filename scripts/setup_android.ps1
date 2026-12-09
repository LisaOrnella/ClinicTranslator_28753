# Clinic Translator - one-time project setup (Windows PowerShell)
# Run from the project folder:  powershell -ExecutionPolicy Bypass -File scripts\setup_android.ps1
$ErrorActionPreference = "Stop"

Write-Host "1/3 Generating Android build files for your Flutter version..."
flutter create . --platforms=android --org com.clinictranslator --project-name clinic_translator

Write-Host "2/3 Installing Dart packages..."
flutter pub get

Write-Host "3/3 Connecting Firebase project clinictranslator-e6c91..."
dart pub global activate flutterfire_cli
flutterfire configure --project=clinictranslator-e6c91 --platforms=android

Write-Host ""
Write-Host "Done. Next: follow docs/SETUP_GUIDE.md Part C3-C5 (console + deploy), then run: flutter run"
