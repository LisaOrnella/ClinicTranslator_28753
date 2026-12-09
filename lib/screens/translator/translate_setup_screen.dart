import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/languages.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_widgets.dart';
import '../../navigation/app_router.dart';
import '../../providers/language_provider.dart';
import '../../providers/translator_provider.dart';
import '../../services/translation_service.dart';

/// "Translate" tab: choose which language each person uses, then start.
class TranslateSetupScreen extends StatelessWidget {
  const TranslateSetupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final translator = context.watch<TranslatorProvider>();
    final lang = context.watch<LanguageProvider>();
    final text = Theme.of(context).textTheme;
    final turns = translator.messages.length;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          Text('Start a conversation', style: text.headlineMedium),
          const SizedBox(height: 4),
          Text(
            'Choose the language of each person. You can swap at any time.',
            style: text.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 20),
          _SideCard(
            speaker: Speaker.staff,
            language: translator.staffLanguage,
            color: AppColors.staffSide,
            onChanged: (l) {
              translator.setStaffLanguage(l);
              lang.setStaffLanguage(l);
            },
          ),
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: IconButton.filledTonal(
                tooltip: 'Swap languages',
                onPressed: () {
                  translator.swapLanguages();
                  lang.setStaffLanguage(translator.staffLanguage);
                },
                icon: const Icon(Icons.swap_vert_rounded),
              ),
            ),
          ),
          _SideCard(
            speaker: Speaker.patient,
            language: translator.patientLanguage,
            color: AppColors.patientSide,
            onChanged: (l) {
              translator.setStaffLanguage(l.other);
              lang.setStaffLanguage(l.other);
            },
          ),
          const SizedBox(height: 20),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.screen_rotation_alt_rounded),
                  title: const Text('Face-to-face mode'),
                  subtitle: const Text('Turns the patient\'s half upside down when you sit opposite each other.'),
                  value: lang.faceToFace,
                  onChanged: lang.setFaceToFace,
                ),
                const Divider(indent: 16, endIndent: 16),
                SwitchListTile(
                  secondary: const Icon(Icons.volume_up_rounded),
                  title: const Text('Read translations aloud'),
                  subtitle: const Text('Plays each new translation automatically when the phone has that voice.'),
                  value: lang.autoSpeak,
                  onChanged: lang.setAutoSpeak,
                ),
                const Divider(indent: 16, endIndent: 16),
                ListTile(
                  leading: Icon(
                    lang.translationMode == TranslationMode.ai ? Icons.auto_awesome_rounded : Icons.science_rounded,
                  ),
                  title: Text(lang.translationMode == TranslationMode.ai ? 'AI translation' : 'DEMO MODE'),
                  subtitle: Text(
                    lang.translationMode == TranslationMode.ai
                        ? 'Free text is translated by AI through the secure backend.'
                        : 'Only phrasebook sentences are translated. No AI is used.',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.pushNamed(context, Routes.languageSettings),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          if (turns > 0) ...[
            PrimaryButton(
              label: 'Continue conversation ($turns messages)',
              icon: Icons.play_arrow_rounded,
              onPressed: () => Navigator.pushNamed(context, Routes.translator),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () async {
                final ok = await confirmDialog(
                  context,
                  title: 'Start a new conversation?',
                  message: translator.isSaved
                      ? 'The current conversation is saved in History.'
                      : 'The current conversation has not been saved and will be cleared.',
                  confirmLabel: 'Start new',
                );
                if (ok && context.mounted) {
                  translator.clear();
                  Navigator.pushNamed(context, Routes.translator);
                }
              },
              icon: const Icon(Icons.add_comment_rounded),
              label: const Text('Start new conversation'),
            ),
          ] else
            PrimaryButton(
              label: 'Start translation',
              icon: Icons.forum_rounded,
              onPressed: () => Navigator.pushNamed(context, Routes.translator),
            ),
          const SizedBox(height: 24),
          Text('How it works', style: text.titleMedium),
          const SizedBox(height: 10),
          const _Step(icon: Icons.keyboard_alt_rounded, title: 'Type or speak', body: 'Each person uses their own half of the screen, in their own language.'),
          const _Step(icon: Icons.translate_rounded, title: 'Read or listen', body: 'The translation appears on the other half. Tap Listen to hear it.'),
          const _Step(icon: Icons.fact_check_rounded, title: 'Confirm what matters', body: 'Use Check meaning for doses, allergies and instructions. Report anything wrong.'),
          const _Step(icon: Icons.verified_user_rounded, title: 'Save only with consent', body: 'Nothing is stored until both people agree.'),
          const SizedBox(height: 12),
          const DisclaimerBanner(),
        ],
      ),
    );
  }
}

class _SideCard extends StatelessWidget {
  const _SideCard({required this.speaker, required this.language, required this.color, required this.onChanged});

  final Speaker speaker;
  final AppLanguage language;
  final Color color;
  final ValueChanged<AppLanguage> onChanged;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(14)),
              child: Icon(speaker == Speaker.staff ? Icons.medical_services_rounded : Icons.person_rounded, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    speaker == Speaker.staff ? 'Healthcare worker' : 'Patient',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 8),
                  SegmentedButton<AppLanguage>(
                    showSelectedIcon: false,
                    segments: AppLanguage.values
                        .map((l) => ButtonSegment(value: l, label: Text(l.nativeName)))
                        .toList(),
                    selected: {language},
                    onSelectionChanged: (s) => onChanged(s.first),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.icon, required this.title, required this.body});
  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleSmall),
                Text(body, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
