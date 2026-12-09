import 'package:flutter/material.dart';

import '../../core/config/app_config.dart';
import '../../core/widgets/app_widgets.dart';
import '../../navigation/app_router.dart';
import '../../core/widgets/responsive.dart';

/// Shown when Firebase has not been configured yet, instead of crashing.
class FirebaseSetupScreen extends StatelessWidget {
  const FirebaseSetupScreen({super.key, this.error});
  final String? error;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: ResponsiveBody(maxWidth: 640, child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const Align(alignment: Alignment.centerLeft, child: AppLogo(size: 56)),
            const SizedBox(height: 20),
            Text('Connect Firebase to continue', style: text.headlineSmall),
            const SizedBox(height: 8),
            Text(
              'Sign-in, saved conversations and AI translation need the '
              '"${AppConfig.firebaseProjectId}" Firebase project. The offline '
              'phrasebook already works.',
              style: text.bodyMedium,
            ),
            const SizedBox(height: 20),
            const _Step(n: 1, text: 'Install the FlutterFire CLI:\ndart pub global activate flutterfire_cli'),
            const _Step(
              n: 2,
              text: 'In the project folder run:\nflutterfire configure --project=clinictranslator-e6c91 --platforms=android',
            ),
            const _Step(n: 3, text: 'Stop the app completely and run it again.'),
            const SizedBox(height: 8),
            if (error != null)
              ExpansionTile(
                tilePadding: EdgeInsets.zero,
                title: const Text('Technical details'),
                children: [SelectableText(error!, style: text.bodySmall)],
              ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () => Navigator.pushNamed(context, Routes.phrasebook),
              icon: const Icon(Icons.menu_book_rounded),
              label: const Text('Open offline phrasebook'),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () => Navigator.pushNamed(context, Routes.help),
              icon: const Icon(Icons.help_outline_rounded),
              label: const Text('Help'),
            ),
          ],
        ),
      )),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.n, required this.text});
  final int n;
  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 14,
            backgroundColor: scheme.primaryContainer,
            child: Text('$n', style: TextStyle(color: scheme.onPrimaryContainer, fontWeight: FontWeight.w800)),
          ),
          const SizedBox(width: 12),
          Expanded(child: SelectableText(text)),
        ],
      ),
    );
  }
}
