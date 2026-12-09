import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/date_format.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/state_views.dart';
import '../../models/conversation.dart';
import '../../navigation/app_router.dart';
import '../../providers/conversation_provider.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _delete(Conversation c) async {
    final ok = await confirmDialog(
      context,
      title: 'Delete conversation?',
      message: '"${c.title}" and all its messages will be permanently deleted.\n\n'
          'Iki kiganiro kizasibwa burundu.',
      confirmLabel: 'Delete',
      destructive: true,
    );
    if (!ok || !mounted) return;
    final error = await context.read<ConversationProvider>().delete(c.id);
    if (!mounted) return;
    showAppSnack(
      context,
      error ?? 'Conversation deleted.',
      type: error == null ? SnackType.success : SnackType.error,
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ConversationProvider>();
    final text = Theme.of(context).textTheme;
    final items = provider.search(_query);

    Widget body;
    if (provider.isLoading) {
      body = const LoadingView(message: 'Loading conversations…');
    } else if (provider.error != null) {
      body = ErrorView(message: provider.error!, onRetry: provider.retry);
    } else if (provider.conversations.isEmpty) {
      body = EmptyView(
        icon: Icons.forum_outlined,
        title: 'No saved conversations',
        message: 'Conversations are only saved when both people agree. They will appear here.',
        action: FilledButton.icon(
          onPressed: () => Navigator.pushNamed(context, Routes.translator),
          icon: const Icon(Icons.forum_rounded),
          label: const Text('Start translation'),
        ),
      );
    } else if (items.isEmpty) {
      body = const EmptyView(
        icon: Icons.search_off_rounded,
        title: 'No matches',
        message: 'Search by title or by the 6-character reference code given to the patient.',
      );
    } else {
      body = ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (context, i) => _ConversationCard(
          conversation: items[i],
          onDelete: () => _delete(items[i]),
        ),
      );
    }

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
            child: Text('History', style: text.headlineMedium),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              'Saved with consent. Only you can see them.',
              style: text.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
          ),
          if (provider.conversations.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
              child: TextField(
                controller: _search,
                onChanged: (v) => setState(() => _query = v),
                decoration: InputDecoration(
                  hintText: 'Search title or reference code',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () => setState(() {
                            _search.clear();
                            _query = '';
                          }),
                        ),
                ),
              ),
            ),
          Expanded(child: body),
        ],
      ),
    );
  }
}

class _ConversationCard extends StatelessWidget {
  const _ConversationCard({required this.conversation, required this.onDelete});

  final Conversation conversation;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final c = conversation;
    final text = Theme.of(context).textTheme;
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => Navigator.pushNamed(context, Routes.conversationDetail, arguments: c.id),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 4, 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: AppColors.brandGradient,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.forum_rounded, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(c.title, style: text.titleSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 2),
                    Text(
                      c.preview.isEmpty ? 'No messages' : c.preview,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        Pill(label: DateFormatter.friendly(c.updatedAt), color: AppColors.slate, icon: Icons.schedule_rounded),
                        Pill(label: '${c.messageCount} turns', color: AppColors.brandBlue),
                        Pill(label: c.referenceCode, color: AppColors.patientSide, icon: Icons.tag_rounded),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Delete',
                icon: const Icon(Icons.delete_outline_rounded),
                onPressed: onDelete,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
