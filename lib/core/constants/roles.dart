/// Roles a user can choose when creating an account.
///
/// Note: the "reviewer" permission (who may approve translation corrections)
/// is NOT a role users can pick. It is granted by an administrator in the
/// Firebase console, and the security rules stop users from granting it to
/// themselves.
enum UserRole {
  doctor('doctor', 'Doctor'),
  nurse('nurse', 'Nurse'),
  healthcareWorker('healthcare_worker', 'Healthcare worker'),
  patient('patient', 'Patient');

  const UserRole(this.id, this.label);

  final String id;
  final String label;

  bool get isStaff => this != UserRole.patient;

  static UserRole fromId(String? id) {
    return UserRole.values.firstWhere(
      (r) => r.id == id,
      orElse: () => UserRole.healthcareWorker,
    );
  }
}
