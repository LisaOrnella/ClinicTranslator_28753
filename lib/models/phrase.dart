/// A phrasebook category such as Greetings or Emergencies.
class PhraseCategory {
  const PhraseCategory({
    required this.id,
    required this.english,
    required this.kinyarwanda,
  });

  final String id;
  final String english;
  final String kinyarwanda;

  factory PhraseCategory.fromJson(Map<String, dynamic> json) => PhraseCategory(
        id: json['id'] as String,
        english: json['english'] as String,
        kinyarwanda: json['kinyarwanda'] as String,
      );
}

/// Where a phrase came from.
enum PhraseSource {
  /// Shipped inside the app, works offline.
  bundled,

  /// A correction from a translation report that a reviewer approved.
  community,
}

class Phrase {
  const Phrase({
    required this.id,
    required this.english,
    required this.kinyarwanda,
    required this.category,
    this.explanation,
    this.source = PhraseSource.bundled,
  });

  final String id;
  final String english;
  final String kinyarwanda;
  final String category;
  final String? explanation;
  final PhraseSource source;

  String textIn(String languageCode) => languageCode == 'rw' ? kinyarwanda : english;

  factory Phrase.fromJson(Map<String, dynamic> json, {String? id}) => Phrase(
        id: id ?? json['id'] as String,
        english: (json['english'] as String? ?? '').trim(),
        kinyarwanda: (json['kinyarwanda'] as String? ?? '').trim(),
        category: json['category'] as String? ?? 'general',
        explanation: json['explanation'] as String?,
        source: json['source'] == 'community' ? PhraseSource.community : PhraseSource.bundled,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'english': english,
        'kinyarwanda': kinyarwanda,
        'category': category,
        if (explanation != null) 'explanation': explanation,
        'source': source.name,
      };
}
