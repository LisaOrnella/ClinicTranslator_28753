/// The two languages supported by Clinic Translator.
///
/// The app deliberately supports only English and Kinyarwanda.
enum AppLanguage {
  english(
    code: 'en',
    englishName: 'English',
    nativeName: 'English',
    shortLabel: 'EN',
    ttsLocale: 'en-US',
    speechLocalePrefix: 'en',
  ),
  kinyarwanda(
    code: 'rw',
    englishName: 'Kinyarwanda',
    nativeName: 'Ikinyarwanda',
    shortLabel: 'RW',
    ttsLocale: 'rw-RW',
    speechLocalePrefix: 'rw',
  );

  const AppLanguage({
    required this.code,
    required this.englishName,
    required this.nativeName,
    required this.shortLabel,
    required this.ttsLocale,
    required this.speechLocalePrefix,
  });

  /// ISO 639-1 code stored in Firestore and sent to the translation backend.
  final String code;
  final String englishName;
  final String nativeName;
  final String shortLabel;

  /// Locale passed to the device text-to-speech engine.
  final String ttsLocale;

  /// Prefix used to find a matching speech-recognition locale (en_US, rw_RW...).
  final String speechLocalePrefix;

  AppLanguage get other =>
      this == AppLanguage.english ? AppLanguage.kinyarwanda : AppLanguage.english;

  static AppLanguage fromCode(String? code) {
    return AppLanguage.values.firstWhere(
      (l) => l.code == code,
      orElse: () => AppLanguage.english,
    );
  }
}

/// Who is speaking in a translated conversation.
enum Speaker {
  staff('staff'),
  patient('patient');

  const Speaker(this.id);
  final String id;

  Speaker get other => this == Speaker.staff ? Speaker.patient : Speaker.staff;

  static Speaker fromId(String? id) =>
      id == Speaker.patient.id ? Speaker.patient : Speaker.staff;

  /// Label shown on a side of the conversation, written in that side's language.
  String labelIn(AppLanguage language) {
    if (language == AppLanguage.kinyarwanda) {
      return this == Speaker.staff ? 'Umuganga / Umuforomo' : 'Umurwayi';
    }
    return this == Speaker.staff ? 'Healthcare worker' : 'Patient';
  }
}
