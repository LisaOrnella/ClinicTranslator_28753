import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/state_views.dart';
import '../../models/phrase.dart';
import '../../providers/favorites_provider.dart';
import '../../providers/phrasebook_provider.dart';
import 'widgets/phrase_tile.dart';
import '../../core/widgets/responsive.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ids = context.watch<FavoritesProvider>().ids;
    final phrasebook = context.watch<PhrasebookProvider>();
    final phrases = ids.map(phrasebook.byId).whereType<Phrase>().toList()
      ..sort((a, b) => a.english.compareTo(b.english));

    return Scaffold(
      appBar: AppBar(title: const Text('Favourite phrases')),
      body: ResponsiveBody(maxWidth: 760, child: phrasebook.isLoading
          ? const LoadingView()
          : phrases.isEmpty
              ? const EmptyView(
                  icon: Icons.star_outline_rounded,
                  title: 'No favourites yet',
                  message: 'Tap the star next to a phrase to keep it here for quick access, even offline.',
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                  itemCount: phrases.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, i) => PhraseTile(phrase: phrases[i], showCategory: true),
                )),
    );
  }
}
