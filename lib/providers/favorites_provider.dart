import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/pref_keys.dart';
import 'safe_notifier.dart';

/// Favourite phrase ids. Saved on the phone (works offline) and, when signed
/// in, synced to users/{uid}/favorites so they follow the account.
class FavoritesProvider extends ChangeNotifier with SafeNotifier {
  FavoritesProvider(this._prefs, {this.cloudEnabled = true}) {
    _ids = (_prefs.getStringList(PrefKeys.favorites(null)) ?? []).toSet();
  }

  final SharedPreferences _prefs;
  final bool cloudEnabled;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _sub;

  String? _uid;
  Set<String> _ids = {};

  Set<String> get ids => _ids;
  bool isFavorite(String id) => _ids.contains(id);

  CollectionReference<Map<String, dynamic>>? get _cloud => (_uid == null || !cloudEnabled)
      ? null
      : FirebaseFirestore.instance.collection('users').doc(_uid).collection('favorites');

  void bindUser(String? uid) {
    if (uid == _uid) return;
    _uid = uid;
    _sub?.cancel();
    _ids = (_prefs.getStringList(PrefKeys.favorites(uid)) ?? []).toSet();
    Future.microtask(notifyListeners);
    final cloud = _cloud;
    if (cloud == null) return;
    _sub = cloud.snapshots().listen((snap) {
      // Merge cloud favourites with any added offline on this phone.
      final remote = snap.docs.map((d) => d.id).toSet();
      _ids = {..._ids, ...remote};
      _saveLocal();
      notifyListeners();
    }, onError: (Object _) {});
  }

  Future<void> toggle(String phraseId) async {
    final adding = !_ids.contains(phraseId);
    if (adding) {
      _ids = {..._ids, phraseId};
    } else {
      _ids = {..._ids}..remove(phraseId);
    }
    notifyListeners();
    await _saveLocal();
    final cloud = _cloud;
    if (cloud == null) return;
    try {
      if (adding) {
        await cloud.doc(phraseId).set({'addedAt': FieldValue.serverTimestamp()});
      } else {
        await cloud.doc(phraseId).delete();
      }
    } catch (_) {
      // Firestore retries automatically when the phone is back online.
    }
  }

  Future<void> _saveLocal() =>
      _prefs.setStringList(PrefKeys.favorites(_uid), _ids.toList());

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
