import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_widgets.dart';

/// The branded side of the welcome, login and sign-up screens: logo, name,
/// language pair and three key features over the brand gradient.
class BrandPanel extends StatelessWidget {
  const BrandPanel({super.key, this.compact = false});

  /// Smaller version used as a header on phones.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      decoration: const BoxDecoration(gradient: AppColors.brandGradient),
      child: Stack(
        children: [
          Positioned(top: -80, right: -60, child: _circle(240, 0.08)),
          Positioned(bottom: -90, left: -70, child: _circle(220, 0.06)),
          if (!compact) Positioned(top: 120, left: 40, child: _circle(70, 0.07)),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 32, vertical: compact ? 20 : 40),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(28),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.18),
                              blurRadius: 30,
                              offset: const Offset(0, 12),
                            ),
                          ],
                        ),
                        child: AppLogo(size: compact ? 64 : 88),
                      ),
                      SizedBox(height: compact ? 14 : 22),
                      Text(
                        'Clinic Translator',
                        textAlign: TextAlign.center,
                        style: (compact ? text.headlineSmall : text.headlineMedium)
                            ?.copyWith(color: Colors.white),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Helping healthcare workers and patients understand each other.',
                        textAlign: TextAlign.center,
                        style: text.bodyLarge?.copyWith(color: Colors.white.withValues(alpha: 0.9)),
                      ),
                      SizedBox(height: compact ? 14 : 20),
                      const _LanguagePair(),
                      if (!compact) ...[
                        const SizedBox(height: 36),
                        const _Feature(
                          icon: Icons.splitscreen_rounded,
                          title: 'One phone, two people',
                          body: 'Each person has their own side, in their own language.',
                        ),
                        const _Feature(
                          icon: Icons.record_voice_over_rounded,
                          title: 'Type, speak or listen',
                          body: 'AI translation with voice input and read-aloud.',
                        ),
                        const _Feature(
                          icon: Icons.wifi_off_rounded,
                          title: 'Works offline',
                          body: '120+ clinic phrases available without internet.',
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Widget _circle(double size, double alpha) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: alpha)),
      );
}

class _LanguagePair extends StatelessWidget {
  const _LanguagePair();

  @override
  Widget build(BuildContext context) {
    Widget chip(String label) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: Colors.white24),
          ),
          child: Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
        );
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        chip('English'),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 10),
          child: Icon(Icons.sync_alt_rounded, color: Colors.white),
        ),
        chip('Ikinyarwanda'),
      ],
    );
  }
}

class _Feature extends StatelessWidget {
  const _Feature({required this.icon, required this.title, required this.body});
  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
                const SizedBox(height: 2),
                Text(body, style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 13.5)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Two-column layout on wide screens: [form] on the left, brand on the right.
/// On phones the brand becomes a compact header above the form.
class AuthSplitLayout extends StatelessWidget {
  const AuthSplitLayout({super.key, required this.form, this.showBack = false});

  final Widget form;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 900;
    final scheme = Theme.of(context).colorScheme;
    final back = showBack && Navigator.of(context).canPop()
        ? Align(
            alignment: Alignment.topLeft,
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: IconButton(
                tooltip: 'Back',
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ),
          )
        : const SizedBox.shrink();

    final formPane = ColoredBox(
      color: scheme.surface,
      child: SafeArea(
        child: Stack(
          children: [
            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(28, 56, 28, 32),
                child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 420), child: form),
              ),
            ),
            back,
          ],
        ),
      ),
    );

    if (wide) {
      return Scaffold(
        body: Row(
          children: [
            Expanded(flex: 5, child: formPane),
            const Expanded(flex: 6, child: BrandPanel()),
          ],
        ),
      );
    }
    return Scaffold(body: formPane);
  }
}
