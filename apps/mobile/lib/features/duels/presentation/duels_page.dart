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
            ? const Center(
                child: Text(
                  'Pas de duel en cours. Reviens demain matin !',
                  textAlign: TextAlign.center,
                ),
              )
            : Column(
                children: [
                  const Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: AreneTokens.space12,
                      vertical: AreneTokens.space8,
                    ),
                    child: SeasonSubtabs(selected: 'En cours'),
                  ),
                  Expanded(
                    child: PageView.builder(
                      key: const ValueKey('duels-page-view'),
                      scrollDirection: Axis.vertical,
                      itemCount: state.items.length + 1,
                      onPageChanged: (index) {
                        final remaining = state.items.length - index;
                        if (remaining <= 3 && state.hasMore) {
                          ref.read(duelsControllerProvider).loadNext();
                        }
                      },
                      itemBuilder: (context, index) {
                        if (index >= state.items.length) {
                          return const Center(
                            child: Text(
                              'Tu as vu tous les duels du jour. Verdict à 21 h.',
                              textAlign: TextAlign.center,
                            ),
                          );
                        }
                        return DuelScreen(
                          key: ValueKey('duel-page-${state.items[index].id}'),
                          duel: state.items[index],
                          isActive: true,
                          embedded: true,
                        );
                      },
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
}
