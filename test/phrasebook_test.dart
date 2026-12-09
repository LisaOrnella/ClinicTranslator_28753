import 'dart:convert';
import 'dart:io';

import 'package:clinic_translator/core/constants/languages.dart';
import 'package:clinic_translator/core/utils/phrase_search.dart';
import 'package:clinic_translator/core/utils/text_normalizer.dart';
import 'package:clinic_translator/models/phrase.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late List<Phrase> phrases;
  late List<PhraseCategory> categories;

  setUpAll(() {
    final json = jsonDecode(File('assets/phrasebook/phrases.json').readAsStringSync()) as Map<String, dynamic>;
    categories = (json['categories'] as List).map((c) => PhraseCategory.fromJson(c as Map<String, dynamic>)).toList();
    phrases = (json['phrases'] as List).map((p) => Phrase.fromJson(p as Map<String, dynamic>)).toList();
  });

  test('bundled phrasebook is complete and only English/Kinyarwanda', () {
    expect(phrases.length, greaterThanOrEqualTo(100));
    expect(categories.map((c) => c.id), containsAll([
      'greetings', 'registration', 'symptoms', 'pain', 'emergencies', 'allergies',
      'medication', 'history', 'directions', 'appointments', 'instructions', 'general',
    ]));
    final ids = <String>{};
    for (final p in phrases) {
      expect(p.english, isNotEmpty);
      expect(p.kinyarwanda, isNotEmpty);
      expect(categories.any((c) => c.id == p.category), isTrue, reason: p.id);
      expect(ids.add(p.id), isTrue, reason: 'duplicate id ${p.id}');
    }
  });

  test('search works in both languages and by category', () {
    expect(PhraseSearch.search(phrases, query: 'allergic').isNotEmpty, isTrue);
    expect(PhraseSearch.search(phrases, query: 'umuriro').isNotEmpty, isTrue);
    final pain = PhraseSearch.search(phrases, category: 'pain');
    expect(pain.every((p) => p.category == 'pain'), isTrue);
    expect(PhraseSearch.search(phrases, query: 'zzzz'), isEmpty);
  });

  test('exact match ignores case and punctuation', () {
    final p = PhraseSearch.exactMatch(phrases, 'where does it hurt', AppLanguage.english);
    expect(p?.kinyarwanda, 'Ni hehe hakubabaza?');
    final back = PhraseSearch.exactMatch(phrases, 'Yego', AppLanguage.kinyarwanda);
    expect(back?.english, 'Yes.');
  });

  test('suggestions find close phrases', () {
    final s = PhraseSearch.suggestions(phrases, 'do you have fever', AppLanguage.english);
    expect(s.first.english, 'Do you have a fever?');
  });

  test('normaliser', () {
    expect(TextNormalizer.normalize('  Hello,   WORLD! '), 'hello world');
    expect(TextNormalizer.similarity('a b', 'a b'), 1);
  });
}
