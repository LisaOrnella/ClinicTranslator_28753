import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/languages.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../models/chat_message.dart';
import '../../../models/phrase.dart';
import '../../../providers/audio_provider.dart';
import '../../../providers/phrasebook_provider.dart';
import '../../../providers/translator_provider.dart';
import '../../../providers/voice_provider.dart';
import 'message_bubble.dart';

/// One person's half of the split conversation screen. Everything on it is
/// written in that person's language.
class ConversationHalf extends StatelessWidget {
  const ConversationHalf({
    super.key,
    required this.speaker,
    required this.controller,
    required this.focusNode,
    this.collapsed = false,
  });

  final Speaker speaker;
  final TextEditingController controller;
  final FocusNode focusNode;

  /// When the other person is typing, this half shrinks to a one-line preview.
  final bool collapsed;

  static const _quickReplyIds = {
    Speaker.staff: ['general_01', 'general_08', 'pain_02', 'greetings_12'],
    Speaker.patient: ['general_04', 'general_05', 'general_03', 'general_06', 'general_07'],
  };

  @override
  Widget build(BuildContext context) {
    final translator = context.watch<TranslatorProvider>();
    final language = translator.languageOf(speaker);
    final isTurn = translator.turn == speaker;
    final color = speaker == Speaker.staff ? AppColors.staffSide : AppColors.patientSide;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      decoration: BoxDecoration(
        color: isTurn
            ? color.withValues(alpha: isDark ? 0.14 : 0.06)
            : Theme.of(context).scaffoldBackgroundColor,
        border: Border(
          left: BorderSide(color: isTurn ? color : Colors.transparent, width: 4),
        ),
      ),
      child: Column(
        children: [
          _SideHeader(speaker: speaker, language: language, color: color, isTurn: isTurn),
          if (collapsed)
            _CollapsedPreview(speaker: speaker, language: language)
          else ...[
            Expanded(child: _MessageList(speaker: speaker, language: language, color: color)),
            _VoiceStatus(speaker: speaker, language: language),
            _QuickReplies(speaker: speaker, language: language, ids: _quickReplyIds[speaker]!),
            _InputBar(
              speaker: speaker,
              language: language,
              color: color,
              controller: controller,
              focusNode: focusNode,
            ),
          ],
        ],
      ),
    );
  }
}

class _SideHeader extends StatelessWidget {
  const _SideHeader({required this.speaker, required this.language, required this.color, required this.isTurn});

  final Speaker speaker;
  final AppLanguage language;
  final Color color;
  final bool isTurn;

  @override
  Widget build(BuildContext context) {
    final rw = language == AppLanguage.kinyarwanda;
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: color,
            child: Icon(
              speaker == Speaker.staff ? Icons.medical_services_rounded : Icons.person_rounded,
              color: Colors.white,
              size: 18,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  speaker.labelIn(language).toUpperCase(),
                  style: text.labelMedium?.copyWith(color: color, fontWeight: FontWeight.w800, letterSpacing: 0.6),
                ),
                Text(language.nativeName, style: text.bodySmall),
              ],
            ),
          ),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            transitionBuilder: (child, a) => ScaleTransition(scale: a, child: child),
            child: isTurn
                ? Container(
                    key: const ValueKey('turn'),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(20)),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.record_voice_over_rounded, size: 14, color: Colors.white),
                        const SizedBox(width: 5),
                        Text(
                          rw ? 'NI WOWE' : 'YOUR TURN',
                          style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800),
                        ),
                      ],
                    ),
                  )
                : TextButton(
                    key: const ValueKey('take'),
                    onPressed: () => context.read<TranslatorProvider>().setTurn(speaker),
                    child: Text(rw ? 'Vuga' : 'Take turn'),
                  ),
          ),
        ],
      ),
    );
  }
}

class _MessageList extends StatelessWidget {
  const _MessageList({required this.speaker, required this.language, required this.color});

  final Speaker speaker;
  final AppLanguage language;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final messages = context.watch<TranslatorProvider>().messages;
    final rw = language == AppLanguage.kinyarwanda;
    if (messages.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Text(
            speaker == Speaker.staff
                ? (rw ? 'Tangira: andika cyangwa ukande kuri mikoro.' : 'Start by typing, speaking, or tapping a quick phrase.')
                : (rw ? 'Ubutumwa buzagaragara hano mu Kinyarwanda.' : 'Messages will appear here in English.'),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
        ),
      );
    }
    final reversed = messages.reversed.toList();
    return ListView.builder(
      reverse: true,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      itemCount: reversed.length,
      itemBuilder: (context, i) => MessageBubble(
        key: ValueKey('${speaker.id}-${reversed[i].id}'),
        message: reversed[i],
        sideSpeaker: speaker,
        sideLanguage: language,
      ),
    );
  }
}

