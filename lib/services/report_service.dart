import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/languages.dart';
import '../models/translation_report.dart';

/// Translation reports live at translationReports/{id}. Reviewers approve or
/// reject them; approval also adds a corrected pair to the `phrasebook`
/// collection, in the same atomic batch.
class ReportService {
  ReportService({FirebaseFirestore? db}) : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _reports => _db.collection('translationReports');

  Future<void> submit(TranslationReport report) {
    return _reports.add({...report.toMap(), 'createdAt': FieldValue.serverTimestamp()});
  }

  Stream<List<TranslationReport>> watchMine(String uid) {
    return _reports
        .where('reporterId', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(_toList);
  }

  /// Reviewer queue. The security rules only allow reviewers to run this.
  Stream<List<TranslationReport>> watchByStatus(ReportStatus status) {
    return _reports
        .where('status', isEqualTo: status.name)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(_toList);
  }

  List<TranslationReport> _toList(QuerySnapshot<Map<String, dynamic>> s) =>
      s.docs.map((d) => TranslationReport.fromMap(d.id, d.data())).toList();

  /// Approves a report and publishes the reviewed pair to the phrasebook.
  Future<void> approve({
    required TranslationReport report,
    required String reviewerId,
    required String english,
    required String kinyarwanda,
    required String category,
    String? note,
  }) async {
    final batch = _db.batch();
    final phraseRef = _db.collection('phrasebook').doc();
    batch.set(phraseRef, {
      'english': english.trim(),
      'kinyarwanda': kinyarwanda.trim(),
      'category': category,
      'explanation': 'Community correction approved by a reviewer.',
      'reportId': report.id,
      'approvedBy': reviewerId,
      'createdAt': FieldValue.serverTimestamp(),
    });
    batch.update(_reports.doc(report.id), {
      'status': ReportStatus.approved.name,
      'reviewedBy': reviewerId,
      'reviewedAt': FieldValue.serverTimestamp(),
      'reviewNote': note,
      'phraseId': phraseRef.id,
    });
    await batch.commit();
  }

  Future<void> reject({
    required TranslationReport report,
    required String reviewerId,
    String? note,
  }) {
    return _reports.doc(report.id).update({
      'status': ReportStatus.rejected.name,
      'reviewedBy': reviewerId,
      'reviewedAt': FieldValue.serverTimestamp(),
      'reviewNote': note,
    });
  }

  /// Puts each side of a report into English / Kinyarwanda order.
  static (String english, String kinyarwanda) pairOf(TranslationReport r) {
    final corrected = (r.suggestedCorrection?.trim().isNotEmpty ?? false)
        ? r.suggestedCorrection!.trim()
        : r.translatedText;
    return r.sourceLanguage == AppLanguage.english
        ? (r.originalText, corrected)
        : (corrected, r.originalText);
  }
}
