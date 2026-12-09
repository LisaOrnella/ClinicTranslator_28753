import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../core/constants/languages.dart';
import '../core/constants/roles.dart';
import '../core/utils/error_messages.dart';
import '../models/app_user.dart';
import '../services/auth_service.dart';
import '../services/storage_service.dart';
import '../services/user_service.dart';
import 'safe_notifier.dart';

enum AuthStatus { unknown, signedOut, signedIn }

/// The signed-in user, shared across the whole app.
class AuthProvider extends ChangeNotifier with SafeNotifier {
  AuthProvider({
    required AuthService authService,
    required UserService userService,
    required StorageService storageService,
  })  : _auth = authService,
        _users = userService,
        _storage = storageService {
    _sub = _auth.authStateChanges().listen((user) {
      _user = user;
      _status = user == null ? AuthStatus.signedOut : AuthStatus.signedIn;
      notifyListeners();
    });
  }

  final AuthService _auth;
  final UserService _users;
  final StorageService _storage;
  late final StreamSubscription<User?> _sub;

  User? _user;
  AuthStatus _status = AuthStatus.unknown;
  bool _busy = false;

  User? get user => _user;
  String? get uid => _user?.uid;
  AuthStatus get status => _status;
  bool get isBusy => _busy;

  /// Each method returns null on success, or a message to show the user.
  Future<String?> signIn(String email, String password) {
    return _run(() => _auth.signIn(email: email, password: password));
  }

  /// Creates the account and the Firestore profile. A failed photo upload
  /// does not cancel sign-up; it is reported in [SignUpResult.warning].
  Future<SignUpResult> signUp({
    required String fullName,
    required String email,
    required String password,
    required UserRole role,
    PickedImage? photo,
  }) async {
    String? warning;
    final error = await _run(() async {
      final user = await _auth.signUp(fullName: fullName, email: email, password: password);
      String? photoUrl;
      if (photo != null) {
        try {
          photoUrl = await _storage.uploadProfileImage(user.uid, photo.bytes, contentType: photo.contentType);
        } catch (e) {
          warning = 'Account created, but the photo could not be uploaded ($e). '
              'You can add it later from your profile.';
        }
      }
      await _users.createProfile(AppUser(
        uid: user.uid,
        fullName: fullName,
        // Firebase Auth stores emails in lower case; the rules compare them.
        email: user.email ?? email.trim().toLowerCase(),
        role: role,
        preferredLanguage:
            role == UserRole.patient ? AppLanguage.kinyarwanda : AppLanguage.english,
        photoUrl: photoUrl,
        createdAt: DateTime.now(),
      ));
    });
    return SignUpResult(error: error, warning: warning);
  }

  Future<String?> sendPasswordReset(String email) {
    return _run(() => _auth.sendPasswordReset(email));
  }

  Future<void> signOut() => _auth.signOut();

  Future<String?> _run(Future<void> Function() action) async {
    _busy = true;
    notifyListeners();
    try {
      await action();
      return null;
    } catch (e) {
      return ErrorMessages.from(e);
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}

class SignUpResult {
  const SignUpResult({this.error, this.warning});
  final String? error;
  final String? warning;
}
