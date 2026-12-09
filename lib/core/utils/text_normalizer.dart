/// Helpers for comparing short phrases, used by phrasebook search and by
/// exact phrase matching in the translator.
class TextNormalizer {
  TextNormalizer._();

  static const Map<String, String> _accents = {
    'à': 'a', 'á': 'a', 'â': 'a', 'ä': 'a', 'è': 'e', 'é': 'e', 'ê': 'e',
    'ë': 'e', 'ì': 'i', 'í': 'i', 'î': 'i', 'ï': 'i', 'ò': 'o', 'ó': 'o',
    'ô': 'o', 'ö': 'o', 'ù': 'u', 'ú': 'u', 'û': 'u', 'ü': 'u', 'ç': 'c',
    '’': "'", '‘': "'",
  };

  /// Lowercase, remove accents and punctuation, collapse whitespace.
  static String normalize(String input) {
    final buffer = StringBuffer();
    for (final rune in input.toLowerCase().runes) {
      final ch = String.fromCharCode(rune);
      buffer.write(_accents[ch] ?? ch);
    }
    return buffer
        .toString()
        .replaceAll(RegExp(r"[^a-z0-9' ]"), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  static Set<String> tokens(String input) =>
      normalize(input).split(' ').where((t) => t.isNotEmpty).toSet();

  /// Similarity between 0 and 1 based on shared words (Dice coefficient).
  static double similarity(String a, String b) {
    final ta = tokens(a);
    final tb = tokens(b);
    if (ta.isEmpty || tb.isEmpty) return 0;
    final shared = ta.intersection(tb).length;
    return (2 * shared) / (ta.length + tb.length);
  }
}
