import 'package:flutter/foundation.dart';

import '../core/utils/error_messages.dart';
import '../models/translation_report.dart';
import '../services/report_service.dart';
import 'safe_notifier.dart';

/// Submitting translation reports, and the reviewer's approve/reject actions.
/// Screens use the stream getters with StreamBuilder for live lists.
class ReportProvider extends ChangeNotifier with SafeNotifier {
  ReportProvider(this._service);

  final ReportService _service;
  bool _busy = false;

  bool get isBusy => _busy;

  Stream<List<TranslationReport>> mine(String uid) => _service.watchMine(uid);
  Stream<List<TranslationReport>> byStatus(ReportStatus status) => _service.watchByStatus(status);

  Future<String?> submit(TranslationReport report) =>
      _run(() => _service.submit(report));

  Future<String?> approve({
    required TranslationReport report,
    required String reviewerId,
    required String english,
    required String kinyarwanda,
    required String category,
    String? note,
  }) {
    return _run(() => _service.approve(
          report: report,
          reviewerId: reviewerId,
          english: english,
          kinyarwanda: kinyarwanda,
          category: category,
          note: note,
        ));
  }

  Future<String?> reject({required TranslationReport report, required String reviewerId, String? note}) {
    return _run(() => _service.reject(report: report, reviewerId: reviewerId, note: note));
  }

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
}
