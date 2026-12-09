import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/constants/category_style.dart';
import '../../core/constants/languages.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/state_views.dart';
import '../../models/phrase.dart';
import '../../navigation/app_router.dart';
import '../../providers/audio_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/favorites_provider.dart';
import '../../providers/phrasebook_provider.dart';
import '../../providers/translator_provider.dart';
import '../../core/widgets/responsive.dart';

class PhraseDetailScreen extends StatefulWidget {
  const PhraseDetailScreen({super.key, required this.phraseId});
  final String phraseId;

  @override
  State<PhraseDetailScreen> createState() => _PhraseDetailScreenState();
}

class _PhraseDetailScreenState extends State<PhraseDetailScreen> {
  @override
  void initState() {
    super.initState();
    // After the first frame: notifying providers during a build is not allowed.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<PhrasebookProvider>().markUsed(widget.phraseId);
    });
  }

  void _showFullScreen(Phrase phrase, AppLanguage language) {
    Navigator.of(context).push(MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => _ShowToPatient(text: phrase.textIn(language.code), language: language),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PhrasebookProvider>();
    final phrase = provider.byId(widget.phraseId);
    if (provider.isLoading) return const Scaffold(body: ResponsiveBody(maxWidth: 680, child: LoadingView()));
    if (phrase == null) {
      return Scaffold(
        appBar: AppBar(),
        body: ResponsiveBody(maxWidth: 680, child: const EmptyView(
          icon: Icons.help_outline_rounded,
          title: 'Phrase not found',
          message: 'It may have been removed from the phrasebook.',
        )),
      );
    }
    final favorite = context.select<FavoritesProvider, bool>((f) => f.isFavorite(phrase.id));
    final category = provider.category(phrase.category);
    final style = CategoryStyle.of(phrase.category);
    // The translator only exists when Firebase is configured.
    // It also needs a signed-in user, because AI translation is account-only.
    final signedIn = Provider.of<AuthProvider?>(context, listen: false)?.uid != null;
    final translator = signedIn ? Provider.of<TranslatorProvider?>(context, listen: false) : null;

    return Scaffold(
      appBar: AppBar(
        title: Text(category?.english ?? 'Phrase'),
        actions: [
          IconButton(
            tooltip: favorite ? 'Remove from favourites' : 'Add to favourites',
            icon: Icon(favorite ? Icons.star_rounded : Icons.star_outline_rounded,
                color: favorite ? AppColors.warning : null),
            onPressed: () {
              context.read<FavoritesProvider>().toggle(phrase.id);
              showAppSnack(context, favorite ? 'Removed from favourites' : 'Added to favourites');
            },
          ),
        ],
      ),
      body: ResponsiveBody(maxWidth: 680, child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Row(
            children: [
              Icon(style.icon, color: style.color, size: 18),
              const SizedBox(width: 6),
              Text('${category?.english ?? ''} · ${category?.kinyarwanda ?? ''}',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(color: style.color)),
              const Spacer(),
              if (phrase.source == PhraseSource.community)
                const Pill(label: 'Reviewed correction', color: AppColors.success, icon: Icons.verified_rounded),
            ],
          ),
          const SizedBox(height: 14),
          _LanguageCard(
            phrase: phrase,
            language: AppLanguage.english,
            color: AppColors.staffSide,
            onFullScreen: () => _showFullScreen(phrase, AppLanguage.english),
          ),
          const SizedBox(height: 12),
          _LanguageCard(
            phrase: phrase,
            language: AppLanguage.kinyarwanda,
            color: AppColors.patientSide,
            onFullScreen: () => _showFullScreen(phrase, AppLanguage.kinyarwanda),
          ),
          if (phrase.explanation != null) ...[
            const SizedBox(height: 16),
            Card(
              child: ListTile(
                leading: const Icon(Icons.lightbulb_outline_rounded),
                title: const Text('Note'),
                subtitle: Text(phrase.explanation!),
              ),
            ),
          ],
          if (translator != null) ...[
            const SizedBox(height: 20),
            Text('Use in the conversation', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _useInConversation(translator, Speaker.staff, phrase),
                    icon: const Icon(Icons.medical_services_rounded, size: 18),
                    label: const Text('As staff'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _useInConversation(translator, Speaker.patient, phrase),
                    icon: const Icon(Icons.person_rounded, size: 18),
                    label: const Text('As patient'),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 20),
          const DisclaimerBanner(compact: true),
        ],
      )),
    );
  }

  void _useInConversation(TranslatorProvider translator, Speaker speaker, Phrase phrase) {
    translator.send(speaker, phrase.textIn(translator.languageOf(speaker).code));
    showAppSnack(context, 'Added to the conversation.', type: SnackType.success);
    Navigator.pushNamed(context, Routes.translator);
  }
}

class _LanguageCard extends StatelessWidget {
  const _LanguageCard({
    required this.phrase,
    required this.language,
    required this.color,
    required this.onFullScreen,
  });

  final Phrase phrase;
  final AppLanguage language;
  final Color color;
  final VoidCallback onFullScreen;

  @override
  Widget build(BuildContext context) {
    final audio = context.watch<AudioProvider>();
    final id = '${phrase.id}-${language.code}';
    final playing = audio.isPlaying(id);
    final text = phrase.textIn(language.code);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(language.nativeName.toUpperCase(),
              style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 12, letterSpacing: 0.8)),
          const SizedBox(height: 8),
          SelectableText(text, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.tonalIcon(
                onPressed: () async {
                  if (playing) {
                    await audio.stop();
                    return;
                  }
                  final error = await audio.play(id, text, language);
                  if (error != null && context.mounted) showAppSnack(context, error);
                },
                icon: Icon(playing ? Icons.stop_rounded : Icons.volume_up_rounded),
                label: Text(playing ? 'Stop' : 'Listen'),
              ),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(minimumSize: const Size(0, 40)),
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: text));
                  showAppSnack(context, 'Copied');
                },
                icon: const Icon(Icons.copy_rounded, size: 18),
                label: const Text('Copy'),
              ),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(minimumSize: const Size(0, 40)),
                onPressed: onFullScreen,
                icon: const Icon(Icons.fullscreen_rounded, size: 18),
                label: const Text('Show'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Very large text to show the patient, useful in noisy rooms.
class _ShowToPatient extends StatelessWidget {
  const _ShowToPatient({required this.text, required this.language});
  final String text;
  final AppLanguage language;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.brandNavy,
      appBar: AppBar(foregroundColor: Colors.white, title: Text(language.nativeName, style: const TextStyle(color: Colors.white))),
      body: ResponsiveBody(maxWidth: 680, child: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width - 56),
                child: Text(
                  text,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white, fontSize: 44, fontWeight: FontWeight.w800, height: 1.25),
                ),
              ),
            ),
          ),
        ),
      )),
    );
  }
}
