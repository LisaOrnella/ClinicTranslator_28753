import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/category_style.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/date_format.dart';
import '../../core/widgets/app_widgets.dart';
import '../../models/phrase.dart';
import '../../navigation/app_router.dart';
import '../../navigation/main_shell.dart';
import '../../providers/conversation_provider.dart';
import '../../providers/favorites_provider.dart';
import '../../providers/language_provider.dart';
import '../../providers/phrasebook_provider.dart';
import '../../providers/profile_provider.dart';
import 'device_support_card.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  String _greetingKey() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'greeting_morning';
    if (hour < 17) return 'greeting_afternoon';
    return 'greeting_evening';
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<LanguageProvider>().strings;
    final profile = context.watch<ProfileProvider>().profile;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            sliver: SliverToBoxAdapter(
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${s.t(_greetingKey())},',
                          style: text.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                        Text(
                          profile?.firstName.isNotEmpty == true ? profile!.firstName : 'there',
                          style: text.headlineMedium,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (profile != null)
                          Text(
                            [profile.role.label, if (profile.clinic.isNotEmpty) profile.clinic].join(' · '),
                            style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                          ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () => MainShell.goTo(context, AppTab.profile),
                    child: UserAvatar(
                      photoUrl: profile?.photoUrl,
                      initials: profile?.initials ?? '?',
                      size: 52,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
            sliver: SliverLayoutBuilder(
              builder: (context, constraints) {
                final main = <Widget>[
                  const _StartTranslationCard(),
                  const SizedBox(height: 16),
                  const _QuickActions(),
                  const SizedBox(height: 20),
                  const _Stats(),
                  const SizedBox(height: 20),
                  const DeviceSupportCard(),
                ];
                final side = <Widget>[
                  SectionHeader(
                    title: s.t('recent_conversations'),
                    actionLabel: s.t('see_all'),
                    onAction: () => MainShell.goTo(context, AppTab.history),
                  ),
                  const _RecentConversations(),
                  const SizedBox(height: 12),
                  SectionHeader(
                    title: s.t('favorite_phrases'),
                    actionLabel: s.t('see_all'),
                    onAction: () => Navigator.pushNamed(context, Routes.favorites),
                  ),
                  const _FavoritePhrases(),
                  const SizedBox(height: 12),
                  SectionHeader(title: s.t('tips')),
                  const _Tips(),
                  const SizedBox(height: 16),
                  const DisclaimerBanner(compact: true),
                ];
                // Wide windows: two columns instead of one very long, stretched column.
                if (constraints.crossAxisExtent >= 820) {
                  return SliverToBoxAdapter(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 11, child: Column(children: main)),
                        const SizedBox(width: 24),
                        Expanded(flex: 9, child: Column(children: side)),
                      ],
                    ),
                  );
                }
                return SliverList.list(children: [...main, const SizedBox(height: 12), ...side]);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _StartTranslationCard extends StatelessWidget {
  const _StartTranslationCard();

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final s = lang.strings;
    final text = Theme.of(context).textTheme;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(28),
        onTap: () => Navigator.pushNamed(context, Routes.translator),
        child: Ink(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: AppColors.brandGradient,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(color: AppColors.brandBlue.withValues(alpha: 0.30), blurRadius: 24, offset: const Offset(0, 12)),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(Icons.forum_rounded, color: Colors.white, size: 28),
                  ),
                  const Spacer(),
                  _langTag(lang.staffLanguage.shortLabel),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 6),
                    child: Icon(Icons.sync_alt_rounded, color: Colors.white, size: 18),
                  ),
                  _langTag(lang.patientLanguage.shortLabel),
                ],
              ),
              const SizedBox(height: 18),
              Text(s.t('start_translation'), style: text.headlineSmall?.copyWith(color: Colors.white)),
              const SizedBox(height: 4),
              Text(
                s.t('start_translation_sub'),
                style: text.bodyMedium?.copyWith(color: Colors.white.withValues(alpha: 0.9)),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Start now',
                      style: text.labelLarge?.copyWith(color: AppColors.brandBlue),
                    ),
                    const SizedBox(width: 6),
                    const Icon(Icons.arrow_forward_rounded, color: AppColors.brandBlue, size: 18),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _langTag(String label) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.18),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
      );
}

class _QuickActions extends StatelessWidget {
  const _QuickActions();

