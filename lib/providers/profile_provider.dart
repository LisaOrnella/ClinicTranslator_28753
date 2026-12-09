import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/utils/error_messages.dart';
import '../models/app_user.dart';
import '../services/storage_service.dart';
import '../services/user_service.dart';
import 'safe_notifier.dart';

/// The signed-in user's Firestore profile, kept live with a snapshot listener.
class ProfileProvider extends ChangeNotifier with SafeNotifier {
  ProfileProvider({required UserService userService, required StorageService storageService})
      : _users = userService,
        _storage = storageService;

  final UserService _users;
  final StorageService _storage;
  StreamSubscription<AppUser?>? _sub;

  String? _uid;
  AppUser? _profile;
  bool _loading = false;
  String? _error;
  double? _uploadProgress;

  AppUser? get profile => _profile;
  bool get isLoading => _loading;
  String? get error => _error;

  /// 0..1 while a picture uploads, otherwise null.
  double? get uploadProgress => _uploadProgress;

  /// Called by the ProxyProvider whenever the signed-in user changes.
  /// Work is deferred to a microtask because ProxyProvider calls this during
  /// a build, where notifying listeners is not allowed.
  void bindUser(String? uid) {
    if (uid == _uid) return;
    _uid = uid;
    _sub?.cancel();
    _profile = null;
    _error = null;
    _loading = uid != null;
    Future.microtask(() {
      if (_uid != uid) return;
      if (uid == null) {
        notifyListeners();
      } else {
        _listen();
      }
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
    _sub = _users.watchProfile(uid).listen(
      (p) {
        _profile = p;
        _loading = false;
        _error = null;
        notifyListeners();
      },
      onError: (Object e) {
        _loading = false;
        _error = ErrorMessages.from(e);
        notifyListeners();
      },
    );
  }

  Future<String?> update(AppUser updated) async {
    try {
      await _users.updateProfile(updated);
      return null;
    } catch (e) {
      return ErrorMessages.from(e);
    }
  }

  Future<String?> uploadPhoto(PickedImage image) async {
    final uid = _uid;
    if (uid == null) return 'You are not signed in.';
    _uploadProgress = 0;
    notifyListeners();
    try {
      final url = await _storage.uploadProfileImage(
        uid,
        image.bytes,
        contentType: image.contentType,
        onProgress: (p) {
          _uploadProgress = p;
          notifyListeners();
        },
      );
      await _users.setPhotoUrl(uid, url);
      return null;
    } on FileTooLargeException catch (e) {
      return e.toString();
    } on ImageUploadException catch (e) {
      return e.message;
    } catch (e) {
      return ErrorMessages.from(e);
    } finally {
      _uploadProgress = null;
      notifyListeners();
    }
  }

  Future<String?> removePhoto() async {
    final uid = _uid;
    if (uid == null) return 'You are not signed in.';
    try {
      await _storage.deleteProfileImage(uid);
      await _users.setPhotoUrl(uid, null);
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
