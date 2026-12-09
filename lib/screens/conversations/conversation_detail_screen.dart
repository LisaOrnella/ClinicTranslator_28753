import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/constants/languages.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/date_format.dart';
import '../../core/utils/error_messages.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/state_views.dart';
import '../../models/chat_message.dart';
import '../../models/conversation.dart';
import '../../navigation/app_router.dart';
import '../../providers/audio_provider.dart';
import '../../providers/conversation_provider.dart';
import '../../core/widgets/responsive.dart';

/// A saved transcript, updated live. Either person can delete it from here.
class ConversationDetailScreen extends StatefulWidget {
  const ConversationDetailScreen({super.key, required this.conversationId});
  final String conversationId;

  @override
  State<ConversationDetailScreen> createState() => _ConversationDetailScreenState();
}

class _ConversationDetailScreenState extends State<ConversationDetailScreen> {
  late Stream<Conversation?> _conversation;
  late Stream<List<ChatMessage>> _messages;
  bool _deleting = false;

  @override
  void initState() {
    super.initState();
    _subscribe();
  }

  // Streams are created once (not in build) so rebuilds don't re-query.
  void _subscribe() {
    final service = context.read<ConversationProvider>().service;
    _conversation = service.watchConversation(widget.conversationId);
    _messages = service.watchMessages(widget.conversationId);
  }

  Future<void> _delete() async {
    final ok = await confirmDialog(
      context,
      title: 'Delete for both of us?',
      message: 'This permanently deletes the transcript. Either the healthcare worker or the patient may ask for this.\n\n'
          'Siba iki kiganiro burundu?',
      confirmLabel: 'Delete  ·  Siba',
      destructive: true,
    );
    if (!ok || !mounted) return;
    setState(() => _deleting = true);
    final error = await context.read<ConversationProvider>().delete(widget.conversationId);
    if (!mounted) return;
    setState(() => _deleting = false);
    if (error != null) {
      showAppSnack(context, error, type: SnackType.error);
      return;
    }
    showAppSnack(context, 'Conversation deleted.', type: SnackType.success);
    Navigator.pop(context);
  }

  void _copyTranscript(Conversation c, List<ChatMessage> messages) {
    final buffer = StringBuffer('${c.title} — ${DateFormatter.friendly(c.createdAt)}\n\n');
    for (final m in messages) {
      buffer
        ..writeln('[${DateFormatter.time(m.createdAt)}] ${m.speaker.labelIn(AppLanguage.english)}')
        ..writeln('${m.sourceLanguage.shortLabel}: ${m.originalText}')
        ..writeln('${m.targetLanguage.shortLabel}: ${m.translatedText ?? ''}')
        ..writeln();
    }
    Clipboard.setData(ClipboardData(text: buffer.toString()));
    showAppSnack(context, 'Transcript copied.');
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Conversation?>(
      stream: _conversation,
      builder: (context, convSnap) {
        if (convSnap.hasError) {
          return Scaffold(
            appBar: AppBar(),
            body: ResponsiveBody(maxWidth: 760, child: ErrorView(
              message: ErrorMessages.from(convSnap.error!),
              onRetry: () => setState(_subscribe),
            )),
          );
        }
        if (!convSnap.hasData && convSnap.connectionState == ConnectionState.waiting) {
          return Scaffold(appBar: AppBar(), body: ResponsiveBody(maxWidth: 760, child: const LoadingView()));
        }
        final c = convSnap.data;
        if (c == null) {
          return Scaffold(
            appBar: AppBar(),
            body: ResponsiveBody(maxWidth: 760, child: const EmptyView(
              icon: Icons.delete_sweep_rounded,
              title: 'Conversation not found',
              message: 'It may have been deleted.',
            )),
          );
        }
        return StreamBuilder<List<ChatMessage>>(
          stream: _messages,
          builder: (context, msgSnap) {
            final messages = msgSnap.data ?? const <ChatMessage>[];
            return Scaffold(
              appBar: AppBar(
                title: Text(c.title, overflow: TextOverflow.ellipsis),
                actions: [
                  IconButton(
                    tooltip: 'Copy transcript',
                    icon: const Icon(Icons.copy_all_rounded),
                    onPressed: messages.isEmpty ? null : () => _copyTranscript(c, messages),
                  ),
                ],
              ),
              body: ResponsiveBody(maxWidth: 760, child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                children: [
                  _InfoCard(conversation: c),
                  const SizedBox(height: 16),
                  if (msgSnap.hasError)
                    ErrorView(message: ErrorMessages.from(msgSnap.error!), onRetry: () => setState(_subscribe))
                  else if (!msgSnap.hasData)
                    const LoadingView()
                  else if (messages.isEmpty)
                    const EmptyView(icon: Icons.chat_bubble_outline_rounded, title: 'No messages', message: 'This transcript is empty.')
                  else
                    for (final m in messages) _TranscriptItem(message: m, conversationId: c.id),
                  const SizedBox(height: 24),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.danger,
                      side: const BorderSide(color: AppColors.danger),
                    ),
                    onPressed: _deleting ? null : _delete,
                    icon: _deleting
                        ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.delete_forever_rounded),
                    label: const Text('Delete conversation  ·  Siba ikiganiro'),
                  ),
                ],
              )),
            );
          },
        );
      },
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.conversation});
  final Conversation conversation;

  @override
  Widget build(BuildContext context) {
    final c = conversation;
    Widget row(IconData icon, String label, String value) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              Icon(icon, size: 18, color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: 10),
              Text(label, style: Theme.of(context).textTheme.bodySmall),
              const Spacer(),
              Flexible(
                child: Text(value,
                    textAlign: TextAlign.end,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
              ),
            ],
          ),
        );
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            row(Icons.event_rounded, 'Saved', DateFormatter.friendly(c.createdAt)),
            row(Icons.medical_services_rounded, 'Healthcare worker', c.staffLanguage.englishName),
            row(Icons.person_rounded, 'Patient', c.patientLanguage.englishName),
            row(Icons.tag_rounded, 'Reference code', c.referenceCode),
            row(
              Icons.verified_user_rounded,
              'Consent',
              c.staffConsented && c.patientConsented ? 'Both agreed (${c.consentVersion})' : 'Incomplete',
            ),
          ],
        ),
      ),
    );
  }
}

