import 'package:flutter/material.dart';

import '../../core/widgets/app_widgets.dart';
import 'brand_panel.dart';

/// Shared layout for the login, sign-up and password-reset screens:
/// form on the left, brand panel on the right (wide screens), form only on phones.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final wide = MediaQuery.sizeOf(context).width >= 900;
    return AuthSplitLayout(
      showBack: true,
      form: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The brand panel already shows the logo on wide screens.
          if (!wide) ...[
            const Align(alignment: Alignment.centerLeft, child: AppLogo(size: 48)),
            const SizedBox(height: 20),
          ],
          Text(title, style: text.headlineMedium),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: text.bodyLarge?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 28),
          child,
        ],
      ),
    );
  }
}
