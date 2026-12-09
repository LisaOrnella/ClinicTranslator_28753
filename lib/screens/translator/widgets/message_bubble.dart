import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/languages.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/utils/phrase_search.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../models/chat_message.dart';
import '../../../models/phrase.dart';
import '../../../models/translation_result.dart';
import '../../../navigation/app_router.dart';
import '../../../providers/audio_provider.dart';
import '../../../providers/phrasebook_provider.dart';
import '../../../providers/translator_provider.dart';

/// One message as seen from one side of the split screen.
///
/// * On the speaker's own side it shows what they said, with the translation
///   underneath in small text.
/// * On the other side it shows the translation large, with the original
///   underneath, plus Listen / Check meaning / Report actions.
class MessageBubble extends StatelessWidget {
  const MessageBubble({super.key, required this.message, required this.sideSpeaker, required this.sideLanguage});

  final ChatMessage message;
  final Speaker sideSpeaker;
  final AppLanguage sideLanguage;

  bool get _isOwn => message.speaker == sideSpeaker;

  @override
  Widget build(BuildContext context) {
    final color = message.speaker == Speaker.staff ? AppColors.staffSide : AppColors.patientSide;
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final rw = sideLanguage == AppLanguage.kinyarwanda;

    final background = _isOwn ? color.withValues(alpha: isDark ? 0.30 : 0.12) : scheme.surface;
    final mainText = _isOwn ? message.originalText : (message.translatedText ?? '');
    final secondaryText = _isOwn ? message.translatedText : message.originalText;
    final secondaryLang = _isOwn ? message.targetLanguage : message.sourceLanguage;

    return LayoutBuilder(
      builder: (context, constraints) => Align(
        alignment: _isOwn ? Alignment.centerRight : Alignment.centerLeft,
        child: ConstrainedBox(
          // 86% of this half, but never wider than a comfortable reading width.
          constraints: BoxConstraints(maxWidth: (constraints.maxWidth * 0.86).clamp(0.0, 560.0)),
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 5),
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(20),
                topRight: const Radius.circular(20),
                bottomLeft: Radius.circular(_isOwn ? 20 : 6),
                bottomRight: Radius.circular(_isOwn ? 6 : 20),
              ),
              border: Border.all(color: _isOwn ? Colors.transparent : (isDark ? Colors.white12 : AppColors.line)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Header(message: message, sideLanguage: sideLanguage, color: color),
                const SizedBox(height: 4),
                if (message.status == MessageStatus.translating && !_isOwn)
                  _Translating(rw: rw)
                else if (message.status == MessageStatus.failed && !_isOwn)
                  Text(
                    rw ? 'Ubusobanuro ntibwabonetse. Tegereza gato.' : 'Translation failed. Waiting for a retry.',
                    style: TextStyle(color: scheme.error),
                  )
                else
                  SelectableText(
                    mainText,
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: _isOwn ? FontWeight.w600 : FontWeight.w700, height: 1.35),
                  ),
                if (message.status == MessageStatus.translating && _isOwn) ...[
                  const SizedBox(height: 6),
                  _Translating(rw: rw),
                ],
                if (message.status == MessageStatus.failed && _isOwn) _FailedPanel(message: message),
                if (message.isDone && secondaryText != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    '${secondaryLang.shortLabel}: $secondaryText',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ],
                if (message.isDone) ...[
                  _SafetyNotes(message: message, rw: rw),
                  if (message.backTranslation != null && _isOwn) _BackTranslation(message: message, rw: rw),
                  _Actions(message: message, isOwn: _isOwn, sideLanguage: sideLanguage),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.message, required this.sideLanguage, required this.color});

  final ChatMessage message;
  final AppLanguage sideLanguage;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelSmall;
    final originColor = switch (message.origin) {
      TranslationOrigin.ai => AppColors.brandBlue,
      TranslationOrigin.phrasebook => AppColors.success,
      TranslationOrigin.demo => AppColors.warning,
    };
    return Wrap(
      spacing: 6,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Icon(
          message.speaker == Speaker.staff ? Icons.medical_services_rounded : Icons.person_rounded,
          size: 13,
          color: color,
        ),
        Text(
          message.speaker.labelIn(sideLanguage),
          style: style?.copyWith(color: color, fontWeight: FontWeight.w800),
        ),
        Text('${message.sourceLanguage.shortLabel} → ${message.targetLanguage.shortLabel}', style: style),
        Text(DateFormatter.time(message.createdAt), style: style),
        if (message.wasSpoken) const Icon(Icons.mic_rounded, size: 12),
        if (message.isDone) Pill(label: message.origin.label, color: originColor),
        if (message.reported) const Pill(label: 'Reported', color: AppColors.danger, icon: Icons.flag_rounded),
      ],
    );
  }
}

