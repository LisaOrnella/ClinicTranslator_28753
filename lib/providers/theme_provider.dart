import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/pref_keys.dart';
import '../core/theme/app_colors.dart';

/// Light/dark/system mode, accent colour and text size. Saved on the phone.
class ThemeProvider extends ChangeNotifier {
  ThemeProvider(this._prefs) {
    _mode = ThemeMode.values.firstWhere(
      (m) => m.name == _prefs.getString(PrefKeys.themeMode),
      orElse: () => ThemeMode.system,
    );
    final index = _prefs.getInt(PrefKeys.accentIndex) ?? 0;
    _accentIndex = index.clamp(0, AppColors.accents.length - 1);
    _textScale = _prefs.getDouble(PrefKeys.textScale) ?? 1.0;
  }

  final SharedPreferences _prefs;

  late ThemeMode _mode;
  late int _accentIndex;
  late double _textScale;

  static const List<double> textScales = [0.9, 1.0, 1.15, 1.3];

  ThemeMode get mode => _mode;
  int get accentIndex => _accentIndex;
  Color get accent => AppColors.accents[_accentIndex].color;
  double get textScale => _textScale;

  Future<void> setMode(ThemeMode mode) async {
    _mode = mode;
    notifyListeners();
    await _prefs.setString(PrefKeys.themeMode, mode.name);
  }

  Future<void> setAccent(int index) async {
    _accentIndex = index.clamp(0, AppColors.accents.length - 1);
    notifyListeners();
    await _prefs.setInt(PrefKeys.accentIndex, _accentIndex);
  }

  Future<void> setTextScale(double scale) async {
    _textScale = scale;
    notifyListeners();
    await _prefs.setDouble(PrefKeys.textScale, scale);
  }
}
