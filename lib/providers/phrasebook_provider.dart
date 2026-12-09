import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/pref_keys.dart';
import '../models/phrase.dart';
import '../services/phrasebook_service.dart';
import 'safe_notifier.dart';

/// Bundled + community phrases, plus recently used phrases.
class PhrasebookProvider extends ChangeNotifier with SafeNotifier {
  PhrasebookProvider(this._service, this._prefs) {
    _recent = _prefs.getStringList(PrefKeys.recentPhrases) ?? [];
    load();
  }

  final PhrasebookService _service;
  final SharedPreferences _prefs;
  StreamSubscription<List<Phrase>>? _communitySub;

  List<PhraseCategory> _categories = const [];
  List<Phrase> _bundled = const [];
  List<Phrase> _community = const [];
  List<String> _recent = [];
  String _notice = '';
  bool _loading = true;
  String? _error;

  bool get isLoading => _loading;
  String? get error => _error;
  String get notice => _notice;
  List<PhraseCategory> get categories => _categories;

  /// All phrases: bundled first, then reviewer-approved community phrases.
  List<Phrase> get phrases => [..._bundled, ..._community];
  int get communityCount => _community.length;

  PhraseCategory? category(String id) {
    for (final c in _categories) {
      if (c.id == id) return c;
    }
    return null;
  }

  Phrase? byId(String id) {
    for (final p in phrases) {
      if (p.id == id) return p;
    }
    return null;
  }

  List<Phrase> get recentPhrases =>
      _recent.map(byId).whereType<Phrase>().toList(growable: false);

  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final bundle = await _service.loadBundled();
      _categories = bundle.categories;
      _bundled = bundle.phrases;
      _notice = bundle.notice;
      _community = _service.cachedCommunityPhrases();
      _loading = false;
      notifyListeners();
      _listenToCommunity();
    } catch (e) {
      _loading = false;
      _error = 'The phrasebook could not be loaded.';
      notifyListeners();
    }
  }

  void _listenToCommunity() {
    _communitySub?.cancel();
    _communitySub = _service.watchCommunityPhrases().listen(
      (list) {
        _community = list;
        notifyListeners();
      },
      // Offline or signed out: keep the cached community phrases.
      onError: (Object _) {},
    );
  }

  String? _uid;

  /// Re-subscribe when the user changes: reading community phrases from
  /// Firestore requires a signed-in user.
  void bindUser(String? uid) {
    if (uid == _uid) return;
    _uid = uid;
    if (uid != null && !_loading) Future.microtask(_listenToCommunity);
  }

  Future<void> markUsed(String phraseId) async {
    _recent.remove(phraseId);
    _recent.insert(0, phraseId);
    if (_recent.length > 12) _recent = _recent.sublist(0, 12);
    notifyListeners();
    await _prefs.setStringList(PrefKeys.recentPhrases, _recent);
  }

  @override
  void dispose() {
    _communitySub?.cancel();
    super.dispose();
  }
}