class _Translating extends StatelessWidget {
  const _Translating({required this.rw});
  final bool rw;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2)),
        const SizedBox(width: 8),
        Text(rw ? 'Birimo gusobanurwa…' : 'Translating…', style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

/// Error message, Retry, and offline phrasebook suggestions.
class _FailedPanel extends StatelessWidget {
  const _FailedPanel({required this.message});
  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final translator = context.read<TranslatorProvider>();
    final phrases = context.read<PhrasebookProvider>().phrases;
    final suggestions = PhraseSearch.suggestions(phrases, message.originalText, message.sourceLanguage);
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.error_outline_rounded, size: 16, color: scheme.error),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  message.errorMessage ?? 'Translation failed.',
                  style: TextStyle(color: scheme.error, fontSize: 13),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            children: [
              FilledButton.tonalIcon(
                onPressed: () => translator.retry(message.id),
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('Retry'),
              ),
              TextButton(onPressed: () => translator.remove(message.id), child: const Text('Remove')),
            ],
          ),
          if (suggestions.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text('Similar phrasebook sentences (work offline):', style: Theme.of(context).textTheme.labelSmall),
            const SizedBox(height: 4),
            for (final Phrase p in suggestions)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: ActionChip(
                  avatar: const Icon(Icons.menu_book_rounded, size: 16),
                  label: Text(p.textIn(message.sourceLanguage.code)),
                  onPressed: () {
                    translator.remove(message.id);
                    translator.send(message.speaker, p.textIn(message.sourceLanguage.code));
                  },
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _SafetyNotes extends StatelessWidget {
  const _SafetyNotes({required this.message, required this.rw});
  final ChatMessage message;
  final bool rw;

  @override
  Widget build(BuildContext context) {
    final safety = message.safety;
    final notes = <(IconData, String, Color)>[
      for (final w in safety.warnings) (Icons.warning_amber_rounded, w, AppColors.danger),
      if (safety.isHighRisk && !safety.hasWarnings)
        (
          Icons.health_and_safety_rounded,
          rw
              ? 'Ubutumwa bw\'ingenzi: mwemeze ko mwumvikanye.'
              : 'Important medical content: confirm it was understood.',
          AppColors.warning,
        ),
      if (message.aiNote != null && message.aiNote!.isNotEmpty)
        (Icons.info_outline_rounded, message.aiNote!, AppColors.slate),
    ];
    if (notes.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Column(
        children: [
          for (final (icon, note, color) in notes)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(icon, size: 14, color: color),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      note,
                      style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _BackTranslation extends StatelessWidget {
  const _BackTranslation({required this.message, required this.rw});
  final ChatMessage message;
  final bool rw;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 6),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppColors.success.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.fact_check_rounded, size: 16, color: AppColors.success),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              '${rw ? 'Byumvikanye nk\'ibi' : 'Back-translation'}: ${message.backTranslation}',
              style: const TextStyle(fontSize: 12.5),
            ),
          ),
        ],
      ),
    );
  }
}

class _Actions extends StatefulWidget {
  const _Actions({required this.message, required this.isOwn, required this.sideLanguage});

  final ChatMessage message;
  final bool isOwn;
  final AppLanguage sideLanguage;

  @override
  State<_Actions> createState() => _ActionsState();
}

class _ActionsState extends State<_Actions> {
  bool _checking = false;

  ChatMessage get m => widget.message;

  Future<void> _listen() async {
    final audio = context.read<AudioProvider>();
    // Each side listens in its own language.
    final text = m.textFor(widget.sideLanguage);
    if (audio.isPlaying(m.id)) {
      await audio.pause();
    } else if (audio.isPaused(m.id)) {
      await audio.resume();
    } else {
      final error = await audio.play(m.id, text, widget.sideLanguage);
      if (error != null && mounted) showAppSnack(context, error);
    }
  }

  Future<void> _checkMeaning() async {
    setState(() => _checking = true);
    final error = await context.read<TranslatorProvider>().checkMeaning(m.id);
    if (!mounted) return;
    setState(() => _checking = false);
    if (error != null) showAppSnack(context, error, type: SnackType.error);
  }

  void _copy() {
    Clipboard.setData(ClipboardData(text: '${m.originalText}\n${m.translatedText ?? ''}'));
    showAppSnack(context, 'Message and translation copied.');
  }

  void _report() {
    final translator = context.read<TranslatorProvider>();
    Navigator.pushNamed(
      context,
      Routes.reportTranslation,
      arguments: ReportArgs(message: m, conversationId: translator.savedConversation?.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    final audio = context.watch<AudioProvider>();
    final playing = audio.isPlaying(m.id);
    final paused = audio.isPaused(m.id);
    final rw = widget.sideLanguage == AppLanguage.kinyarwanda;

    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Wrap(
        spacing: 2,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          _ActionButton(
            icon: playing ? Icons.pause_rounded : (paused ? Icons.play_arrow_rounded : Icons.volume_up_rounded),
            label: playing
                ? (rw ? 'Hagarika' : 'Pause')
                : (paused ? (rw ? 'Komeza' : 'Resume') : (rw ? 'Umva' : 'Listen')),
            onTap: _listen,
            highlighted: playing,
          ),
          if (playing || paused)
            _ActionButton(icon: Icons.stop_rounded, label: rw ? 'Reka' : 'Stop', onTap: audio.stop),
          if (widget.isOwn)
            _ActionButton(
              icon: Icons.fact_check_outlined,
              label: rw ? 'Genzura' : 'Check meaning',
              onTap: _checking ? null : _checkMeaning,
              busy: _checking,
            ),
          _ActionButton(icon: Icons.copy_rounded, label: rw ? 'Koporora' : 'Copy', onTap: _copy),
          if (!m.reported)
            _ActionButton(icon: Icons.flag_outlined, label: rw ? 'Menyesha ikosa' : 'Report', onTap: _report),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.highlighted = false,
    this.busy = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool highlighted;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final color = highlighted ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.onSurfaceVariant;
    return Semantics(
      button: true,
      label: label,
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              busy
                  ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2))
                  : Icon(icon, size: 17, color: color),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
