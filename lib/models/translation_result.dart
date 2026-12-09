/// How a translation was produced. Shown on every message so nobody mistakes
/// a demo or phrasebook result for an AI translation, or the other way round.
enum TranslationOrigin {
  ai('AI'),
  phrasebook('Phrasebook'),
  demo('DEMO MODE');

  const TranslationOrigin(this.label);
  final String label;

  static TranslationOrigin fromName(String? name) => TranslationOrigin.values
      .firstWhere((o) => o.name == name, orElse: () => TranslationOrigin.ai);
}

class TranslationResult {
  const TranslationResult({
    required this.text,
    required this.origin,
    this.uncertain = false,
    this.note,
  });

  final String text;
  final TranslationOrigin origin;

  /// The AI reported it was unsure (e.g. ambiguous or unknown words).
  final bool uncertain;

  /// Optional short note from the AI, e.g. "medicine name kept in English".
  final String? note;
}

/// Thrown by the translation service with a message safe to show users.
class TranslationException implements Exception {
  const TranslationException(this.message, {this.isOffline = false});

  final String message;
  final bool isOffline;

  @override
  String toString() => message;
}
