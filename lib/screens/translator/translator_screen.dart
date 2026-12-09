import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/languages.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/responsive.dart';
import '../../models/chat_message.dart';
import '../../navigation/app_router.dart';
import '../../providers/audio_provider.dart';
import '../../providers/language_provider.dart';
import '../../providers/translator_provider.dart';
import '../../providers/voice_provider.dart';
import '../../services/translation_service.dart';
import 'widgets/conversation_half.dart';

/// The split-screen conversation: patient on top, healthcare worker below.
/// In face-to-face mode the patient's half is turned upside down so two
/// people sitting opposite each other can both read their side.
class TranslatorScreen extends StatefulWidget {
  const TranslatorScreen({super.key});

  @override
  State<TranslatorScreen> createState() => _TranslatorScreenState();
}

class _TranslatorScreenState extends State<TranslatorScreen> {
  final _controllers = {
    Speaker.staff: TextEditingController(),
    Speaker.patient: TextEditingController(),
  };
  final _focus = {
    Speaker.staff: FocusNode(),
    Speaker.patient: FocusNode(),
  };
  Speaker? _typing;

  late final TranslatorProvider _translator;
  late final AudioProvider _audio;
  late final VoiceProvider _voice;

  @override
  void initState() {
    super.initState();
    _translator = context.read<TranslatorProvider>();
    _audio = context.read<AudioProvider>();
    _voice = context.read<VoiceProvider>();
    _translator.onTranslated = _autoSpeak;
    for (final entry in _focus.entries) {
      entry.value.addListener(() {
        if (!mounted) return;
        setState(() => _typing = entry.value.hasFocus ? entry.key : (_typing == entry.key ? null : _typing));
      });
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _showDisclaimerOnce());
  }

  void _autoSpeak(ChatMessage m) {
    if (!mounted || !context.read<LanguageProvider>().autoSpeak) return;
    final text = m.translatedText;
    if (text != null) _audio.play(m.id, text, m.targetLanguage);
  }

  Future<void> _showDisclaimerOnce() async {
    final lang = context.read<LanguageProvider>();
    if (lang.translationMode == TranslationMode.demo) {
      showAppSnack(context, 'DEMO MODE: only phrasebook sentences are translated. Change this in Settings.');
    }
  }

  @override
  void dispose() {
    _translator.onTranslated = null;
    // Stop audio and microphone after this frame: notifying providers while
    // the widget tree is being torn down is not allowed.
    final audio = _audio;
    final voice = _voice;
    Future.microtask(() {
      audio.stop();
      voice.cancel();
    });
    for (final c in _controllers.values) {
      c.dispose();
    }
    for (final f in _focus.values) {
      f.dispose();
    }
    super.dispose();
  }

  Future<void> _clear() async {
    final translator = context.read<TranslatorProvider>();
    if (!translator.hasMessages) return;
    final ok = await confirmDialog(
      context,
      title: 'Clear conversation?',
      message: translator.isSaved
          ? 'The screen will be cleared. The saved copy stays in History until you delete it.'
          : 'All messages on screen will be removed. This conversation was not saved.',
      confirmLabel: 'Clear',
      destructive: true,
    );
    if (ok) {
      translator.clear();
      for (final c in _controllers.values) {
        c.clear();
      }
    }
  }

  void _save() {
    final translator = context.read<TranslatorProvider>();
    if (translator.isSaved) {
      showAppSnack(context, 'Already saved. New messages are added automatically.');
      return;
    }
    if (!translator.hasFinishedMessages) {
      showAppSnack(context, 'Translate at least one message before saving.');
      return;
    }
    Navigator.pushNamed(context, Routes.consent);
  }

