import '../core/constants/languages.dart';
import '../core/constants/roles.dart';
import '../core/utils/date_format.dart';

/// A user's profile, stored in Firestore at users/{uid}.
class AppUser {
  const AppUser({
    required this.uid,
    required this.fullName,
    required this.email,
    required this.role,
    required this.createdAt,
    this.clinic = '',
    this.department = '',
    this.bio = '',
    this.preferredLanguage = AppLanguage.english,
    this.photoUrl,
    this.isReviewer = false,
  });

  final String uid;
  final String fullName;
  final String email;
  final UserRole role;
  final String clinic;
  final String department;
  final String bio;
  final AppLanguage preferredLanguage;
  final String? photoUrl;

  /// Granted by an administrator in the Firebase console, never by the app.
  final bool isReviewer;
  final DateTime createdAt;

  String get firstName {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    return parts.isEmpty ? '' : parts.first;
  }

  String get initials {
    final parts = fullName.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  /// Fields a user may edit. `isReviewer`, `email` and `createdAt` are left
  /// out on purpose; the security rules reject changes to them.
  Map<String, dynamic> toEditableMap() => {
        'fullName': fullName.trim(),
        'role': role.id,
        'clinic': clinic.trim(),
        'department': department.trim(),
        'bio': bio.trim(),
        'preferredLanguage': preferredLanguage.code,
        'photoUrl': photoUrl,
      };

  Map<String, dynamic> toCreateMap() => {
        ...toEditableMap(),
        'email': email,
        'isReviewer': false,
        'createdAt': createdAt,
      };

  factory AppUser.fromMap(String uid, Map<String, dynamic> map) => AppUser(
        uid: uid,
        fullName: map['fullName'] as String? ?? '',
        email: map['email'] as String? ?? '',
        role: UserRole.fromId(map['role'] as String?),
        clinic: map['clinic'] as String? ?? '',
        department: map['department'] as String? ?? '',
        bio: map['bio'] as String? ?? '',
        preferredLanguage: AppLanguage.fromCode(map['preferredLanguage'] as String?),
        photoUrl: map['photoUrl'] as String?,
        isReviewer: map['isReviewer'] as bool? ?? false,
        createdAt: DateFormatter.read(map['createdAt']) ?? DateTime.now(),
      );

  AppUser copyWith({
    String? fullName,
    UserRole? role,
    String? clinic,
    String? department,
    String? bio,
    AppLanguage? preferredLanguage,
    String? photoUrl,
    bool clearPhoto = false,
  }) {
    return AppUser(
      uid: uid,
      email: email,
      createdAt: createdAt,
      isReviewer: isReviewer,
      fullName: fullName ?? this.fullName,
      role: role ?? this.role,
      clinic: clinic ?? this.clinic,
      department: department ?? this.department,
      bio: bio ?? this.bio,
      preferredLanguage: preferredLanguage ?? this.preferredLanguage,
      photoUrl: clearPhoto ? null : (photoUrl ?? this.photoUrl),
    );
  }
}