class _CollapsedPreview extends StatelessWidget {
  const _CollapsedPreview({required this.speaker, required this.language});
  final Speaker speaker;
  final AppLanguage language;

  @override
  Widget build(BuildContext context) {
    final messages = context.watch<TranslatorProvider>().messages;
    final ChatMessage? last = messages.isEmpty ? null : messages.last;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Text(
        last == null ? '…' : last.textFor(language),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.bodyMedium,
      ),
    );
  }
}

/// Shows the voice and processing state: Ready, Listening, Speech recognised,
/// Translating, Translation ready, Playing audio, or an error.
class _VoiceStatus extends StatelessWidget {
  const _VoiceStatus({required this.speaker, required this.language});
  final Speaker speaker;
  final AppLanguage language;

  @override
  Widget build(BuildContext context) {
    final voice = context.watch<VoiceProvider>();
    final translator = context.watch<TranslatorProvider>();
    final audio = context.watch<AudioProvider>();
    final rw = language == AppLanguage.kinyarwanda;
    final mine = voice.activeSpeaker == speaker;

    (IconData, String, Color)? status;
    if (mine && voice.state == VoiceState.listening) {
      status = (Icons.mic_rounded, rw ? 'Ndumva… vuga ubu' : 'Listening… speak now', AppColors.danger);
    } else if (mine && voice.state == VoiceState.recognized) {
      status = (
        Icons.edit_note_rounded,
        rw ? 'Byumvikanye. Reba inyandiko, uyikosore, wohereze.' : 'Speech recognised. Check or edit the text, then send.',
        AppColors.success,
      );
    } else if (mine && (voice.state == VoiceState.error || voice.state == VoiceState.unsupported)) {
      status = (Icons.keyboard_rounded, voice.message ?? 'Please type instead.', AppColors.warning);
    } else if (translator.messages.any((m) => m.speaker == speaker && m.status == MessageStatus.translating)) {
      status = (Icons.translate_rounded, rw ? 'Birimo gusobanurwa…' : 'Translating…', AppColors.brandBlue);
    } else if (audio.state == AudioState.playing &&
        translator.messages.any((m) => m.id == audio.playingId)) {
      status = (Icons.volume_up_rounded, rw ? 'Birimo gusomwa…' : 'Playing audio…', AppColors.brandTeal);
    } else if (audio.error != null && translator.turn == speaker) {
      status = (Icons.volume_off_rounded, audio.error!, AppColors.slate);
    }

    return AnimatedSize(
      duration: const Duration(milliseconds: 200),
      child: status == null
          ? const SizedBox(width: double.infinity)
          : Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(12, 4, 12, 0),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: status.$3.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(status.$1, size: 18, color: status.$3),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(status.$2, style: TextStyle(fontSize: 12.5, color: status.$3, fontWeight: FontWeight.w600)),
                  ),
                  if (mine && voice.state == VoiceState.listening) ...[
                    _LevelMeter(level: voice.level),
                    TextButton(onPressed: voice.cancel, child: Text(rw ? 'Reka' : 'Cancel')),
                  ],
                  if (mine && (voice.state == VoiceState.error || voice.state == VoiceState.unsupported))
                    IconButton(
                      tooltip: 'Dismiss',
                      icon: const Icon(Icons.close_rounded, size: 18),
                      onPressed: voice.reset,
                    ),
                ],
              ),
            ),
    );
  }
}

class _LevelMeter extends StatelessWidget {
  const _LevelMeter({required this.level});
  final double level;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(4, (i) {
        final active = level > i / 4;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          margin: const EdgeInsets.symmetric(horizontal: 1.5),
          width: 4,
          height: 6.0 + i * 4,
          decoration: BoxDecoration(
            color: active ? AppColors.danger : AppColors.danger.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(2),
          ),
        );
      }),
    );
  }
}

/// One-tap phrasebook replies. They translate instantly, even offline.
class _QuickReplies extends StatelessWidget {
  const _QuickReplies({required this.speaker, required this.language, required this.ids});

  final Speaker speaker;
  final AppLanguage language;
  final List<String> ids;

  @override
  Widget build(BuildContext context) {
    final phrasebook = context.watch<PhrasebookProvider>();
    final phrases = ids.map(phrasebook.byId).whereType<Phrase>().toList();
    if (phrases.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(12, 6, 12, 2),
        itemCount: phrases.length,
        separatorBuilder: (_, _) => const SizedBox(width: 6),
        itemBuilder: (context, i) {
          final text = phrases[i].textIn(language.code);
          return ActionChip(
            visualDensity: VisualDensity.compact,
            label: Text(text),
            onPressed: () {
              context.read<PhrasebookProvider>().markUsed(phrases[i].id);
              context.read<TranslatorProvider>().send(speaker, text);
            },
          );
        },
      ),
    );
  }
}

