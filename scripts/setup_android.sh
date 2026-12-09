#!/usr/bin/env bash
# Clinic Translator - one-time project setup (macOS / Linux). Run from the project folder.
set -e
flutter create . --platforms=android --org com.clinictranslator --project-name clinic_translator
flutter pub get
dart pub global activate flutterfire_cli
export PATH="$PATH:$HOME/.pub-cache/bin"
flutterfire configure --project=clinictranslator-e6c91 --platforms=android
echo "Done. Next: docs/SETUP_GUIDE.md Part C3-C5, then: flutter run"
