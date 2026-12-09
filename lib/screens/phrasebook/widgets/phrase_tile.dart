import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/category_style.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../models/phrase.dart';
import '../../../navigation/app_router.dart';
import '../../../providers/favorites_provider.dart';

class PhraseTile extends StatelessWidget {
  const PhraseTile({super.key, required this.phrase, this.showCategory = false});

  final Phrase phrase;
  final bool showCategory;

  @override
  Widget build(BuildContext context) {
    final favorite = context.select<FavoritesProvider, bool>((f) => f.isFavorite(phrase.id));
    final style = CategoryStyle.of(phrase.category);
    final text = Theme.of(context).textTheme;
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => Navigator.pushNamed(context, Routes.phraseDetail, arguments: phrase.id),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 6, 12),
          child: Row(
            children: [
              if (showCategory) ...[
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: style.color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(style.icon, size: 18, color: style.color),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(phrase.english, style: text.titleSmall),
                    const SizedBox(height: 3),
                    Text(
                      phrase.kinyarwanda,
                      style: text.bodyMedium?.copyWith(color: AppColors.patientSide, fontWeight: FontWeight.w600),
                    ),
                    if (phrase.source == PhraseSource.community) ...[
                      const SizedBox(height: 6),
                      const Pill(label: 'Reviewed correction', color: AppColors.success, icon: Icons.verified_rounded),
                    ],
                  ],
                ),
              ),
              IconButton(
                tooltip: favorite ? 'Remove from favourites' : 'Add to favourites',
                icon: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
                  child: Icon(
                    favorite ? Icons.star_rounded : Icons.star_outline_rounded,
                    key: ValueKey(favorite),
                    color: favorite ? AppColors.warning : null,
                  ),
                ),
                onPressed: () => context.read<FavoritesProvider>().toggle(phrase.id),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
