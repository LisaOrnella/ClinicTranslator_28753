import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/pref_keys.dart';
import '../../core/theme/app_colors.dart';
import '../../navigation/app_router.dart';

class _OnboardingPage {
  const _OnboardingPage({
    required this.title,
    required this.kinyarwanda,
    required this.body,
    required this.icon,
    required this.secondaryIcons,
    required this.colors,
  });

  final String title;
  final String kinyarwanda;
  final String body;
  final IconData icon;
  final List<IconData> secondaryIcons;
  final List<Color> colors;
}

const _pages = [
  _OnboardingPage(
    title: 'Break language barriers in care',
    kinyarwanda: 'Kuvugana nta mbogamizi y\'ururimi',
    body: 'A nurse and a patient with no shared language can talk through one phone, in English and Kinyarwanda.',
    icon: Icons.local_hospital_rounded,
    secondaryIcons: [Icons.favorite_rounded, Icons.translate_rounded],
    colors: [Color(0xFF1D5FD1), Color(0xFF0FA3A3)],
  ),
  _OnboardingPage(
    title: 'Two sides, turn by turn',
    kinyarwanda: 'Impande ebyiri, umwe nyuma y\'undi',
    body: 'Each person has their own half of the screen. The app shows whose turn it is and translates every message to the other side.',
    icon: Icons.splitscreen_rounded,
    secondaryIcons: [Icons.person_rounded, Icons.medical_services_rounded],
    colors: [Color(0xFF4F46E5), Color(0xFF1D5FD1)],
  ),
  _OnboardingPage(
    title: 'Type, speak or listen',
    kinyarwanda: 'Andika, vuga cyangwa wumve',
    body: 'Both people can type or speak, then review the text before sending. Translations can be read aloud where the phone has a voice.',
    icon: Icons.record_voice_over_rounded,
    secondaryIcons: [Icons.mic_rounded, Icons.volume_up_rounded],
    colors: [Color(0xFF0E9384), Color(0xFF16A34A)],
  ),
  _OnboardingPage(
    title: 'Clinic phrases, even offline',
    kinyarwanda: 'Interuro zo kwa muganga, nta interineti',
    body: 'More than 120 common clinic phrases work without internet: greetings, symptoms, pain, allergies, medication and directions.',
    icon: Icons.menu_book_rounded,
    secondaryIcons: [Icons.wifi_off_rounded, Icons.star_rounded],
    colors: [Color(0xFFEA580C), Color(0xFFD97706)],
  ),
  _OnboardingPage(
    title: 'Private by default',
    kinyarwanda: 'Ibanga ryubahirizwa',
    body: 'Nothing is saved unless both people agree. Saved conversations can be deleted at any time, and audio is never recorded or stored.',
    icon: Icons.verified_user_rounded,
    secondaryIcons: [Icons.lock_rounded, Icons.handshake_rounded],
    colors: [Color(0xFF0B1F3A), Color(0xFF1D5FD1)],
  ),
];

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _index = 0;

  bool get _isLast => _index == _pages.length - 1;

  Future<void> _finish() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(PrefKeys.onboardingSeen, true);
    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed(Routes.authGate);
  }

  void _next() {
    if (_isLast) {
      _finish();
    } else {
      _controller.nextPage(duration: const Duration(milliseconds: 380), curve: Curves.easeOutCubic);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: scheme.surface,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: AnimatedOpacity(
                    opacity: _isLast ? 0 : 1,
                    duration: const Duration(milliseconds: 200),
                    child: TextButton(onPressed: _isLast ? null : _finish, child: const Text('Skip')),
                  ),
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _controller,
                    itemCount: _pages.length,
                    onPageChanged: (i) => setState(() => _index = i),
                    itemBuilder: (context, i) {
                      final page = _pages[i];
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 28),
                        child: Column(
                          children: [
                            Expanded(
                              child: Center(
                                child: FittedBox(child: _Illustration(page: page)),
                              ),
                            ),
                            Text(page.title, style: text.headlineSmall, textAlign: TextAlign.center),
                            const SizedBox(height: 6),
                            Text(
                              page.kinyarwanda,
                              textAlign: TextAlign.center,
                              style: text.titleSmall?.copyWith(color: AppColors.patientSide),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              page.body,
                              textAlign: TextAlign.center,
                              style: text.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
                            ),
                            const SizedBox(height: 24),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(_pages.length, (i) {
                    final active = i == _index;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: active ? 26 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: active ? scheme.primary : scheme.outlineVariant,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    );
                  }),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton(onPressed: _next, child: Text(_isLast ? 'Get started' : 'Next')),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Illustration built from shapes and icons, so no third-party artwork is needed.
class _Illustration extends StatelessWidget {
  const _Illustration({required this.page});
  final _OnboardingPage page;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.85, end: 1),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOutBack,
      builder: (context, scale, child) => Transform.scale(scale: scale, child: child),
      child: SizedBox(
        width: 260,
        height: 260,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(shape: BoxShape.circle, color: page.colors.first.withValues(alpha: 0.08)),
            ),
            Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(shape: BoxShape.circle, color: page.colors.last.withValues(alpha: 0.12)),
            ),
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: page.colors, begin: Alignment.topLeft, end: Alignment.bottomRight),
                borderRadius: BorderRadius.circular(36),
                boxShadow: [
                  BoxShadow(
                    color: page.colors.first.withValues(alpha: 0.35),
                    blurRadius: 30,
                    offset: const Offset(0, 14),
                  ),
                ],
              ),
              child: Icon(page.icon, color: Colors.white, size: 58),
            ),
            Positioned(
              top: 26,
              right: 30,
              child: _Bubble(icon: page.secondaryIcons[0], color: page.colors.first),
            ),
            Positioned(
              bottom: 30,
              left: 26,
              child: _Bubble(icon: page.secondaryIcons[1], color: page.colors.last),
            ),
          ],
        ),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.icon, required this.color});
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 16, offset: const Offset(0, 6))],
      ),
      child: Icon(icon, color: color, size: 28),
    );
  }
}
