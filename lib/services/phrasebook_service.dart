import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/phrase.dart';

class BundledPhrasebook {
  const BundledPhrasebook({required this.categories, required this.phrases, required this.notice});
  final List<PhraseCategory> categories;
  final List<Phrase> phrases;
  final String notice;
}

/// The phrasebook has two parts:
///  * bundled phrases in assets/phrasebook/phrases.json (always offline), and
///  * community phrases: corrections approved by a reviewer, stored in the
///    Firestore `phrasebook` collection and cached on the phone for offline use.
class PhrasebookService {
  PhrasebookService(this._prefs, {FirebaseFirestore? db, this.cloudEnabled = true})
      : _dbOverride = db;

  final SharedPreferences _prefs;
  final FirebaseFirestore? _dbOverride;
  final bool cloudEnabled;

  static const _cacheKey = 'community_phrases_cache_v1';

  FirebaseFirestore get _db => _dbOverride ?? FirebaseFirestore.instance;

  Future<BundledPhrasebook> loadBundled() async {
    final raw = await rootBundle.loadString('assets/phrasebook/phrases.json');
    return parse(raw);
  }

  static BundledPhrasebook parse(String raw) {
    final json = jsonDecode(raw) as Map<String, dynamic>;
    return BundledPhrasebook(
      notice: json['notice'] as String? ?? '',
      categories: (json['categories'] as List)
          .map((c) => PhraseCategory.fromJson(Map<String, dynamic>.from(c as Map)))
          .toList(),
      phrases: (json['phrases'] as List)
          .map((p) => Phrase.fromJson(Map<String, dynamic>.from(p as Map)))
          .toList(),
    );
  }

  List<Phrase> cachedCommunityPhrases() {
    final raw = _prefs.getString(_cacheKey);
    if (raw == null) return const [];
    try {
      return (jsonDecode(raw) as List)
          .map((p) => Phrase.fromJson(Map<String, dynamic>.from(p as Map)))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  /// Live approved community phrases. Each update is cached for offline use.
  Stream<List<Phrase>> watchCommunityPhrases() {
    if (!cloudEnabled) return const Stream.empty();
    return _db.collection('phrasebook').snapshots().map((snap) {
      final phrases = snap.docs
          .map((d) => Phrase.fromJson({...d.data(), 'source': 'community'}, id: d.id))
          .where((p) => p.english.isNotEmpty && p.kinyarwanda.isNotEmpty)
          .toList();
      _prefs.setString(_cacheKey, jsonEncode(phrases.map((p) => p.toJson()).toList()));
      return phrases;
    });
  }
}
