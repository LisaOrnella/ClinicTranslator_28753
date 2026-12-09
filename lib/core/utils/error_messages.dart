import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Turns technical exceptions into short messages people can act on.
class ErrorMessages {
  ErrorMessages._();

  static String from(Object error) {
    if (error is FirebaseAuthException) return _auth(error.code);
    if (error is FirebaseFunctionsException) return _functions(error);
    if (error is FirebaseException) return _firebase(error);
    final text = error.toString();
    if (text.contains('SocketException') || text.contains('Failed host lookup')) {
      return 'No internet connection. Check your connection and try again.';
    }
    return 'Something went wrong. Please try again.';
  }

  static String _auth(String code) {
    switch (code) {
      case 'invalid-email':
        return 'That email address is not valid.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
      case 'INVALID_LOGIN_CREDENTIALS':
        return 'Email or password is incorrect.';
      case 'email-already-in-use':
        return 'An account already exists with this email. Try logging in.';
      case 'weak-password':
        return 'That password is too weak. Use at least 8 characters with letters and numbers.';
      case 'too-many-requests':
        return 'Too many attempts. Wait a moment and try again.';
      case 'network-request-failed':
        return 'No internet connection. Check your connection and try again.';
      case 'requires-recent-login':
        return 'Please log in again to complete this action.';
      case 'operation-not-allowed':
        return 'Email/password sign-in is not enabled in Firebase yet. See the README setup steps.';
      default:
        return 'Authentication failed ($code). Please try again.';
    }
  }

  static String _functions(FirebaseFunctionsException e) {
    switch (e.code) {
      case 'unauthenticated':
        return 'Please log in again to use translation.';
      case 'invalid-argument':
        return e.message ?? 'That message cannot be translated.';
      case 'resource-exhausted':
        return 'Too many translations in a short time. Wait a minute and retry.';
      case 'not-found':
        return 'The translation service is not deployed yet. See the README (Cloud Functions).';
      case 'unavailable':
      case 'deadline-exceeded':
        return 'The translation service could not be reached. Check your internet and retry.';
      case 'failed-precondition':
        return e.message ?? 'The translation service is not configured yet.';
      default:
        return 'Translation failed. Please retry.';
    }
  }

  static String _firebase(FirebaseException e) {
    switch (e.code) {
      case 'permission-denied':
        // In debug builds, say what to check: almost always the security rules
        // in the Firebase console are not the ones in firebase/firestore.rules.
        return kDebugMode
            ? 'Permission denied by Firebase security rules (${e.plugin}). '
                'Deploy the project rules: firebase deploy --only firestore:rules,firestore:indexes'
            : 'You do not have permission to do that.';
      case 'unavailable':
        return 'The server could not be reached. Check your internet and retry.';
      case 'unauthorized':
        return 'Upload not allowed. Use an image smaller than 5 MB.';
      case 'canceled':
        return 'The upload was cancelled.';
      case 'object-not-found':
        return 'The file no longer exists.';
      default:
        return e.message ?? 'Something went wrong (${e.code}).';
    }
  }
}
