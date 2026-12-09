/// Keys for values saved on the phone with SharedPreferences.
class PrefKeys {
  PrefKeys._();

  static const onboardingSeen = 'onboarding_seen';
  static const themeMode = 'theme_mode';
  static const accentIndex = 'accent_index';
  static const textScale = 'text_scale';
  static const interfaceLanguage = 'interface_language';
  static const staffLanguage = 'staff_language';
  static const autoSpeak = 'auto_speak';
  static const faceToFace = 'face_to_face';
  static const translationMode = 'translation_mode';
  static const disclaimerAccepted = 'disclaimer_accepted';
  static const recentPhrases = 'recent_phrases';

  /// Favourites are stored per user so two accounts on one phone stay separate.
  static String favorites(String? uid) => 'favorites_${uid ?? 'guest'}';
}
