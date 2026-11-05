import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/design/arene_palette.dart';
import '../../../core/design/arene_colors.dart';
import '../../../core/design/arene_images.dart';
import '../../../core/design/arene_text.dart';
import '../../../core/design/camp_palette.dart';
import '../../../core/design/tokens.dart';
import '../../../core/widgets/arene_logo.dart';
import '../../../core/widgets/badge_earned_overlay.dart';
import '../../duels/domain/duel.dart';
import '../../duels/presentation/duel_media.dart';
import '../../profile/domain/profile.dart';
import '../../profile/presentation/profile_providers.dart';
import '../domain/official_verdict.dart';
import '../domain/verdict.dart';
import 'verdict_providers.dart';

class DecisiveVoicePage extends ConsumerStatefulWidget {
  const DecisiveVoicePage({super.key, required this.duelId});

  final String duelId;

  @override
  ConsumerState<DecisiveVoicePage> createState() => _DecisiveVoicePageState();
}

class _DecisiveVoicePageState extends ConsumerState<DecisiveVoicePage> {
  var _profileRefreshScheduled = false;
  var _badgeAnimationScheduled = false;

  @override
  Widget build(BuildContext context) {
    final officialVerdict = ref.watch(
      officialDuelVerdictProvider(widget.duelId),
    );
    final profile = ref.watch(myProfileProvider);
    return Scaffold(
      backgroundColor: AreneColors.abyss,
      appBar: AppBar(
        backgroundColor: AreneColors.abyss,
        leading: IconButton(
          tooltip: 'Retour',
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back),
        ),
        title: const AreneLogo(),
        centerTitle: true,
      ),
      body: SafeArea(
        child: officialVerdict.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) => _VerdictRetryMessage(
            message: 'Une erreur est survenue. Réessaie.',
            onRetry: () =>
                ref.invalidate(officialDuelVerdictProvider(widget.duelId)),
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
            if (verdict.isDecisiveVoter != true) {
              return _VerdictRetryMessage(
                message: verdict.isDecisiveVoter == false
                    ? 'Cette voix ne donne pas accès à cet écran.'
                    : 'La confirmation de ta voix n’est pas encore disponible.',
                onRetry: () =>
                    ref.invalidate(officialDuelVerdictProvider(widget.duelId)),
              );
            }
            final displayVerdict = displayVerdictFromOfficial(verdict);
            if (displayVerdict == null) {
              return _VerdictRetryMessage(
                message: 'Le résultat n’est pas encore prêt. Reviens dans un instant.',
                onRetry: () =>
                    ref.invalidate(officialDuelVerdictProvider(widget.duelId)),
              );
            }
            if (verdict.myVoteCandidateId != verdict.winnerId) {
              return _VerdictRetryMessage(
                message:
                    'La confirmation de ta voix ne correspond pas au résultat.',
                onRetry: () =>
                    ref.invalidate(officialDuelVerdictProvider(widget.duelId)),
              );
            }
            _scheduleRewardRefresh(verdict);
            return _DecisiveVoiceContent(
              official: verdict,
              verdict: displayVerdict,
              profile: profile,
            );
          },
        ),
      ),
    );
  }

  void _scheduleRewardRefresh(OfficialVerdict verdict) {
    if (!_profileRefreshScheduled) {
      _profileRefreshScheduled = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ref.invalidate(myProfileProvider);
        ref.invalidate(currentFlairProvider);
      });
    }
    final badge = verdict.badgesEarned.firstOrNull;
    final image = badge == null ? null : _badgeImageForCode(badge.code);
    if (_badgeAnimationScheduled || badge == null || image == null) return;
    _badgeAnimationScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(
        Navigator.of(context, rootNavigator: true).push<void>(
          MaterialPageRoute<void>(
            fullscreenDialog: true,
            builder: (_) => Scaffold(
              backgroundColor: AreneColors.abyss,
              body: BadgeEarnedOverlay(image: image, name: badge.name),
            ),
          ),
        ),
      );
    });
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
  const _DecisiveVoiceContent({
    required this.official,
    required this.verdict,
    required this.profile,
  });

  final OfficialVerdict official;
  final Verdict verdict;
  final AsyncValue<UserProfile> profile;

  @override
  Widget build(BuildContext context) {
    final winner = verdict.winner;
    final campColor = CampPalette.colorFor(
      winner.campColorId,
      fallback: winner.camp == DuelCamp.a
          ? AreneColors.campA
          : AreneColors.campB,
    );
    final mediaHeight = MediaQuery.sizeOf(context).height * .42;
    final earnedBadge = official.badgesEarned.firstOrNull;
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
                    const TextSpan(text: 'Il a manqué '),
                    TextSpan(
                      text: '${verdict.voteMargin}',
                      style: const TextStyle(color: AreneColors.gold),
                    ),
                    const TextSpan(text: ' voix à '),
                    TextSpan(
                      text: verdict.loser.name,
                      style: TextStyle(color: campColor),
                    ),
                    const TextSpan(text: '.'),
                  ],
                ),
                style: AreneText.decisiveWinner.copyWith(
                  color: AreneColors.ivory,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            Text(
              'La tienne a tenu.',
              textAlign: TextAlign.center,
              style: AreneText.decisiveMargin.copyWith(
                color: AreneColors.ivory,
              ),
            ),
            const SizedBox(height: AreneTokens.space8),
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
                      mediaType: winner.mediaType,
                      imageUrl: winner.imageUrl,
                      videoUrl: winner.videoUrl,
                      allowVideoPlayback: false,
                      campColor: campColor,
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
                    bottom: AreneTokens.space12,
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AreneTokens.space12,
                          vertical: AreneTokens.space8,
                        ),
                        decoration: BoxDecoration(
                          color: campColor,
                          borderRadius: BorderRadius.circular(
                            AreneTokens.radiusPill,
                          ),
                        ),
                        child: Text(
                          '${winner.name} · ${winner.campName ?? 'Camp'}',
                          textAlign: TextAlign.center,
                          style: AreneText.labelLarge.copyWith(
                            color: AreneColors.abyss,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: AreneTokens.space12,
                    left: AreneTokens.space12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AreneTokens.space12,
                        vertical: AreneTokens.space8,
                      ),
                      decoration: BoxDecoration(
                        color: campColor,
                        borderRadius: BorderRadius.circular(
                          AreneTokens.radiusPill,
                        ),
                      ),
                      child: Text(
                        'Voix décisive',
                        style: AreneText.labelMedium.copyWith(
                          color: AreneColors.abyss,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AreneTokens.space8),
            Text(
              profile.when(
                data: (value) =>
                    'Tu as ${value.decidingVotes ?? 0} voix décisives sur ton profil',
                loading: () => 'Actualisation de ton profil…',
                error: (error, stackTrace) =>
                    'Le compteur de voix décisives est indisponible.',
              ),
              textAlign: TextAlign.center,
              style: AreneText.labelMedium.copyWith(
                color: context.palette.secondaryText,
              ),
            ),
            if (official.predictionCorrect == true &&
                (official.flairEarned ?? 0) > 0) ...[
              const SizedBox(height: AreneTokens.space4),
              Text(
                '+${official.flairEarned} flair',
                textAlign: TextAlign.center,
                style: AreneText.labelLarge.copyWith(color: AreneColors.gold),
              ),
            ],
            const SizedBox(height: AreneTokens.space12),
            _ShareButton(onPressed: () => _share(context, winner.name)),
            if (earnedBadge != null) ...[
              const SizedBox(height: AreneTokens.space8),
              TextButton.icon(
                onPressed: () => context.go('/profil?tab=badges'),
                icon: const Icon(Icons.workspace_premium_outlined),
                label: const Text('Voir mes badges'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _share(BuildContext context, String winnerName) async {
    try {
      await SharePlus.instance.share(
        ShareParams(text: 'Ma voix a tenu pour $winnerName sur Arène !'),
      );
    } on PlatformException catch (error, stackTrace) {
      debugPrint('Échec du partage de la voix décisive : $error\n$stackTrace');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Impossible d’ouvrir le partage.')),
        );
      }
    } on MissingPluginException catch (error, stackTrace) {
      debugPrint('Partage indisponible sur cet appareil : $error\n$stackTrace');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Le partage est indisponible ici.')),
        );
      }
    }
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

String? _badgeImageForCode(String code) => switch (code) {
  'voter-decisive-voice' => AreneImages.badges.votantVoixDecisive,
  'voter-streak' => AreneImages.badges.votantSerie,
  'voter-oracle' => AreneImages.badges.votantOracle,
  'creator-first-victory' => AreneImages.badges.createurPremiereVictoire,
  'creator-comeback' => AreneImages.badges.createurRemontee,
  'creator-unbeaten' => AreneImages.badges.createurInvaincu,
  'tribe-loudest-cry' => AreneImages.badges.tribuPlusGrandCri,
  'tribe-champion' => AreneImages.badges.tribuChampionne,
  'tribe-loyal' => AreneImages.badges.tribuFidele,
  _ => null,
};
