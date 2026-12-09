import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/category_style.dart';
import '../../core/widgets/state_views.dart';
import '../../providers/phrasebook_provider.dart';
import 'widgets/phrase_tile.dart';
import '../../core/widgets/responsive.dart';

class PhraseCategoryScreen extends StatelessWidget {
  const PhraseCategoryScreen({super.key, required this.categoryId});
  final String categoryId;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PhrasebookProvider>();
    final category = provider.category(categoryId);
    final style = CategoryStyle.of(categoryId);
    final phrases = provider.phrases.where((p) => p.category == categoryId).toList();

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Icon(style.icon, color: style.color),
            const SizedBox(width: 10),
            Flexible(child: Text(category?.english ?? 'Phrases', overflow: TextOverflow.ellipsis)),
          ],
        ),
      ),
      body: ResponsiveBody(maxWidth: 760, child: provider.isLoading
          ? const LoadingView()
          : provider.error != null
              ? ErrorView(message: provider.error!, onRetry: provider.load)
              : phrases.isEmpty
                  ? const EmptyView(
                      icon: Icons.menu_book_rounded,
                      title: 'No phrases here yet',
                      message: 'Approved corrections will appear in this category.',
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                      itemCount: phrases.length + 1,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, i) {
                        if (i == 0) {
                          return Text(
                            '${category?.kinyarwanda ?? ''} · ${phrases.length} phrases',
                            style: Theme.of(context).textTheme.bodyMedium,
                          );
                        }
                        return PhraseTile(phrase: phrases[i - 1]);
                      },
                    )),
    );
  }
}
