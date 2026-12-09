import 'package:flutter/material.dart';

import '../../navigation/app_router.dart';
import '../authentication/brand_panel.dart';

/// First screen for signed-out users. Wide screens: actions on the left,
/// brand on the right. Phones: compact brand header with actions below.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 900;
    if (wide) return const AuthSplitLayout(form: _WelcomeActions());

    return Scaffold(
      body: Column(
        children: [
          const Expanded(flex: 5, child: BrandPanel(compact: true)),
          Expanded(
            flex: 4,
            child: SafeArea(
              top: false,
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: const _WelcomeActions(),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WelcomeActions extends StatelessWidget {
  const _WelcomeActions();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('Welcome', style: text.headlineMedium),
        const SizedBox(height: 6),
        Text(
          'Murakaza neza. Create an account or log in to start.',
          style: text.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 28),
        FilledButton(
          onPressed: () => Navigator.pushNamed(context, Routes.login),
          child: const Text('Log in'),
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: () => Navigator.pushNamed(context, Routes.signup),
          child: const Text('Create account'),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            const Expanded(child: Divider()),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text('or', style: text.bodySmall),
            ),
            const Expanded(child: Divider()),
          ],
        ),
        const SizedBox(height: 8),
        TextButton.icon(
          onPressed: () => Navigator.pushNamed(context, Routes.phrasebook),
          icon: const Icon(Icons.wifi_off_rounded, size: 18),
          label: const Text('Open offline phrasebook'),
        ),
      ],
    );
  }
}
