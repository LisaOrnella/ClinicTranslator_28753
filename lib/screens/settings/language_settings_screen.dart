import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/languages.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_widgets.dart';
import '../../providers/language_provider.dart';
import '../../providers/translator_provider.dart';
import '../../services/translation_service.dart';
import '../../core/widgets/responsive.dart';

class LanguageSettingsScreen extends StatelessWidget {
  const LanguageSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Language & translation')),
      body: ResponsiveBody(maxWidth: 640, child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Text('App language', style: text.titleSmall),
          const SizedBox(height: 4),
          Text('Menus and main labels. The translator always shows each person their own language.',
              style: text.bodySmall),
          const SizedBox(height: 10),
          SegmentedButton<AppLanguage>(
            segments: AppLanguage.values.map((l) => ButtonSegment(value: l, label: Text(l.nativeName))).toList(),
            selected: {lang.interfaceLanguage},
            onSelectionChanged: (s) => lang.setInterfaceLanguage(s.first),
          ),
          const SizedBox(height: 24),
          Text('Healthcare worker speaks', style: text.titleSmall),
          const SizedBox(height: 4),
          Text('The patient side automatically uses the other language.', style: text.bodySmall),
          const SizedBox(height: 10),
          SegmentedButton<AppLanguage>(
            segments: AppLanguage.values.map((l) => ButtonSegment(value: l, label: Text(l.nativeName))).toList(),
            selected: {lang.staffLanguage},
            onSelectionChanged: (s) {
              lang.setStaffLanguage(s.first);
              context.read<TranslatorProvider>().setStaffLanguage(s.first);
            },
          ),
          const SizedBox(height: 24),
          Text('Translation engine', style: text.titleSmall),
          const SizedBox(height: 10),
          _EngineOption(
            selected: lang.translationMode == TranslationMode.ai,
            icon: Icons.auto_awesome_rounded,
            color: AppColors.brandBlue,
            title: 'AI translation (recommended)',
            body: 'Any sentence is translated by Gemini through the secure translateText Cloud Function. '
                'Needs internet and the deployed backend (see README).',
            onTap: () => lang.setTranslationMode(TranslationMode.ai),
          ),
          const SizedBox(height: 10),
          _EngineOption(
            selected: lang.translationMode == TranslationMode.demo,
            icon: Icons.science_rounded,
            color: AppColors.warning,
            title: 'DEMO MODE',
            body: 'No AI. Only sentences that exactly match the phrasebook are translated. '
                'Use this to practise the flow before the backend is deployed.',
            onTap: () => lang.setTranslationMode(TranslationMode.demo),
          ),
          const SizedBox(height: 8),
          Text(
            'In both modes, sentences that exactly match the phrasebook are translated '
            'instantly and offline, and are labelled "Phrasebook".',
            style: text.bodySmall,
          ),
          const SizedBox(height: 24),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.volume_up_rounded),
                  title: const Text('Read translations aloud'),
                  value: lang.autoSpeak,
                  onChanged: lang.setAutoSpeak,
                ),
                SwitchListTile(
                  secondary: const Icon(Icons.screen_rotation_alt_rounded),
                  title: const Text('Face-to-face mode'),
                  value: lang.faceToFace,
                  onChanged: lang.setFaceToFace,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const DisclaimerBanner(),
        ],
      )),
    );
  }
}

class _EngineOption extends StatelessWidget {
  const _EngineOption({
    required this.selected,
    required this.icon,
    required this.color,
    required this.title,
    required this.body,
    required this.onTap,
  });

  final bool selected;
  final IconData icon;
  final Color color;
  final String title;
  final String body;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? color.withValues(alpha: 0.08) : Theme.of(context).colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: selected ? color : Theme.of(context).dividerColor, width: selected ? 2 : 1),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleSmall),
                    const SizedBox(height: 4),
                    Text(body, style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
              Icon(selected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded, color: color),
            ],
          ),
        ),
      ),
    );
  }
}
