import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/date_format.dart';
import '../../core/widgets/app_widgets.dart';
import '../../models/translation_report.dart';

/// Summary of one translation report.
class ReportCard extends StatelessWidget {
  const ReportCard({super.key, required this.report, this.actions});

  final TranslationReport report;
  final Widget? actions;

  @override
  Widget build(BuildContext context) {
    final r = report;
    final text = Theme.of(context).textTheme;
    final statusColor = switch (r.status) {
      ReportStatus.pending => AppColors.warning,
      ReportStatus.approved => AppColors.success,
      ReportStatus.rejected => AppColors.slate,
    };

    Widget block(String label, String value, Color color) => Container(
          width: double.infinity,
          margin: const EdgeInsets.only(top: 8),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.07),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: text.labelSmall?.copyWith(color: color, fontWeight: FontWeight.w700)),
              const SizedBox(height: 2),
              Text(value, style: text.bodyMedium),
            ],
          ),
        );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                Pill(label: r.status.name.toUpperCase(), color: statusColor),
                Pill(label: r.category.label, color: AppColors.danger, icon: Icons.flag_rounded),
                Pill(label: r.languagePair, color: AppColors.brandBlue),
                Pill(label: DateFormatter.friendly(r.createdAt), color: AppColors.slate),
              ],
            ),
            block('Original', r.originalText, AppColors.brandBlue),
            block('Translation', r.translatedText, AppColors.danger),
            if (r.suggestedCorrection != null) block('Suggested correction', r.suggestedCorrection!, AppColors.success),
            if (r.explanation != null) block('Explanation', r.explanation!, AppColors.slate),
            if (r.reviewNote != null && r.reviewNote!.isNotEmpty) block('Reviewer note', r.reviewNote!, statusColor),
            if (r.reporterName.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text('Reported by ${r.reporterName}', style: text.bodySmall),
            ],
            if (actions != null) ...[const SizedBox(height: 10), actions!],
          ],
        ),
      ),
    );
  }
}
