import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/arene_colors.dart';
import '../../../core/design/arene_images.dart';
import '../../../core/design/tokens.dart';
import '../../../core/widgets/glow_image.dart';
import '../../../core/widgets/neon_button.dart';
import '../domain/verdict.dart';
import 'verdict_providers.dart';

class DecisiveVoicePage extends ConsumerWidget {
  const DecisiveVoicePage({super.key, required this.duelId});

  final String duelId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final verdicts = ref.watch(dayVerdictsProvider);
    return Scaffold(
      backgroundColor: AreneColors.night,
      body: SafeArea(
        child: verdicts.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) => Center(
            child: Text(
              'Impossible de charger ta voix décisive.',
              style: Theme.of(context).textTheme.bodyLarge
                  ?.copyWith(color: AreneColors.error),
            ),
          ),
          data: (items) {
            final matches = items.where((item) => item.duel.id == duelId);
            if (matches.isEmpty) {
              return const Center(child: Text('Ce verdict est introuvable.'));
            }
            return _DecisiveVoiceContent(verdict: matches.first);
          },
        ),
      ),
    );
  }
}

class _DecisiveVoiceContent extends StatelessWidget {
  const _DecisiveVoiceContent({required this.verdict});

  final Verdict verdict;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AreneTokens.space24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.workspace_premium,
              size: 72,
              color: AreneColors.gold,
            ),
            const SizedBox(height: AreneTokens.space12),
            Text(
              '${verdict.winner.name} gagne avec '
              '${verdict.voteMargin} voix d’avance !',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(color: AreneColors.ivory),
            ),
            const SizedBox(height: AreneTokens.space8),
            Text(
              'Ta voix a tenu.',
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(color: AreneColors.gold),
            ),
            const SizedBox(height: AreneTokens.space24),
            GlowImage(
              image: AreneImages.badges.votantVoixDecisive,
              size: 160,
              glowColor: AreneColors.gold,
              intensite: .8,
              semanticLabel: 'Badge Voix décisive',
            ),
            const SizedBox(height: AreneTokens.space24),
            NeonButton(
              label: 'Partager sur WhatsApp',
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Le partage arrive bientôt')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
