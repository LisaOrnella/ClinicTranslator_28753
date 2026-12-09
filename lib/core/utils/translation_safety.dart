import '../constants/languages.dart';

/// Result of checking a translation for details that must never change,
/// such as numbers and doses.
class SafetyReport {
  const SafetyReport({
    this.missingNumbers = const [],
    this.addedNumbers = const [],
    this.isHighRisk = false,
    this.aiUncertain = false,
  });

  /// Numbers in the original that are missing from the translation.
  final List<String> missingNumbers;

  /// Numbers that appear in the translation but not in the original.
  final List<String> addedNumbers;

  /// The message mentions medication, doses, allergies, pregnancy, bleeding...
  final bool isHighRisk;

  /// The AI itself said it was not sure about the translation.
  final bool aiUncertain;

  bool get numbersChanged => missingNumbers.isNotEmpty || addedNumbers.isNotEmpty;
  bool get hasWarnings => numbersChanged || aiUncertain;

  List<String> get warnings => [
        if (missingNumbers.isNotEmpty)
          'Numbers missing in the translation: ${missingNumbers.join(', ')}',
        if (addedNumbers.isNotEmpty)
          'Numbers not in the original: ${addedNumbers.join(', ')}',
        if (aiUncertain) 'The translator was not fully sure about this sentence.',
      ];
}

/// Simple, explainable checks that run on the phone after every translation.
///
/// They do not prove a translation is correct. They catch the most dangerous
/// class of mistakes (a changed number or dose) and highlight messages about
/// medicine, allergies or emergencies so both people confirm them.
class TranslationSafety {
  TranslationSafety._();

  static final RegExp _number = RegExp(r'\d+(?:[.,]\d+)?');

  static const List<String> _englishRiskWords = [
    'allerg', 'dose', 'dosage', 'mg', 'ml', 'tablet', 'pill', 'medicine',
    'medication', 'drug', 'inject', 'pregnan', 'bleed', 'blood', 'chest pain',
    'breath', 'unconscious', 'seizure', 'emergency', 'surgery', 'times a day',
    'every', 'hours', 'insulin', 'antibiotic',
  ];

  static const List<String> _kinyarwandaRiskWords = [
    'aleriji', 'ubwivumbure', 'umuti', 'imiti', 'ikinini', 'ibinini', 'urushinge',
    'inshinge', 'utwite', 'uratwite', 'amaraso', 'guhumeka', 'ubutabazi',
    'kubagwa', 'inshuro', 'isaha', 'amasaha', 'mg', 'ml',
  ];

  /// Numbers as written, normalised so "2,5" and "2.5" compare as equal.
  static List<String> extractNumbers(String text) {
    return _number
        .allMatches(text)
        .map((m) => m.group(0)!.replaceAll(',', '.'))
        .toList();
  }

  static bool isHighRisk(String text, AppLanguage language) {
    final lower = text.toLowerCase();
    final words =
        language == AppLanguage.english ? _englishRiskWords : _kinyarwandaRiskWords;
    return words.any(lower.contains);
  }

  static SafetyReport check({
    required String original,
    required String translation,
    required AppLanguage sourceLanguage,
    required AppLanguage targetLanguage,
    bool aiUncertain = false,
  }) {
    final source = extractNumbers(original);
    final target = extractNumbers(translation);

    // Compare as multisets: "take 2 tablets 2 times" must keep both 2s.
    final remaining = List<String>.from(target);
    final missing = <String>[];
    for (final n in source) {
      if (!remaining.remove(n)) missing.add(n);
    }

    return SafetyReport(
      missingNumbers: missing,
      addedNumbers: remaining,
      isHighRisk: isHighRisk(original, sourceLanguage) ||
          isHighRisk(translation, targetLanguage),
      aiUncertain: aiUncertain,
    );
  }
}
