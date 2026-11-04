import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/arene_palette.dart';
import '../../../core/design/arene_colors.dart';
import '../../../core/design/tokens.dart';
import '../../../core/widgets/season_subtabs.dart';
import '../data/fake_season_repository.dart';

class SeasonPage extends StatelessWidget {
  const SeasonPage({super.key});

  @override
  Widget build(BuildContext context) => const _SeasonUnavailablePage(
    selectedTab: 'Saison',
    message: 'La saison n’a pas encore commencé.',
  );
}

class RankingPage extends StatelessWidget {
  const RankingPage({super.key});

  @override
  Widget build(BuildContext context) => const _SeasonUnavailablePage(
    selectedTab: 'Classement',
    message: 'Le classement apparaîtra au début de la saison.',
  );
}

class _SeasonUnavailablePage extends StatelessWidget {
  const _SeasonUnavailablePage({
    required this.selectedTab,
    required this.message,
  });

  final String selectedTab;
  final String message;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: context.palette.background,
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(AreneTokens.space12),
        children: [
          SeasonSubtabs(selected: selectedTab),
          const SizedBox(height: AreneTokens.space24),
          Text(
            selectedTab,
            style: Theme.of(context).textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AreneTokens.space12),
          Text(
            message,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: context.palette.secondaryText),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ),
  );
}

class SeasonCreditsPage extends ConsumerStatefulWidget {
  const SeasonCreditsPage({super.key, required this.seasonId});

  final String seasonId;

  @override
  ConsumerState<SeasonCreditsPage> createState() => _SeasonCreditsPageState();
}

class _SeasonCreditsPageState extends ConsumerState<SeasonCreditsPage> {
  final List<String?> _cursors = [null];
  var _pageIndex = 0;

  @override
  Widget build(BuildContext context) {
    final page = ref.watch(
      seasonCreditsProvider((widget.seasonId, _cursors[_pageIndex])),
    );
    return Scaffold(
      backgroundColor: context.palette.background,
      appBar: AppBar(
        backgroundColor: context.palette.background,
        title: const Text('Générique de la saison'),
        leading: IconButton(
          onPressed: () => context.pop(),
          tooltip: 'Retour',
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: page.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(AreneTokens.space16),
            child: Text(
              'Une erreur est survenue. Réessaie.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: AreneColors.error),
            ),
          ),
        ),
        data: (credits) => ListView(
          padding: const EdgeInsets.all(AreneTokens.space16),
          children: [
            Text(
              'Les personnes ayant voté',
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AreneTokens.space8),
            if (credits.names.isEmpty)
              Text(
                'Aucun nom à afficher pour cette page.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: context.palette.secondaryText),
              )
            else
              for (final name in credits.names)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: AreneTokens.space2,
                  ),
                  child: Text(name, textAlign: TextAlign.center),
                ),
            const SizedBox(height: AreneTokens.space16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  onPressed: _pageIndex == 0
                      ? null
                      : () => setState(() => _pageIndex--),
                  child: const Text('Précédent'),
                ),
                Text('Page ${_pageIndex + 1}'),
                TextButton(
                  onPressed: _canGoNext(credits.nextCursor)
                      ? () => _goNext(credits.nextCursor!)
                      : null,
                  child: const Text('Suivant'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  bool _canGoNext(String? cursor) {
    if (cursor == null) return false;
    final knownPage = _cursors.indexOf(cursor);
    return knownPage == -1 || knownPage > _pageIndex;
  }

  void _goNext(String cursor) {
    final knownPage = _cursors.indexOf(cursor);
    setState(() {
      if (knownPage > _pageIndex) {
        _pageIndex = knownPage;
        return;
      }
      _cursors.removeRange(_pageIndex + 1, _cursors.length);
      _cursors.add(cursor);
      _pageIndex++;
    });
  }
}
