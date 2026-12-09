import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/app_widgets.dart';
import '../../models/translation_report.dart';
import '../../navigation/app_router.dart';
import '../../providers/auth_provider.dart';
import '../../providers/conversation_provider.dart';
import '../../providers/profile_provider.dart';
import '../../providers/report_provider.dart';
import '../../providers/translator_provider.dart';
import '../../core/widgets/responsive.dart';

class ReportTranslationScreen extends StatefulWidget {
  const ReportTranslationScreen({super.key, required this.args});
  final ReportArgs args;

  @override
  State<ReportTranslationScreen> createState() => _ReportTranslationScreenState();
}

class _ReportTranslationScreenState extends State<ReportTranslationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _correction = TextEditingController();
  final _explanation = TextEditingController();
  ReportCategory? _category;
  String? _error;

  @override
  void dispose() {
    _correction.dispose();
    _explanation.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_category == null) {
      setState(() => _error = 'Choose what is wrong with the translation.');
      return;
    }
    if (!_formKey.currentState!.validate()) return;
    final uid = context.read<AuthProvider>().uid;
    if (uid == null) return;
    final m = widget.args.message;
    final report = TranslationReport(
      id: '',
      reporterId: uid,
      reporterName: context.read<ProfileProvider>().profile?.fullName ?? '',
      sourceLanguage: m.sourceLanguage,
      targetLanguage: m.targetLanguage,
      originalText: m.originalText,
      translatedText: m.translatedText ?? '',
      suggestedCorrection: _correction.text.trim().isEmpty ? null : _correction.text.trim(),
      category: _category!,
      explanation: _explanation.text.trim().isEmpty ? null : _explanation.text.trim(),
      conversationId: widget.args.conversationId,
      createdAt: DateTime.now(),
    );
    final error = await context.read<ReportProvider>().submit(report);
    if (!mounted) return;
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    final translator = context.read<TranslatorProvider>();
    if (translator.byId(m.id) != null) {
      translator.markReported(m.id);
    } else if (widget.args.conversationId != null) {
      context
          .read<ConversationProvider>()
          .service
          .markMessageReported(widget.args.conversationId!, m.id)
          .catchError((_) {});
    }
    showAppSnack(context, 'Thank you. A reviewer will check this translation.', type: SnackType.success);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.args.message;
    final busy = context.watch<ReportProvider>().isBusy;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Report translation')),
      body: ResponsiveBody(maxWidth: 640, child: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            Text(
              'Help make translations safer. Reports are checked by a reviewer before anything changes.',
              style: text.bodyMedium,
            ),
            const SizedBox(height: 16),
            _TextBlock(label: 'Original (${m.sourceLanguage.englishName})', text: m.originalText),
            const SizedBox(height: 8),
            _TextBlock(
              label: 'Translation (${m.targetLanguage.englishName})',
              text: m.translatedText ?? '',
              color: AppColors.danger,
            ),
            const SizedBox(height: 20),
            Text('What is wrong?', style: text.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ReportCategory.values
                  .map((c) => ChoiceChip(
                        label: Text(c.label),
                        selected: _category == c,
                        onSelected: (_) => setState(() {
                          _category = c;
                          _error = null;
                        }),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _correction,
              maxLines: 3,
              maxLength: 1000,
              decoration: InputDecoration(
                labelText: 'Correct translation (optional)',
                helperText: 'Write how it should be said in ${m.targetLanguage.englishName}.',
              ),
              validator: (v) => Validators.maxLength(v, 1000, field: 'Correction'),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _explanation,
              maxLines: 3,
              maxLength: 500,
              decoration: const InputDecoration(
                labelText: 'Explanation (optional)',
                helperText: 'Do not include patient names or personal details.',
              ),
              validator: (v) => Validators.maxLength(v, 500, field: 'Explanation'),
            ),
            const SizedBox(height: 16),
            if (_error != null) ...[ErrorBox(message: _error!), const SizedBox(height: 12)],
            PrimaryButton(label: 'Send report', icon: Icons.flag_rounded, loading: busy, onPressed: _submit),
          ],
        ),
      )),
    );
  }
}

class _TextBlock extends StatelessWidget {
  const _TextBlock({required this.label, required this.text, this.color});
  final String label;
  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? Theme.of(context).colorScheme.primary;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(14),
        border: Border(left: BorderSide(color: c, width: 3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: c, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          SelectableText(text, style: Theme.of(context).textTheme.bodyLarge),
        ],
      ),
    );
  }
}
