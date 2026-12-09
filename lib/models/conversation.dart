import '../core/constants/languages.dart';
import '../core/utils/date_format.dart';

/// Version of the consent wording. Stored with each conversation so we know
/// exactly what people agreed to.
const String kConsentVersion = '2026-11-v1';

/// A saved conversation transcript. Only created after both people consent.
class Conversation {
  const Conversation({
    required this.id,
    required this.ownerId,
    required this.title,
    required this.staffLanguage,
    required this.patientLanguage,
    required this.referenceCode,
    required this.createdAt,
    required this.updatedAt,
    this.messageCount = 0,
    this.preview = '',
    this.staffConsented = true,
    this.patientConsented = true,
    this.consentVersion = kConsentVersion,
  });

  final String id;
  final String ownerId;
  final String title;
  final AppLanguage staffLanguage;
  final AppLanguage patientLanguage;

  /// Short code shown to the patient so they can later ask for deletion.
  final String referenceCode;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int messageCount;
  final String preview;
  final bool staffConsented;
  final bool patientConsented;
  final String consentVersion;

  Map<String, dynamic> toMap() => {
        'ownerId': ownerId,
        'title': title,
        'staffLanguage': staffLanguage.code,
        'patientLanguage': patientLanguage.code,
        'referenceCode': referenceCode,
        'createdAt': createdAt,
        'updatedAt': updatedAt,
        'messageCount': messageCount,
        'preview': preview,
        'consent': {
          'staff': staffConsented,
          'patient': patientConsented,
          'version': consentVersion,
          'at': createdAt,
        },
      };

  factory Conversation.fromMap(String id, Map<String, dynamic> map) {
    final consent = (map['consent'] as Map?)?.cast<String, dynamic>() ?? const {};
    final created = DateFormatter.read(map['createdAt']) ?? DateTime.now();
    return Conversation(
      id: id,
      ownerId: map['ownerId'] as String? ?? '',
      title: map['title'] as String? ?? 'Conversation',
      staffLanguage: AppLanguage.fromCode(map['staffLanguage'] as String?),
      patientLanguage: AppLanguage.fromCode(map['patientLanguage'] as String? ?? 'rw'),
      referenceCode: map['referenceCode'] as String? ?? '',
      createdAt: created,
      updatedAt: DateFormatter.read(map['updatedAt']) ?? created,
      messageCount: (map['messageCount'] as num?)?.toInt() ?? 0,
      preview: map['preview'] as String? ?? '',
      staffConsented: consent['staff'] as bool? ?? false,
      patientConsented: consent['patient'] as bool? ?? false,
      consentVersion: consent['version'] as String? ?? kConsentVersion,
    );
  }
}
