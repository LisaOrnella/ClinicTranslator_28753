import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/category_style.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/phrase_search.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/state_views.dart';
import '../../models/phrase.dart';
import '../../navigation/app_router.dart';
import '../../providers/phrasebook_provider.dart';
import 'widgets/phrase_tile.dart';
import '../../core/widgets/responsive.dart';

/// Offline phrasebook: search, category filters, categories and recents.
class PhrasebookScreen extends StatefulWidget {
  const PhrasebookScreen({super.key, this.standalone = false});

  /// True when opened as its own page (with a back button) instead of a tab.
  final bool standalone;

  @override
  State<PhrasebookScreen> createState() => _PhrasebookScreenState();
}

class _PhrasebookScreenState extends State<PhrasebookScreen> {
  final _search = TextEditingController();
  String _query = '';
  String? _category;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PhrasebookProvider>();
    final body = _buildBody(context, provider);
    if (widget.standalone) {
      return Scaffold(appBar: AppBar(title: const Text('Phrasebook')), body: ResponsiveBody(maxWidth: 1000, child: body));
    }
    return SafeArea(child: body);
  }

  Widget _buildBody(BuildContext context, PhrasebookProvider provider) {
    if (provider.isLoading) return const LoadingView(message: 'Loading phrases…');
    if (provider.error != null) return ErrorView(message: provider.error!, onRetry: provider.load);

    final filtering = _query.isNotEmpty || _category != null;
    final results = PhraseSearch.search(provider.phrases, query: _query, category: _category);
    final text = Theme.of(context).textTheme;

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!widget.standalone)
                  Row(
                    children: [
                      Expanded(child: Text('Phrasebook', style: text.headlineMedium)),
                      const Pill(label: 'Works offline', color: AppColors.success, icon: Icons.wifi_off_rounded),
                    ],
                  ),
                if (!widget.standalone) const SizedBox(height: 4),
                Text(
                  '${provider.phrases.length} clinic phrases in English and Kinyarwanda'
                  '${provider.communityCount > 0 ? ' (${provider.communityCount} reviewed corrections)' : ''}.',
                  style: text.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _search,
                  onChanged: (v) => setState(() => _query = v),
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'Search in English or Kinyarwanda',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _query.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Clear search',
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () => setState(() {
                              _search.clear();
                              _query = '';
                            }),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: SizedBox(
            height: 56,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 4),
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: const Text('All'),
                    selected: _category == null,
                    onSelected: (_) => setState(() => _category = null),
                  ),
                ),
                for (final c in provider.categories)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      avatar: Icon(CategoryStyle.of(c.id).icon, size: 16, color: CategoryStyle.of(c.id).color),
                      label: Text(c.english),
                      selected: _category == c.id,
                      onSelected: (selected) => setState(() => _category = selected ? c.id : null),
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (filtering) ..._results(results) else ..._overview(context, provider),
        const SliverPadding(
          padding: EdgeInsets.fromLTRB(20, 8, 20, 32),
          sliver: SliverToBoxAdapter(child: DisclaimerBanner(compact: true)),
        ),
      ],
    );
  }

  List<Widget> _results(List<Phrase> results) {
    if (results.isEmpty) {
      return [
        const SliverToBoxAdapter(
          child: EmptyView(
            icon: Icons.search_off_rounded,
            title: 'No phrases found',
            message: 'Try another word, or check the spelling. You can also use the translator for any sentence.',
          ),
        ),
      ];
    }
    return [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
        sliver: SliverList.separated(
          itemCount: results.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (context, i) => PhraseTile(phrase: results[i], showCategory: _category == null),
        ),
      ),
    ];
  }

  List<Widget> _overview(BuildContext context, PhrasebookProvider provider) {
    final recent = provider.recentPhrases;
    return [
      if (recent.isNotEmpty) ...[
        const SliverPadding(
          padding: EdgeInsets.fromLTRB(20, 12, 20, 0),
          sliver: SliverToBoxAdapter(child: SectionHeader(title: 'Recently used')),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverList.separated(
            itemCount: recent.take(3).length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, i) => PhraseTile(phrase: recent[i], showCategory: true),
          ),
        ),
      ],
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
        sliver: SliverToBoxAdapter(
          child: SectionHeader(
            title: 'Categories',
            actionLabel: 'Favourites',
            onAction: () => Navigator.pushNamed(context, Routes.favorites),
          ),
        ),
      ),
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        sliver: SliverGrid.builder(
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 220,
            mainAxisExtent: 112,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
          ),
          itemCount: provider.categories.length,
          itemBuilder: (context, i) {
            final c = provider.categories[i];
            final style = CategoryStyle.of(c.id);
            final count = provider.phrases.where((p) => p.category == c.id).length;
            return Card(
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => Navigator.pushNamed(context, Routes.phraseCategory, arguments: c.id),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: style.color.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(style.icon, color: style.color, size: 20),
                          ),
                          const Spacer(),
                          Text('$count', style: Theme.of(context).textTheme.labelLarge),
                        ],
                      ),
                      const Spacer(),
                      Text(c.english, style: Theme.of(context).textTheme.titleSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                      Text(
                        c.kinyarwanda,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.patientSide),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    ];
  }
}
