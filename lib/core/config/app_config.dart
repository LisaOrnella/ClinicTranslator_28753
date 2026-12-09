/// App-wide configuration. Nothing secret lives here: the Gemini API key is
/// stored only in Google Cloud Secret Manager and read by the Cloud Function.
class AppConfig {
  AppConfig._();

  static const String appName = 'Clinic Translator';
  static const String version = '1.0.0';

  static const String firebaseProjectId = 'clinictranslator-e6c91';

  /// Region the Cloud Functions are deployed to (see functions/src/index.ts).
  static const String functionsRegion = 'us-central1';

  /// Name of the callable Cloud Function that performs AI translation.
  static const String translateFunction = 'translateText';

  /// Cloudinary (profile pictures). Both values are public, not secrets.
  /// Fill them in from your Cloudinary console (see docs/SETUP_GUIDE.md, Part C4b).
  static const String cloudinaryCloudName = 'dlmk9x8e';
  static const String cloudinaryUploadPreset = 'clinic_translator_unsigned';

  static const Duration translationTimeout = Duration(seconds: 30);

  static const String studentName = 'UWASE Lisa Ornella';
  static const String studentNumber = '28753';
  static const String projectNumber = '70';

  static const String medicalDisclaimer =
      'Clinic Translator is a communication aid, not a diagnostic or prescribing tool. '
      'AI translations can contain mistakes. Confirm important medical information '
      '(doses, allergies, consent, diagnoses) with qualified staff or a professional '
      'interpreter whenever possible.';
}
