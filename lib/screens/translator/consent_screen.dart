import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/constants/languages.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/app_widgets.dart';
import '../../providers/auth_provider.dart';
import '../../providers/translator_provider.dart';
import '../../core/widgets/responsive.dart';

/// Both people must agree before a transcript is saved. The explanation is
/// shown in both languages, and each person ticks their own box.
class ConsentScreen extends StatefulWidget {
  const ConsentScreen({super.key});

  @override
  State<ConsentScreen> createState() => _ConsentScreenState();
}

class _ConsentScreenState extends State<ConsentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  bool _staff = false;
  bool _patient = false;
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final uid = context.read<AuthProvider>().uid;
    if (uid == null) return;
    final translator = context.read<TranslatorProvider>();
    final error = await translator.saveWithConsent(
      ownerId: uid,
      title: _title.text,
      staffConsented: _staff,
      patientConsented: _patient,
    );
    if (!mounted) return;
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    await _showReference(translator.savedConversation!.referenceCode);
    if (mounted) Navigator.pop(context);
  }

  Future<void> _showReference(String code) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.verified_rounded, color: AppColors.success, size: 40),
        title: const Text('Conversation saved'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Give this reference code to the patient. Either of you can use it later to find and delete the conversation.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            const Text(
              'Ikiganiro cyabitswe. Bika iyi kode: ushobora kuyikoresha usaba ko gisibwa.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.patientSide, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 16),
            SelectableText(
              code,
              style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w800, letterSpacing: 6),
            ),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: () => Clipboard.setData(ClipboardData(text: code)),
            icon: const Icon(Icons.copy_rounded),
            label: const Text('Copy'),
          ),
          FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Done')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final translator = context.watch<TranslatorProvider>();
    final text = Theme.of(context).textTheme;
    final count = translator.messages.where((m) => m.isDone).length;
    final patientRw = translator.patientLanguage == AppLanguage.kinyarwanda;

    return Scaffold(
      appBar: AppBar(title: const Text('Save with consent')),
      body: ResponsiveBody(maxWidth: 640, child: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            const EmptyIllustration(icon: Icons.handshake_rounded, size: 84),
            const SizedBox(height: 16),
            Text('Do you both agree to save this conversation?', style: text.titleLarge, textAlign: TextAlign.center),
            const SizedBox(height: 20),
            _ExplainCard(
              title: 'English',
              lines: [
                'What is saved: the $count translated messages (text only), the time, and the two languages. No audio and no names are saved.',
                'Why: so the healthcare worker can review what was said, and to improve translations.',
                'Saving is optional. Saying no does not change the care you receive.',
                'Either of you can ask to delete it at any time using the reference code.',
              ],
            ),
            const SizedBox(height: 12),
            const _ExplainCard(
              title: 'Ikinyarwanda',
              lines: [
                'Ibibikwa: ubutumwa bwanditse bwasobanuwe, igihe, n\'indimi zombi. Nta majwi cyangwa amazina abikwa.',
                'Impamvu: kugira ngo umuganga asubire kureba ibyavuzwe, no kunoza ubusobanuro.',
                'Kubika si itegeko. Kwanga ntibihindura uko uvurwa.',
                'Buri wese ashobora gusaba ko gisibwa igihe icyo ari cyo cyose, akoresheje kode azahabwa.',
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _title,
              maxLength: 60,
              decoration: const InputDecoration(
                labelText: 'Title (optional)',
                hintText: 'e.g. Outpatient consultation',
                helperText: 'Do not write the patient\'s name or other personal details.',
              ),
              validator: (v) => Validators.maxLength(v, 60, field: 'Title'),
            ),
            const SizedBox(height: 8),
            _ConsentTile(
              value: _staff,
              color: AppColors.staffSide,
              title: 'Healthcare worker: I agree to save this conversation.',
              onChanged: (v) => setState(() => _staff = v),
            ),
            const SizedBox(height: 8),
            _ConsentTile(
              value: _patient,
              color: AppColors.patientSide,
              title: patientRw
                  ? 'Umurwayi: Nemeye ko iki kiganiro kibikwa.'
                  : 'Patient: I agree to save this conversation.',
              subtitle: patientRw ? 'Patient: I agree to save this conversation.' : null,
              onChanged: (v) => setState(() => _patient = v),
            ),
            const SizedBox(height: 16),
            if (_error != null) ...[ErrorBox(message: _error!), const SizedBox(height: 12)],
            PrimaryButton(
              label: 'Save conversation',
              icon: Icons.save_rounded,
              loading: translator.isSaving,
              onPressed: _staff && _patient ? _save : null,
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: () {
                showAppSnack(context, 'Not saved. Nothing was stored.');
                Navigator.pop(context);
              },
              child: const Text('Do not save  ·  Ntibibikwe'),
            ),
          ],
        ),
      )),
    );
  }
}

class _ExplainCard extends StatelessWidget {
  const _ExplainCard({required this.title, required this.lines});
  final String title;
  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            for (final line in lines)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 4),
                      child: Icon(Icons.circle, size: 6),
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: Text(line, style: Theme.of(context).textTheme.bodyMedium)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ConsentTile extends StatelessWidget {
  const _ConsentTile({
    required this.value,
    required this.color,
    required this.title,
    required this.onChanged,
    this.subtitle,
  });

  final bool value;
  final Color color;
  final String title;
  final String? subtitle;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: value ? color.withValues(alpha: 0.10) : Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: value ? color : Theme.of(context).dividerColor),
      ),
      child: CheckboxListTile(
        value: value,
        activeColor: color,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: subtitle == null ? null : Text(subtitle!),
        onChanged: (v) => onChanged(v ?? false),
      ),
    );
  }
}
