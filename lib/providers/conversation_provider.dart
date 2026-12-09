import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/utils/error_messages.dart';
import '../models/conversation.dart';
import '../services/conversation_service.dart';
import 'safe_notifier.dart';

/// The signed-in user's saved conversations, updated live from Firestore.
class ConversationProvider extends ChangeNotifier with SafeNotifier {
  ConversationProvider(this._service);

  final ConversationService _service;
  StreamSubscription<List<Conversation>>? _sub;

  String? _uid;
  List<Conversation> _items = const [];
  bool _loading = false;
  String? _error;

  /// Called after a delete so the translator stops syncing to it.
  void Function(String id)? onDeleted;

  List<Conversation> get conversations => _items;
  bool get isLoading => _loading;
  String? get error => _error;
  ConversationService get service => _service;

  void bindUser(String? uid) {
    if (uid == _uid) return;
    _uid = uid;
    _sub?.cancel();
    _items = const [];
    _error = null;
    _loading = uid != null;
    Future.microtask(() {
      if (_uid != uid) return;
      uid == null ? notifyListeners() : _listen();
    });
  }

  void retry() => _listen();

  void _listen() {
    final uid = _uid;
    if (uid == null) return;
    _sub?.cancel();
    _loading = true;
    _error = null;
    notifyListeners();
    _sub = _service.watchConversations(uid).listen(
      (items) {
        _items = items;
        _loading = false;
        notifyListeners();
      },
      onError: (Object e) {
        _loading = false;
        _error = ErrorMessages.from(e);
        notifyListeners();
      },
    );
  }

  /// Search by title, preview or the patient's reference code.
  List<Conversation> search(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return _items;
    return _items
        .where((c) =>
            c.title.toLowerCase().contains(q) ||
            c.preview.toLowerCase().contains(q) ||
            c.referenceCode.toLowerCase() == q)
        .toList();
  }

  Future<String?> delete(String id) async {
    try {
      await _service.delete(id);
      onDeleted?.call(id);
      return null;
    } catch (e) {
      return ErrorMessages.from(e);
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
