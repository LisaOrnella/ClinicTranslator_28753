import '../core/constants/languages.dart';
import '../core/utils/date_format.dart';

enum ReportCategory {
  incorrectMeaning('incorrect_meaning', 'Incorrect meaning'),
  missingInformation('missing_information', 'Missing information'),
  incorrectMedicalTerm('incorrect_medical_term', 'Incorrect medical term'),
  grammarIssue('grammar_issue', 'Grammar issue'),
  other('other', 'Other');

  const ReportCategory(this.id, this.label);
  final String id;
  final String label;

  static ReportCategory fromId(String? id) =>
      ReportCategory.values.firstWhere((c) => c.id == id, orElse: () => ReportCategory.other);
}

enum ReportStatus {
  pending,
  approved,
  rejected;

  static ReportStatus fromName(String? name) =>
      ReportStatus.values.firstWhere((s) => s.name == name, orElse: () => ReportStatus.pending);
}

/// A user's report that a translation was wrong. Reports are never trusted
/// automatically: a reviewer must approve one before it reaches the phrasebook.
class TranslationReport {
  const TranslationReport({
    required this.id,
    required this.reporterId,
    required this.sourceLanguage,
    required this.targetLanguage,
    required this.originalText,
    required this.translatedText,
    required this.category,
    required this.createdAt,
    this.reporterName = '',
    this.suggestedCorrection,
    this.explanation,
    this.status = ReportStatus.pending,
    this.conversationId,
    this.reviewedBy,
    this.reviewedAt,
    this.reviewNote,
  });

  final String id;
  final String reporterId;
  final String reporterName;
  final AppLanguage sourceLanguage;
  final AppLanguage targetLanguage;
  final String originalText;
  final String translatedText;
  final String? suggestedCorrection;
  final ReportCategory category;
  final String? explanation;
  final ReportStatus status;
  final String? conversationId;
  final DateTime createdAt;
  final String? reviewedBy;
  final DateTime? reviewedAt;
  final String? reviewNote;

  String get languagePair => '${sourceLanguage.shortLabel} → ${targetLanguage.shortLabel}';

  Map<String, dynamic> toMap() => {
        'reporterId': reporterId,
        'reporterName': reporterName,
        'sourceLanguage': sourceLanguage.code,
        'targetLanguage': targetLanguage.code,
        'originalText': originalText,
        'translatedText': translatedText,
        'suggestedCorrection': suggestedCorrection,
        'category': category.id,
        'explanation': explanation,
        'status': status.name,
        'conversationId': conversationId,
        'createdAt': createdAt,
      };

  factory TranslationReport.fromMap(String id, Map<String, dynamic> map) {
    return TranslationReport(
      id: id,
      reporterId: map['reporterId'] as String? ?? '',
      reporterName: map['reporterName'] as String? ?? '',
      sourceLanguage: AppLanguage.fromCode(map['sourceLanguage'] as String?),
      targetLanguage: AppLanguage.fromCode(map['targetLanguage'] as String?),
      originalText: map['originalText'] as String? ?? '',
      translatedText: map['translatedText'] as String? ?? '',
      suggestedCorrection: map['suggestedCorrection'] as String?,
      category: ReportCategory.fromId(map['category'] as String?),
      explanation: map['explanation'] as String?,
      status: ReportStatus.fromName(map['status'] as String?),
      conversationId: map['conversationId'] as String?,
      createdAt: DateFormatter.read(map['createdAt']) ?? DateTime.now(),
      reviewedBy: map['reviewedBy'] as String?,
      reviewedAt: DateFormatter.read(map['reviewedAt']),
      reviewNote: map['reviewNote'] as String?,
    );
  }
}
