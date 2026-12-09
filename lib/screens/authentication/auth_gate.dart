import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/state_views.dart';
import '../../navigation/main_shell.dart';
import '../../providers/auth_provider.dart';
import '../onboarding/welcome_screen.dart';

/// Shows the main app when signed in and the welcome screen otherwise.
/// Firebase keeps the session, so users stay logged in between launches.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final status = context.select<AuthProvider, AuthStatus>((a) => a.status);
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 350),
      child: switch (status) {
        AuthStatus.unknown => const Scaffold(key: ValueKey('loading'), body: LoadingView()),
        AuthStatus.signedOut => const WelcomeScreen(key: ValueKey('welcome')),
        AuthStatus.signedIn => const MainShell(key: ValueKey('shell')),
      },
    );
  }
}
