import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../navigation/app_router.dart';
import '../../providers/language_provider.dart';
import '../../providers/profile_provider.dart';
import '../../providers/theme_provider.dart';
import '../../services/translation_service.dart';
import '../../core/widgets/responsive.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();
    final lang = context.watch<LanguageProvider>();
    final isReviewer = context.watch<ProfileProvider>().profile?.isReviewer ?? false;
    final s = lang.strings;

    String modeLabel(ThemeMode m) => switch (m) {
          ThemeMode.light => 'Light',
          ThemeMode.dark => 'Dark',
          ThemeMode.system => 'System',
        };

    return Scaffold(
      appBar: AppBar(title: Text(s.t('settings'))),
      body: ResponsiveBody(maxWidth: 640, child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          _Group(title: 'Personalisation', children: [
            ListTile(
              leading: const Icon(Icons.palette_rounded),
              title: Text(s.t('appearance')),
              subtitle: Text('${modeLabel(theme.mode)} · ${AppColors.accents[theme.accentIndex].name}'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => Navigator.pushNamed(context, Routes.appearance),
            ),
            ListTile(
              leading: const Icon(Icons.translate_rounded),
              title: Text('${s.t('language')} & translation'),
              subtitle: Text(
                '${lang.interfaceLanguage.nativeName} · '
                '${lang.translationMode == TranslationMode.ai ? 'AI translation' : 'DEMO MODE'}',
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => Navigator.pushNamed(context, Routes.languageSettings),
            ),
          ]),
          _Group(title: 'Translations', children: [
            ListTile(
              leading: const Icon(Icons.flag_rounded),
              title: const Text('My translation reports'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => Navigator.pushNamed(context, Routes.myReports),
            ),
            if (isReviewer)
              ListTile(
                leading: const Icon(Icons.rate_review_rounded),
                title: const Text('Review reports'),
                subtitle: const Text('Approve corrections into the phrasebook'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.pushNamed(context, Routes.reviewReports),
              ),
          ]),
          _Group(title: 'Information', children: [
            ListTile(
              leading: const Icon(Icons.help_outline_rounded),
              title: Text(s.t('help')),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => Navigator.pushNamed(context, Routes.help),
            ),
            ListTile(
              leading: const Icon(Icons.privacy_tip_outlined),
              title: Text(s.t('privacy')),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => Navigator.pushNamed(context, Routes.privacy),
            ),
            ListTile(
              leading: const Icon(Icons.info_outline_rounded),
              title: Text(s.t('about')),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => Navigator.pushNamed(context, Routes.about),
            ),
          ]),
        ],
      )),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
            child: Text(
              title.toUpperCase(),
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    letterSpacing: 1,
                    fontWeight: FontWeight.w800,
                    color: Theme.of(context).colorScheme.primary,
                  ),
            ),
          ),
          Card(child: Column(children: children)),
        ],
      ),
    );
  }
}
