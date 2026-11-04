import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/arene_palette.dart';
import '../../../core/design/arene_colors.dart';
import '../../../core/design/arene_text.dart';
import '../../../core/design/tokens.dart';
import '../../../core/widgets/arene_logo.dart';
import '../../duels/domain/duel.dart';
import '../../duels/presentation/duel_media.dart';
import '../domain/official_verdict.dart';
import '../domain/verdict.dart';
import 'verdict_providers.dart';

class DecisiveVoicePage extends ConsumerWidget {
  const DecisiveVoicePage({super.key, required this.duelId});

  final String duelId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final officialVerdict = ref.watch(officialDuelVerdictProvider(duelId));
    return Scaffold(
      backgroundColor: context.palette.background,
      appBar: AppBar(
        backgroundColor: context.palette.background,
        leading: IconButton(
          tooltip: 'Retour',
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back),
        ),
        title: const AreneLogo(),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Actualiser',
            onPressed: () =>
                ref.invalidate(officialDuelVerdictProvider(duelId)),
            icon: const Icon(Icons.refresh),
          ),
          PopupMenuButton<void>(
            tooltip: 'Options',
            icon: const Icon(Icons.more_vert),
            itemBuilder: (_) => const [
              PopupMenuItem<void>(enabled: false, child: Text('Voix décisive')),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: officialVerdict.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) => _VerdictRetryMessage(
            message: 'Une erreur est survenue. Réessaie.',
            onRetry: () => ref.invalidate(officialDuelVerdictProvider(duelId)),
          ),
          data: (verdict) {
            if (verdict.status == OfficialVerdictStatus.sealed) {
              return Center(
                child: Text(
                  'Le verdict reste scellé jusqu’à '
                  '${verdict.revealAt.toLocal().hour.toString().padLeft(2, '0')} h.',
                  textAlign: TextAlign.center,
                  style: AreneText.bodyMedium.copyWith(
                    color: AreneColors.ivory,
                  ),
                ),
              );
            }
            if (verdict.winnerId == null) {
              return const Center(
                child: Text('Le verdict officiel confirme une égalité.'),
              );
            }
            final displayVerdict = displayVerdictFromOfficial(verdict);
            if (displayVerdict == null) {
              return _VerdictRetryMessage(
                message: 'Le résultat n’est pas encore prêt. Reviens dans un instant.',
                onRetry: () =>
                    ref.invalidate(officialDuelVerdictProvider(duelId)),
              );
            }
            return _DecisiveVoiceContent(verdict: displayVerdict);
          },
        ),
      ),
    );
  }
}

class _VerdictRetryMessage extends StatelessWidget {
  const _VerdictRetryMessage({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(AreneTokens.space24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: AreneTokens.space8),
          TextButton(onPressed: onRetry, child: const Text('Réessayer')),
        ],
      ),
    ),
  );
}

class _DecisiveVoiceContent extends StatelessWidget {
  const _DecisiveVoiceContent({required this.verdict});

  final Verdict verdict;

  @override
  Widget build(BuildContext context) {
    final winner = verdict.winner;
    final campColor = winner.camp == DuelCamp.a
        ? AreneColors.campA
        : AreneColors.campB;
    final mediaHeight = MediaQuery.sizeOf(context).height * .4;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AreneTokens.space16,
          AreneTokens.space12,
          AreneTokens.space16,
          AreneTokens.space24,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: winner.name,
                      style: TextStyle(color: campColor),
                    ),
                    const TextSpan(text: ' gagne'),
                  ],
                ),
                style: AreneText.decisiveWinner.copyWith(
                  color: AreneColors.ivory,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: AreneTokens.space4),
            Text(
              'avec ${verdict.voteMargin} voix d’avance !',
              textAlign: TextAlign.center,
              style: AreneText.decisiveMargin.copyWith(
                color: AreneColors.ivory,
              ),
            ),
            Text(
              'La confirmation de ta voix décisive n’est pas encore disponible.',
              textAlign: TextAlign.center,
              style: AreneText.bodyMedium.copyWith(
                color: context.palette.secondaryText,
              ),
            ),
            const SizedBox(height: AreneTokens.space16),
            SizedBox(
              height: mediaHeight,
              width: double.infinity,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AreneTokens.radiusCard),
                    child: DuelMedia(
                      initial: winner.initial,
                      camp: winner.camp,
                      height: mediaHeight,
                    ),
                  ),
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(
                          AreneTokens.radiusCard,
                        ),
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            campColor.withValues(alpha: .08),
                            AreneColors.abyss.withValues(alpha: .82),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: AreneTokens.space16,
                    right: AreneTokens.space16,
                    bottom: AreneTokens.space16,
                    child: Text(
                      '${winner.name} · '
                      '${winner.camp == DuelCamp.a ? 'Camp Orange' : 'Camp Bleu'}',
                      textAlign: TextAlign.center,
                      style: AreneText.labelLarge.copyWith(
                        color: AreneColors.ivory,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AreneTokens.space8),
            Text(
              'Le média du candidat n’est pas encore disponible.',
              textAlign: TextAlign.center,
              style: AreneText.labelMedium.copyWith(
                color: context.palette.secondaryText,
              ),
            ),
            const SizedBox(height: AreneTokens.space16),
            _ShareButton(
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

class _ShareButton extends StatelessWidget {
  const _ShareButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AreneColors.success,
        borderRadius: BorderRadius.circular(AreneTokens.radiusPill),
        boxShadow: [
          BoxShadow(
            color: AreneColors.success.withValues(alpha: .3),
            blurRadius: AreneTokens.buttonGlowBlur,
          ),
        ],
      ),
      child: SizedBox(
        height: AreneTokens.buttonHeight,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onPressed,
            borderRadius: BorderRadius.circular(AreneTokens.radiusPill),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.share, color: AreneColors.abyss),
                const SizedBox(width: AreneTokens.space8),
                Text(
                  'Partager sur WhatsApp',
                  style: AreneText.labelLarge.copyWith(
                    color: AreneColors.abyss,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
