import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/languages.dart';
import '../core/constants/pref_keys.dart';
import '../core/l10n/app_strings.dart';
import '../services/translation_service.dart';

/// Language-related settings, saved on the phone.
class LanguageProvider extends ChangeNotifier {
  LanguageProvider(this._prefs) {
    _interface = AppLanguage.fromCode(_prefs.getString(PrefKeys.interfaceLanguage));
    _staffLanguage = AppLanguage.fromCode(_prefs.getString(PrefKeys.staffLanguage) ?? 'en');
    _autoSpeak = _prefs.getBool(PrefKeys.autoSpeak) ?? false;
    _faceToFace = _prefs.getBool(PrefKeys.faceToFace) ?? false;
    _mode = _prefs.getString(PrefKeys.translationMode) == TranslationMode.demo.name
        ? TranslationMode.demo
        : TranslationMode.ai;
  }

  final SharedPreferences _prefs;

  late AppLanguage _interface;
  late AppLanguage _staffLanguage;
  late bool _autoSpeak;
  late bool _faceToFace;
  late TranslationMode _mode;

  /// Language of menus and labels.
  AppLanguage get interfaceLanguage => _interface;
  AppStrings get strings => AppStrings(_interface);

  /// Default language of the healthcare worker's side. The patient gets the other.
  AppLanguage get staffLanguage => _staffLanguage;
  AppLanguage get patientLanguage => _staffLanguage.other;

  /// Read each new translation aloud automatically (when a voice exists).
  bool get autoSpeak => _autoSpeak;

  /// Show the patient's half upside down, for two people facing each other.
  bool get faceToFace => _faceToFace;

  TranslationMode get translationMode => _mode;

  Future<void> setInterfaceLanguage(AppLanguage language) async {
    _interface = language;
    notifyListeners();
    await _prefs.setString(PrefKeys.interfaceLanguage, language.code);
  }

  Future<void> setStaffLanguage(AppLanguage language) async {
    _staffLanguage = language;
    notifyListeners();
    await _prefs.setString(PrefKeys.staffLanguage, language.code);
  }

  Future<void> setAutoSpeak(bool value) async {
    _autoSpeak = value;
    notifyListeners();
    await _prefs.setBool(PrefKeys.autoSpeak, value);
  }

  Future<void> setFaceToFace(bool value) async {
    _faceToFace = value;
    notifyListeners();
    await _prefs.setBool(PrefKeys.faceToFace, value);
  }

  Future<void> setTranslationMode(TranslationMode mode) async {
    _mode = mode;
    notifyListeners();
    await _prefs.setString(PrefKeys.translationMode, mode.name);
  }
}
