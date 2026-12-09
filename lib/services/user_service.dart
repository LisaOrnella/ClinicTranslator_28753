import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/app_user.dart';

/// Reads and writes user profiles at users/{uid}.
class UserService {
  UserService({FirebaseFirestore? db}) : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> _doc(String uid) => _db.collection('users').doc(uid);

  Future<void> createProfile(AppUser user) {
    return _doc(user.uid).set({
      ...user.toCreateMap(),
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Live profile updates: any change shows up on every screen immediately.
  Stream<AppUser?> watchProfile(String uid) {
    return _doc(uid).snapshots().map(
          (snap) => snap.exists ? AppUser.fromMap(snap.id, snap.data()!) : null,
        );
  }

  Future<void> updateProfile(AppUser user) {
    return _doc(user.uid).update({
      ...user.toEditableMap(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> setPhotoUrl(String uid, String? url) {
    return _doc(uid).update({'photoUrl': url, 'updatedAt': FieldValue.serverTimestamp()});
  }
}