class _InputBar extends StatelessWidget {
  const _InputBar({
    required this.speaker,
    required this.language,
    required this.color,
    required this.controller,
    required this.focusNode,
  });

  final Speaker speaker;
  final AppLanguage language;
  final Color color;
  final TextEditingController controller;
  final FocusNode focusNode;

  Future<void> _send(BuildContext context) async {
    final error = Validators.message(controller.text);
    if (error != null) {
      showAppSnack(context, error);
      return;
    }
    final voice = context.read<VoiceProvider>();
    final spoken = voice.activeSpeaker == speaker && voice.state == VoiceState.recognized;
    if (voice.activeSpeaker == speaker && voice.state == VoiceState.listening) await voice.stop();
    final text = controller.text;
    controller.clear();
    voice.reset();
    if (context.mounted) await context.read<TranslatorProvider>().send(speaker, text, spoken: spoken);
  }

  Future<void> _toggleMic(BuildContext context) async {
    final voice = context.read<VoiceProvider>();
    if (voice.isListeningFor(speaker)) {
      await voice.stop();
      return;
    }
    focusNode.unfocus();
    await context.read<AudioProvider>().stop();
    controller.clear();
    await voice.start(
      speaker: speaker,
      language: language,
      onText: (text) {
        controller.text = text;
        controller.selection = TextSelection.collapsed(offset: text.length);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final listening = context.select<VoiceProvider, bool>((v) => v.isListeningFor(speaker));
    final rw = language == AppLanguage.kinyarwanda;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                focusNode: focusNode,
                minLines: 1,
                maxLines: 4,
                maxLength: 1000,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _send(context),
                decoration: InputDecoration(
                  hintText: rw ? 'Andika ubutumwa…' : 'Type a message…',
                  counterText: '',
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  suffixIcon: ValueListenableBuilder<TextEditingValue>(
                    valueListenable: controller,
                    builder: (context, value, _) => value.text.isEmpty
                        ? const SizedBox.shrink()
                        : IconButton(
                            tooltip: rw ? 'Siba' : 'Clear',
                            icon: const Icon(Icons.close_rounded, size: 18),
                            onPressed: controller.clear,
                          ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            _MicButton(
              listening: listening,
              color: color,
              tooltip: listening ? (rw ? 'Hagarika' : 'Stop recording') : (rw ? 'Vuga' : 'Speak'),
              onPressed: () => _toggleMic(context),
            ),
            const SizedBox(width: 8),
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: controller,
              builder: (context, value, _) => IconButton.filled(
                tooltip: rw ? 'Ohereza' : 'Send',
                style: IconButton.styleFrom(
                  backgroundColor: color,
                  minimumSize: const Size(52, 52),
                ),
                onPressed: value.text.trim().isEmpty ? null : () => _send(context),
                icon: const Icon(Icons.send_rounded, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Large, accessible microphone button that pulses while listening.
class _MicButton extends StatefulWidget {
  const _MicButton({required this.listening, required this.color, required this.tooltip, required this.onPressed});

  final bool listening;
  final Color color;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  State<_MicButton> createState() => _MicButtonState();
}

class _MicButtonState extends State<_MicButton> with SingleTickerProviderStateMixin {
  late final AnimationController _pulse =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 900));

  @override
  void didUpdateWidget(_MicButton old) {
    super.didUpdateWidget(old);
    if (widget.listening && !_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    } else if (!widget.listening && _pulse.isAnimating) {
      _pulse.stop();
      _pulse.value = 0;
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bg = widget.listening ? AppColors.danger : widget.color.withValues(alpha: 0.12);
    final fg = widget.listening ? Colors.white : widget.color;
    return Tooltip(
      message: widget.tooltip,
      child: AnimatedBuilder(
        animation: _pulse,
        builder: (context, child) => Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: widget.listening
                ? [BoxShadow(color: AppColors.danger.withValues(alpha: 0.35), blurRadius: 8 + 14 * _pulse.value, spreadRadius: 2 * _pulse.value)]
                : null,
          ),
          child: child,
        ),
        child: Material(
          color: bg,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: widget.onPressed,
            child: SizedBox(
              width: 56,
              height: 56,
              child: Icon(widget.listening ? Icons.stop_rounded : Icons.mic_rounded, color: fg, size: 28),
            ),
          ),
        ),
      ),
    );
  }
}