class _TranscriptItem extends StatelessWidget {
  const _TranscriptItem({required this.message, required this.conversationId});
  final ChatMessage message;
  final String conversationId;

  @override
  Widget build(BuildContext context) {
    final m = message;
    final color = m.speaker == Speaker.staff ? AppColors.staffSide : AppColors.patientSide;
    final audio = context.watch<AudioProvider>();
    final text = Theme.of(context).textTheme;

    Widget line(AppLanguage lang, String value, String idSuffix) {
      final id = '${m.id}-$idSuffix';
      final playing = audio.isPlaying(id);
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 28, child: Text(lang.shortLabel, style: text.labelSmall?.copyWith(fontWeight: FontWeight.w800))),
          Expanded(child: SelectableText(value, style: text.bodyMedium)),
          IconButton(
            visualDensity: VisualDensity.compact,
            tooltip: playing ? 'Stop' : 'Listen',
            icon: Icon(playing ? Icons.stop_rounded : Icons.volume_up_rounded, size: 18),
            onPressed: () async {
              if (playing) {
                await audio.stop();
                return;
              }
              final error = await audio.play(id, value, lang);
              if (error != null && context.mounted) showAppSnack(context, error);
            },
          ),
        ],
      );
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(14, 10, 4, 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(16),
        border: Border(left: BorderSide(color: color, width: 3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(m.speaker.labelIn(AppLanguage.english),
                  style: text.labelMedium?.copyWith(color: color, fontWeight: FontWeight.w800)),
              const SizedBox(width: 8),
              Text(DateFormatter.time(m.createdAt), style: text.labelSmall),
              const SizedBox(width: 6),
              Pill(label: m.origin.label, color: AppColors.slate),
              if (m.reported) ...[
                const SizedBox(width: 6),
                const Pill(label: 'Reported', color: AppColors.danger),
              ],
              const Spacer(),
              if (!m.reported)
                IconButton(
                  visualDensity: VisualDensity.compact,
                  tooltip: 'Report translation',
                  icon: const Icon(Icons.flag_outlined, size: 18),
                  onPressed: () => Navigator.pushNamed(
                    context,
                    Routes.reportTranslation,
                    arguments: ReportArgs(message: m, conversationId: conversationId),
                  ),
                ),
            ],
          ),
          line(m.sourceLanguage, m.originalText, 'src'),
          if (m.translatedText != null) line(m.targetLanguage, m.translatedText!, 'dst'),
        ],
      ),
    );
  }
}
