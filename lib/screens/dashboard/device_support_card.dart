import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/languages.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/audio_provider.dart';
import '../../providers/voice_provider.dart';

/// Shows honestly which voice features this phone supports for each language.
/// Speech recognition is only checked when the user taps, because checking it
/// asks for microphone permission.
class DeviceSupportCard extends StatefulWidget {
  const DeviceSupportCard({super.key});

  @override
  State<DeviceSupportCard> createState() => _DeviceSupportCardState();
}

class _DeviceSupportCardState extends State<DeviceSupportCard> {
  final Map<AppLanguage, bool?> _tts = {};
  final Map<AppLanguage, bool?> _stt = {};
  bool _checkingStt = false;

  @override
  void initState() {
    super.initState();
    _checkTts();
  }

  Future<void> _checkTts() async {
    final audio = context.read<AudioProvider>();
    for (final l in AppLanguage.values) {
      final ok = await audio.isLanguageAvailable(l);
      if (!mounted) return;
      setState(() => _tts[l] = ok);
    }
  }

  Future<void> _checkStt() async {
    setState(() => _checkingStt = true);
    final voice = context.read<VoiceProvider>();
    for (final l in AppLanguage.values) {
      final ok = await voice.supports(l);
      if (!mounted) return;
      setState(() => _stt[l] = ok);
    }
    if (mounted) setState(() => _checkingStt = false);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.phone_android_rounded, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 10),
                Expanded(child: Text('Languages on this phone', style: text.titleSmall)),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Expanded(flex: 3, child: SizedBox()),
                Expanded(flex: 2, child: Text('Translate', style: text.labelSmall, textAlign: TextAlign.center)),
                Expanded(flex: 2, child: Text('Listen', style: text.labelSmall, textAlign: TextAlign.center)),
                Expanded(flex: 2, child: Text('Speak', style: text.labelSmall, textAlign: TextAlign.center)),
              ],
            ),
            const SizedBox(height: 6),
            for (final l in AppLanguage.values)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Expanded(flex: 3, child: Text(l.nativeName, style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w600))),
                    const Expanded(flex: 2, child: _Status(ok: true)),
                    Expanded(flex: 2, child: _Status(ok: _tts[l])),
                    Expanded(flex: 2, child: _Status(ok: _stt[l], unknownLabel: '?')),
                  ],
                ),
              ),
            const SizedBox(height: 8),
            Text(
              'Typing always works. Where a voice or recogniser is missing (common for '
              'Kinyarwanda), the app shows the text instead.',
              style: text.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
            if (_stt.isEmpty)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: _checkingStt ? null : _checkStt,
                  icon: _checkingStt
                      ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.mic_none_rounded, size: 18),
                  label: const Text('Check speech input'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Status extends StatelessWidget {
  const _Status({required this.ok, this.unknownLabel});
  final bool? ok;
  final String? unknownLabel;

  @override
  Widget build(BuildContext context) {
    if (ok == null) {
      return Center(
        child: unknownLabel != null
            ? Text(unknownLabel!, style: Theme.of(context).textTheme.labelLarge)
            : const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2)),
      );
    }
    return Icon(
      ok! ? Icons.check_circle_rounded : Icons.remove_circle_outline_rounded,
      size: 20,
      color: ok! ? AppColors.success : AppColors.slate,
    );
  }
}
