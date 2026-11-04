import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/arene_palette.dart';
import '../../../core/design/arene_colors.dart';
import '../../../core/design/tokens.dart';
import '../../../core/widgets/season_subtabs.dart';
import 'duel_card.dart';
import 'duel_providers.dart';

class DuelsPage extends ConsumerStatefulWidget {
  const DuelsPage({super.key});

  @override
  ConsumerState<DuelsPage> createState() => _DuelsPageState();
}

class _DuelsPageState extends ConsumerState<DuelsPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(duelsControllerProvider).loadNext();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(duelsControllerProvider).state;
    return Scaffold(
      backgroundColor: context.palette.background,
      body: SafeArea(
        child: !state.hasLoaded && state.isLoading
            ? const Center(child: CircularProgressIndicator())
            : state.items.isEmpty && state.error != null
            ? _initialError(context)
            : state.items.isEmpty
            ? Center(
                child: Text(
                  'Aucun duel disponible pour le moment.',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              )
            : ListView(
                padding: const EdgeInsets.all(AreneTokens.space12),
                children: [
                  const SeasonSubtabs(selected: 'En cours'),
                  Padding(
                    padding: const EdgeInsets.only(bottom: AreneTokens.space12),
                    child: Text(
                      'Duels en cours',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  for (final duel in state.items) ...[
                    DuelCard(duel: duel, compact: true),
                    const SizedBox(height: AreneTokens.space12),
                  ],
                  if (state.error != null) _paginationError(context),
                  if (state.isLoading)
                    const Center(child: CircularProgressIndicator())
                  else if (state.hasMore)
                    Center(
                      child: TextButton(
                        onPressed: () =>
                            ref.read(duelsControllerProvider).loadNext(),
                        child: const Text('Charger la suite'),
                      ),
                    ),
                ],
              ),
      ),
    );
  }

  Widget _initialError(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Impossible de charger les duels.',
          style: Theme.of(context).textTheme.bodyLarge
              ?.copyWith(color: AreneColors.error),
        ),
        TextButton(
          onPressed: () => ref.read(duelsControllerProvider).loadNext(),
          child: const Text('Réessayer'),
        ),
      ],
    ),
  );

  Widget _paginationError(BuildContext context) => Center(
    child: Column(
      children: [
        Text(
          'Impossible de charger la suite.',
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: AreneColors.error),
        ),
        TextButton(
          onPressed: () => ref.read(duelsControllerProvider).loadNext(),
          child: const Text('Réessayer'),
        ),
      ],
    ),
  );
}