  @override
  Widget build(BuildContext context) {
    final translator = context.watch<TranslatorProvider>();
    final lang = context.watch<LanguageProvider>();
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    final sideBySide = MediaQuery.sizeOf(context).width >= Breakpoints.expanded;
    final demo = lang.translationMode == TranslationMode.demo;

    Widget half(Speaker s) => ConversationHalf(
          speaker: s,
          controller: _controllers[s]!,
          focusNode: _focus[s]!,
          collapsed: !sideBySide && keyboardOpen && _typing != null && _typing != s,
        );

    final patientHalf = lang.faceToFace
        ? RotatedBox(quarterTurns: 2, child: half(Speaker.patient))
        : half(Speaker.patient);

    final patientCollapsed = keyboardOpen && _typing == Speaker.staff;
    final staffCollapsed = keyboardOpen && _typing == Speaker.patient;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          children: [
            const Flexible(child: Text('Translator', overflow: TextOverflow.ellipsis)),
            const SizedBox(width: 8),
            Pill(
              label: demo ? 'DEMO MODE' : 'AI',
              color: demo ? AppColors.warning : AppColors.brandBlue,
              icon: demo ? Icons.science_rounded : Icons.auto_awesome_rounded,
            ),
            if (translator.isSaved) ...[
              const SizedBox(width: 6),
              const Pill(label: 'Saving', color: AppColors.success, icon: Icons.cloud_done_rounded),
            ],
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Swap languages',
            icon: const Icon(Icons.swap_vert_rounded),
            onPressed: () {
              translator.swapLanguages();
              lang.setStaffLanguage(translator.staffLanguage);
              showAppSnack(
                context,
                'Healthcare worker: ${translator.staffLanguage.englishName} · '
                'Patient: ${translator.patientLanguage.englishName}',
              );
            },
          ),
          IconButton(
            tooltip: lang.faceToFace ? 'Turn off face-to-face mode' : 'Face-to-face mode',
            icon: Icon(lang.faceToFace ? Icons.screen_rotation_alt_rounded : Icons.stay_current_portrait_rounded),
            onPressed: () => lang.setFaceToFace(!lang.faceToFace),
          ),
          PopupMenuButton<String>(
            onSelected: (v) {
              switch (v) {
                case 'save':
                  _save();
                case 'clear':
                  _clear();
                case 'phrasebook':
                  Navigator.pushNamed(context, Routes.phrasebook);
                case 'speak':
                  lang.setAutoSpeak(!lang.autoSpeak);
                case 'help':
                  Navigator.pushNamed(context, Routes.help);
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'save',
                child: ListTile(
                  leading: Icon(translator.isSaved ? Icons.cloud_done_rounded : Icons.save_rounded),
                  title: Text(translator.isSaved ? 'Saved' : 'Save conversation'),
                ),
              ),
              const PopupMenuItem(
                value: 'clear',
                child: ListTile(leading: Icon(Icons.delete_sweep_rounded), title: Text('Clear conversation')),
              ),
              CheckedPopupMenuItem(
                value: 'speak',
                checked: lang.autoSpeak,
                child: const Text('Read translations aloud'),
              ),
              const PopupMenuItem(
                value: 'phrasebook',
                child: ListTile(leading: Icon(Icons.menu_book_rounded), title: Text('Phrasebook')),
              ),
              const PopupMenuItem(
                value: 'help',
                child: ListTile(leading: Icon(Icons.help_outline_rounded), title: Text('How it works')),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          if (translator.syncError != null)
            MaterialBanner(
              content: Text(translator.syncError!),
              leading: const Icon(Icons.cloud_off_rounded),
              actions: [TextButton(onPressed: translator.clearSyncError, child: const Text('Dismiss'))],
            ),
          if (sideBySide) ...[
            // Tablets / browsers: the two people sit side by side.
            _TurnDivider(turn: translator.turn, flipped: false, horizontal: true),
            Expanded(
              child: Row(
                children: [
                  Expanded(child: half(Speaker.patient)),
                  const VerticalDivider(width: 1),
                  Expanded(child: half(Speaker.staff)),
                ],
              ),
            ),
          ] else ...[
            patientCollapsed ? patientHalf : Expanded(child: patientHalf),
            _TurnDivider(turn: translator.turn, flipped: lang.faceToFace),
            staffCollapsed ? half(Speaker.staff) : Expanded(child: half(Speaker.staff)),
          ],
          if (!keyboardOpen)
            const Padding(
              padding: EdgeInsets.fromLTRB(12, 0, 12, 6),
              child: _MiniDisclaimer(),
            ),
        ],
      ),
    );
  }
}

/// The bar between the two halves: points at whose turn it is.
class _TurnDivider extends StatelessWidget {
  const _TurnDivider({required this.turn, required this.flipped, this.horizontal = false});
  final Speaker turn;
  final bool flipped;

  /// Side-by-side layout: arrow points left (patient) or right (staff).
  final bool horizontal;

  @override
  Widget build(BuildContext context) {
    final color = turn == Speaker.staff ? AppColors.staffSide : AppColors.patientSide;
    final translator = context.watch<TranslatorProvider>();
    final pointsDown = turn == Speaker.staff;
    final label = turn == Speaker.staff
        ? '${Speaker.staff.labelIn(translator.staffLanguage)} · ${translator.staffLanguage.shortLabel}'
        : '${Speaker.patient.labelIn(translator.patientLanguage)} · ${translator.patientLanguage.shortLabel}';
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      height: 36,
      color: color,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedRotation(
            turns: horizontal ? (pointsDown ? -0.25 : 0.25) : (pointsDown ? 0 : 0.5),
            duration: const Duration(milliseconds: 250),
            child: const Icon(Icons.arrow_downward_rounded, color: Colors.white, size: 18),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              'Turn: $label',
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            visualDensity: VisualDensity.compact,
            tooltip: 'Switch turn',
            icon: const Icon(Icons.sync_rounded, color: Colors.white, size: 18),
            onPressed: () => translator.setTurn(turn.other),
          ),
        ],
      ),
    );
  }
}

class _MiniDisclaimer extends StatelessWidget {
  const _MiniDisclaimer();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.health_and_safety_outlined, size: 14, color: AppColors.warning),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            'Communication aid only. Confirm doses, allergies and consent with qualified staff.',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
            maxLines: 2,
          ),
        ),
      ],
    );
  }
}
