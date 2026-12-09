import '../../models/phrase.dart';
import '../constants/languages.dart';
import 'text_normalizer.dart';

/// Offline phrasebook search and matching. Pure Dart, no network needed.
class PhraseSearch {
  PhraseSearch._();

  /// Filter by optional category and search text (matches either language).
  static List<Phrase> search(List<Phrase> phrases, {String query = '', String? category}) {
    final q = TextNormalizer.normalize(query);
    return phrases.where((p) {
      if (category != null && p.category != category) return false;
      if (q.isEmpty) return true;
      return TextNormalizer.normalize(p.english).contains(q) ||
          TextNormalizer.normalize(p.kinyarwanda).contains(q) ||
          TextNormalizer.normalize(p.explanation ?? '').contains(q);
    }).toList();
  }

  /// A phrase whose text in [language] is the same as [text] once
  /// punctuation and case are ignored. Used to give an instant, offline,
  /// phrasebook translation for common sentences.
  static Phrase? exactMatch(List<Phrase> phrases, String text, AppLanguage language) {
    final target = TextNormalizer.normalize(text);
    if (target.isEmpty) return null;
    for (final p in phrases) {
      if (TextNormalizer.normalize(p.textIn(language.code)) == target) return p;
    }
    return null;
  }

  /// Closest phrases to [text], best first. Used to suggest phrasebook
  /// alternatives when the AI is unavailable (for example offline).
  static List<Phrase> suggestions(
    List<Phrase> phrases,
    String text,
    AppLanguage language, {
    int limit = 3,
    double minScore = 0.34,
  }) {
    final scored = <(Phrase, double)>[];
    for (final p in phrases) {
      final score = TextNormalizer.similarity(text, p.textIn(language.code));
      if (score >= minScore) scored.add((p, score));
    }
    scored.sort((a, b) => b.$2.compareTo(a.$2));
    return scored.take(limit).map((e) => e.$1).toList();
  }
}