  @override
  Widget build(BuildContext context) {
    final s = context.watch<LanguageProvider>().strings;
    final items = [
      (Icons.menu_book_rounded, s.t('phrasebook'), AppColors.brandTeal,
          () => MainShell.goTo(context, AppTab.phrasebook)),
      (Icons.emergency_rounded, 'Emergency', AppColors.danger,
          () => Navigator.pushNamed(context, Routes.phraseCategory, arguments: 'emergencies')),
      (Icons.star_rounded, s.t('favorites'), AppColors.warning,
          () => Navigator.pushNamed(context, Routes.favorites)),
      (Icons.history_rounded, s.t('nav_history'), AppColors.brandBlue,
          () => MainShell.goTo(context, AppTab.history)),
    ];
    return Row(
      children: [
        for (final (icon, label, color, onTap) in items)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: _QuickAction(icon: icon, label: label, color: color, onTap: onTap),
            ),
          ),
      ],
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({required this.icon, required this.label, required this.color, required this.onTap});

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(14)),
                child: Icon(icon, color: color),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Stats extends StatelessWidget {
  const _Stats();

  @override
  Widget build(BuildContext context) {
    final s = context.watch<LanguageProvider>().strings;
    final conversations = context.watch<ConversationProvider>().conversations;
    final favorites = context.watch<FavoritesProvider>().ids.length;
    final phrases = context.watch<PhrasebookProvider>().phrases.length;
    final turns = conversations.fold<int>(0, (sum, c) => sum + c.messageCount);
    return Row(
      children: [
        _StatTile(value: '${conversations.length}', label: s.t('saved'), icon: Icons.bookmark_rounded),
        const SizedBox(width: 10),
        _StatTile(value: '$turns', label: 'Turns', icon: Icons.swap_vert_rounded),
        const SizedBox(width: 10),
        _StatTile(value: '$favorites', label: s.t('favorites'), icon: Icons.star_rounded),
        const SizedBox(width: 10),
        _StatTile(value: '$phrases', label: 'Phrases', icon: Icons.offline_bolt_rounded),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.value, required this.label, required this.icon});

  final String value;
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: scheme.primary),
          const SizedBox(height: 6),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: double.tryParse(value) ?? 0),
            duration: const Duration(milliseconds: 700),
            curve: Curves.easeOutCubic,
            builder: (context, v, _) =>
                Text(v.round().toString(), style: Theme.of(context).textTheme.titleLarge),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _RecentConversations extends StatelessWidget {
  const _RecentConversations();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ConversationProvider>();
    if (provider.isLoading) {
      return const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator()));
    }
    if (provider.error != null) {
      return Card(
        child: ListTile(
          leading: const Icon(Icons.cloud_off_rounded),
          title: const Text('Could not load conversations'),
          subtitle: Text(provider.error!),
          trailing: TextButton(onPressed: provider.retry, child: const Text('Retry')),
        ),
      );
    }
    final items = provider.conversations.take(3).toList();
    if (items.isEmpty) {
      return const Card(
        child: ListTile(
          leading: Icon(Icons.chat_bubble_outline_rounded),
          title: Text('No saved conversations yet'),
          subtitle: Text('Conversations appear here after both people agree to save them.'),
        ),
      );
    }
    return Card(
      child: Column(
        children: [
          for (final c in items)
            ListTile(
              leading: CircleAvatar(
                backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                child: const Icon(Icons.forum_rounded, size: 20),
              ),
              title: Text(c.title, maxLines: 1, overflow: TextOverflow.ellipsis),
              subtitle: Text(
                '${DateFormatter.friendly(c.updatedAt)} · ${c.messageCount} turns',
                maxLines: 1,
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => Navigator.pushNamed(context, Routes.conversationDetail, arguments: c.id),
            ),
        ],
      ),
    );
  }
}

class _FavoritePhrases extends StatelessWidget {
  const _FavoritePhrases();

  @override
  Widget build(BuildContext context) {
    final ids = context.watch<FavoritesProvider>().ids;
    final phrasebook = context.watch<PhrasebookProvider>();
    final favorites = ids.map(phrasebook.byId).whereType<Phrase>().take(6).toList();
    if (favorites.isEmpty) {
      return Card(
        child: ListTile(
          leading: const Icon(Icons.star_outline_rounded),
          title: const Text('No favourites yet'),
          subtitle: const Text('Tap the star on any phrase to keep it here.'),
          onTap: () => MainShell.goTo(context, AppTab.phrasebook),
        ),
      );
    }
    return SizedBox(
      height: 128,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          for (final p in favorites)
            Padding(
              padding: const EdgeInsets.only(right: 10),
              child: SizedBox(
                width: 210,
                child: Card(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => Navigator.pushNamed(context, Routes.phraseDetail, arguments: p.id),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(CategoryStyle.of(p.category).icon,
                              size: 18, color: CategoryStyle.of(p.category).color),
                          const SizedBox(height: 8),
                          Text(p.english,
                              maxLines: 2, overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.titleSmall),
                          const Spacer(),
                          Text(p.kinyarwanda,
                              maxLines: 1, overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: AppColors.patientSide, fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Tips extends StatelessWidget {
  const _Tips();

  static const _tips = [
    (Icons.short_text_rounded, 'Keep sentences short', 'One idea per message translates more safely than a long paragraph.'),
    (Icons.pin_rounded, 'Write numbers as digits', 'Write "2 tablets" rather than "two tablets" so doses are checked automatically.'),
    (Icons.fact_check_rounded, 'Check the meaning', 'Use "Check meaning" to translate a reply back and confirm nothing changed.'),
    (Icons.record_voice_over_rounded, 'Let the patient choose', 'The patient can type, speak, or point at a phrase. Never rush them.'),
    (Icons.support_agent_rounded, 'Know when to escalate', 'For consent, bad news or complex diagnoses, call a professional interpreter.'),
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 132,
      child: PageView.builder(
        controller: PageController(viewportFraction: 0.9),
        padEnds: false,
        itemCount: _tips.length,
        itemBuilder: (context, i) {
          final (icon, title, body) = _tips[i];
          return Padding(
            padding: const EdgeInsets.only(right: 10),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(icon, color: Theme.of(context).colorScheme.primary),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title, style: Theme.of(context).textTheme.titleSmall),
                          const SizedBox(height: 4),
                          Text(body, style: Theme.of(context).textTheme.bodySmall, maxLines: 4, overflow: TextOverflow.ellipsis),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
