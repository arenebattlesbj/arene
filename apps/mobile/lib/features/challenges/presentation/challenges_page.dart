import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/design/arene_palette.dart';
import '../../../core/design/arene_colors.dart';
import '../../../core/design/arene_images.dart';
import '../../../core/design/tokens.dart';
import '../../../core/format/nombres.dart';
import '../../../core/widgets/arene_card.dart';
import '../../../core/widgets/glow_image.dart';
import '../../../core/widgets/neon_button.dart';
import '../data/challenge_repository.dart';
import '../domain/challenge.dart';
import 'challenge_providers.dart';

class ChallengesPage extends ConsumerStatefulWidget {
  const ChallengesPage({super.key, this.clock, this.shareToken});

  final DateTime Function()? clock;
  final String? shareToken;

  @override
  ConsumerState<ChallengesPage> createState() => _ChallengesPageState();
}

class _ChallengesPageState extends ConsumerState<ChallengesPage>
    with WidgetsBindingObserver {
  Timer? _countdownTimer;
  var _now = DateTime.now();

  DateTime get _currentTime => widget.clock?.call() ?? _now;

  Future<void> _recordShareOpen(String token) async {
    try {
      final recorded = await ref
          .read(challengeRepositoryProvider)
          .openShareLink(token);
      if (!mounted) return;
      if (recorded) {
        ref.invalidate(dailyChallengesProvider);
        _showChallengeMessage(
          context,
          'Merci, le partage a fait avancer une quête.',
        );
      }
    } on ChallengeRepositoryException catch (error, stackTrace) {
      debugPrint(
        'Échec de l’ouverture du partage de défi : $error\n$stackTrace',
      );
      if (mounted) {
        _showChallengeMessage(
          context,
          'Ce lien de défi n’est plus disponible.',
        );
      }
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (widget.clock == null) {
      _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted) return;
        final challenges = ref.read(dailyChallengesProvider).asData?.value;
        final flash = challenges?.flash;
        if (flash == null) return;
        final nextNow = DateTime.now();
        final label = flash.remainingLabel(_now);
        final nextLabel = flash.remainingLabel(nextNow);
        if (label != nextLabel) setState(() => _now = nextNow);
        if (flash.remainingAt(nextNow) == Duration.zero) {
          ref.invalidate(dailyChallengesProvider);
          _countdownTimer?.cancel();
        }
      });
    }
    if (widget.shareToken case final token?) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _recordShareOpen(token);
      });
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.invalidate(dailyChallengesProvider);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _countdownTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final daily = ref.watch(dailyChallengesProvider);
    return Scaffold(
      backgroundColor: context.palette.background,
      appBar: AppBar(
        title: Text('Défis', style: Theme.of(context).textTheme.titleLarge),
      ),
      body: SafeArea(
        top: false,
        child: daily.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) => Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Impossible de charger les défis.',
                  style: Theme.of(context).textTheme.bodyLarge
                      ?.copyWith(color: AreneColors.error),
                ),
                TextButton(
                  onPressed: () => ref.invalidate(dailyChallengesProvider),
                  child: const Text('Réessayer'),
                ),
              ],
            ),
          ),
          data: (challenges) => RefreshIndicator(
            color: AreneColors.action,
            backgroundColor: context.palette.card,
            onRefresh: () async {
              ref.invalidate(dailyChallengesProvider);
              await ref.read(dailyChallengesProvider.future);
            },
            child: _ChallengesFeed(challenges: challenges, now: _currentTime),
          ),
        ),
      ),
    );
  }
}

class _ChallengesFeed extends StatelessWidget {
  const _ChallengesFeed({required this.challenges, required this.now});

  final DailyChallenges challenges;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final visibleQuests = challenges.quests;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        AreneTokens.space12,
        AreneTokens.space8,
        AreneTokens.space12,
        AreneTokens.space32,
      ),
      children: [
        if (challenges.flash case final flash?)
          _FlashChallengeCard(challenge: flash, now: now, challengeId: flash.id)
        else if (challenges.activeChallenges.isEmpty)
          const Text('Aucun défi n’est ouvert actuellement.'),
        const SizedBox(height: AreneTokens.space12),
        if (visibleQuests.isEmpty && challenges.isServerData)
          const Text('Aucune quête disponible actuellement.')
        else
          _DailyQuestsCard(
            quests: visibleQuests,
            showReward: challenges.isServerData
                ? challenges.freezeAvailableAfterAllQuests
                : true,
          ),
        const SizedBox(height: AreneTokens.space12),
        if (challenges.streakDays != null &&
            challenges.streakHistory != null &&
            challenges.freezeCount != null)
          _StreakCard(
            days: challenges.streakDays!,
            history: challenges.streakHistory!,
            freezeCount: challenges.freezeCount!,
          )
        else if (challenges.isServerData)
          const AreneCard(child: Text('Ta série et ton gel apparaîtront ici.')),
        const SizedBox(height: AreneTokens.space20),
        if (challenges.sundayTheme case final theme?) ...[
          Text(
            'La suite de la semaine',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AreneTokens.space8),
          _SundayMeetupCard(
            challenge: challenges.sundayChallenge,
            theme: theme,
          ),
        ] else if (challenges.isServerData)
          const Text('Aucun rendez-vous photo n’est ouvert actuellement.'),
        const SizedBox(height: AreneTokens.space12),
        const _ChooseYourCampCard(),
      ],
    );
  }
}

class _FlashChallengeCard extends StatelessWidget {
  const _FlashChallengeCard({
    required this.challenge,
    required this.now,
    required this.challengeId,
  });

  final FlashChallenge challenge;
  final DateTime now;
  final String? challengeId;

  @override
  Widget build(BuildContext context) {
    final ended = challenge.remainingAt(now) == Duration.zero;
    return AreneCard(
      padding: const EdgeInsets.all(AreneTokens.space8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AreneTokens.radiusSmall),
                child: Stack(
                  children: [
                    _ChallengeCover(
                      mediaUrl: challenge.mediaUrl,
                      isSunset: false,
                      height: AreneTokens.challengeHeroHeight,
                    ),
                    Positioned(
                      left: AreneTokens.space12,
                      right: AreneTokens.space12,
                      bottom: AreneTokens.space12,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                flex: 5,
                                child: Text(
                                  challenge.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.titleLarge
                                      ?.copyWith(color: AreneColors.ivory),
                                ),
                              ),
                              const Spacer(),
                            ],
                          ),
                          const SizedBox(height: AreneTokens.space4),
                          Text(
                            challenge.phase == 'submission'
                                ? 'Les réponses approuvées passeront au vote du public.'
                                : challenge.phase == 'voting'
                                ? 'Les 3 meilleures réponses passent au vote du public.'
                                : 'Les réponses gagnantes sont dévoilées.',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: AreneColors.photoSubtitle),
                          ),
                          const SizedBox(height: AreneTokens.space8),
                          NeonButton(
                            label: switch (challenge.phase) {
                              'submission' => 'Relever le défi',
                              'voting' => 'Voter',
                              _ => 'Voir les gagnants',
                            },
                            onPressed: challengeId == null
                                ? null
                                : () => context.push(
                                    challenge.phase == 'submission'
                                        ? '/defis/relever/$challengeId'
                                        : '/defis/vote/$challengeId',
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                left: AreneTokens.space8,
                top: AreneTokens.space8,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AreneTokens.space8,
                    vertical: AreneTokens.space4,
                  ),
                  decoration: BoxDecoration(
                    color: ended
                        ? context.palette.cardRelief
                        : AreneColors.campB,
                    borderRadius: BorderRadius.circular(AreneTokens.radiusPill),
                  ),
                  child: Text(
                    challenge.remainingLabel(now),
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: context.palette.campForeground,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              Positioned(
                right: AreneTokens.space8,
                top: AreneTokens.space8,
                child: Icon(
                  Icons.flash_on,
                  color: ended
                      ? context.palette.secondaryText
                      : AreneColors.gold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DailyQuestsCard extends StatelessWidget {
  const _DailyQuestsCard({required this.quests, required this.showReward});

  final List<DailyQuest> quests;
  final bool showReward;

  @override
  Widget build(BuildContext context) {
    return AreneCard(
      padding: const EdgeInsets.all(AreneTokens.space12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Quêtes du jour',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AreneTokens.space8),
          for (final quest in quests) ...[
            _QuestRow(quest: quest),
            if (quest != quests.last)
              const SizedBox(height: AreneTokens.space8),
          ],
          if (showReward) ...[
            const SizedBox(height: AreneTokens.space8),
            Text(
              '+flair et 1 gel de série',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelMedium
                  ?.copyWith(color: context.palette.goldText),
            ),
          ],
        ],
      ),
    );
  }
}

class _QuestRow extends ConsumerWidget {
  const _QuestRow({required this.quest});

  final DailyQuest quest;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statusColor = quest.isComplete
        ? AreneColors.success
        : AreneColors.campB;
    return Row(
      children: [
        GlowImage(
          image: quest.icon,
          size: AreneTokens.space32,
          glowColor: quest.label == 'Pronostiquer'
              ? AreneColors.campB
              : AreneColors.action,
          intensite: .7,
          semanticLabel: quest.label,
        ),
        const SizedBox(width: AreneTokens.space8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      quest.label,
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                  ),
                  if (quest.isComplete)
                    const Icon(
                      Icons.check_circle,
                      color: AreneColors.success,
                      size: 18,
                    )
                  else
                    Text(
                      '${quest.completed}/${quest.total}',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  if (quest.label == 'Partager')
                    IconButton(
                      tooltip: 'Partager le défi',
                      visualDensity: VisualDensity.compact,
                      onPressed: () => _shareChallenge(context, ref),
                      icon: const Icon(Icons.share, size: 18),
                    ),
                ],
              ),
              const SizedBox(height: AreneTokens.space4),
              ClipRRect(
                borderRadius: BorderRadius.circular(AreneTokens.radiusPill),
                child: LinearProgressIndicator(
                  value: quest.progress,
                  minHeight: AreneTokens.space4,
                  backgroundColor: context.palette.cardRelief,
                  valueColor: AlwaysStoppedAnimation(statusColor),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _shareChallenge(BuildContext context, WidgetRef ref) async {
    try {
      final link = await ref
          .read(challengeRepositoryProvider)
          .createShareLink();
      await SharePlus.instance.share(
        ShareParams(text: 'Viens relever les défis sur Arène : $link'),
      );
    } on ChallengeRepositoryException catch (error, stackTrace) {
      debugPrint('Échec du partage du défi : $error\n$stackTrace');
      if (context.mounted) {
        _showChallengeMessage(
          context,
          'Impossible de préparer le partage. Réessaie.',
        );
      }
    } on PlatformException catch (error, stackTrace) {
      debugPrint('Échec de l’ouverture du partage : $error\n$stackTrace');
      if (context.mounted) {
        _showChallengeMessage(
          context,
          'Impossible d’ouvrir le partage. Réessaie.',
        );
      }
    }
  }
}

class _StreakCard extends StatelessWidget {
  const _StreakCard({
    required this.days,
    required this.history,
    required this.freezeCount,
  });

  final int days;
  final List<bool> history;
  final int freezeCount;

  @override
  Widget build(BuildContext context) {
    return AreneCard(
      padding: const EdgeInsets.all(AreneTokens.space12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              GlowImage(
                image: AreneImages.icones.serie,
                size: 40,
                glowColor: AreneColors.action,
                intensite: .45,
                semanticLabel: 'Icône de série',
              ),
              const SizedBox(width: AreneTokens.space8),
              Expanded(
                child: Text(
                  'Série : $days jours',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              GlowImage(
                image: AreneImages.icones.gelDeSerie,
                size: AreneTokens.space32,
                glowColor: AreneColors.campB,
                intensite: .3,
                semanticLabel: 'Gel de série',
              ),
              const SizedBox(width: AreneTokens.space4),
              Text('$freezeCount gels'),
            ],
          ),
          const SizedBox(height: AreneTokens.space8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final (index, active) in history.indexed)
                CircleAvatar(
                  radius: AreneTokens.space12,
                  backgroundColor: active
                      ? context.palette.activeTabBackground
                      : context.palette.cardRelief,
                  child: Text(
                    ['L', 'M', 'M', 'J', 'V', 'S', 'D'][index],
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: active
                          ? context.palette.activeTabForeground
                          : context.palette.secondaryText,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AreneTokens.space8),
          Text(
            'Un gel protège ta série un jour d’absence',
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: context.palette.secondaryText),
          ),
        ],
      ),
    );
  }
}

class _SundayMeetupCard extends StatelessWidget {
  const _SundayMeetupCard({required this.theme, this.challenge});

  final String theme;
  final ActiveChallenge? challenge;

  @override
  Widget build(BuildContext context) {
    return AreneCard(
      padding: const EdgeInsets.all(AreneTokens.space8),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AreneTokens.radiusSmall),
        child: InkWell(
          onTap: challenge == null
              ? null
              : () => context.push(
                  challenge!.phase == 'submission'
                      ? '/defis/relever/${challenge!.id}'
                      : '/defis/vote/${challenge!.id}',
                ),
          child: Stack(
            children: [
              _ChallengeCover(
                mediaUrl: challenge?.mediaUrl,
                isSunset: true,
                height: AreneTokens.challengeHeroHeight,
              ),
              Positioned(
                left: AreneTokens.space12,
                top: AreneTokens.space12,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AreneTokens.space12,
                    vertical: AreneTokens.space8,
                  ),
                  decoration: BoxDecoration(
                    color: AreneColors.abyss.withValues(alpha: .72),
                    borderRadius: BorderRadius.circular(AreneTokens.radiusPill),
                    border: Border.all(
                      color: AreneColors.gold.withValues(alpha: .8),
                    ),
                  ),
                  child: Text(
                    'Rendez-vous du dimanche · 18 h',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: AreneColors.ivory,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              Positioned(
                left: AreneTokens.space12,
                right: AreneTokens.space12,
                bottom: AreneTokens.space12,
                child: Text(
                  theme,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.displayMedium?.copyWith(
                    color: AreneColors.ivory,
                    shadows: [
                      Shadow(
                        color: AreneColors.abyss.withValues(alpha: .72),
                        blurRadius: AreneTokens.space8,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChallengeCover extends StatelessWidget {
  const _ChallengeCover({
    required this.mediaUrl,
    required this.isSunset,
    required this.height,
  });

  final String? mediaUrl;
  final bool isSunset;
  final double height;

  @override
  Widget build(BuildContext context) {
    final colors = isSunset
        ? [
            AreneColors.actionLight,
            AreneColors.gold,
            AreneColors.actionDeep,
            AreneColors.abyss,
          ]
        : [AreneColors.campB, AreneColors.action, AreneColors.abyss];
    return SizedBox(
      height: height,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: colors,
              ),
            ),
          ),
          if (mediaUrl case final url?)
            Image.network(
              url,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) =>
                  const SizedBox.expand(),
            ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AreneColors.abyss.withValues(alpha: .08),
                  AreneColors.abyss.withValues(alpha: .12),
                  AreneColors.abyss.withValues(alpha: .82),
                ],
                stops: const [0, .5, 1],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChooseYourCampCard extends ConsumerStatefulWidget {
  const _ChooseYourCampCard();

  @override
  ConsumerState<_ChooseYourCampCard> createState() =>
      _ChooseYourCampCardState();
}

class _ChooseYourCampCardState extends ConsumerState<_ChooseYourCampCard> {
  ChallengeCamp? _pendingCamp;
  ChallengeCamp? _joinedCamp;
  String? _errorMessage;
  var _isJoining = false;

  @override
  Widget build(BuildContext context) {
    final campState = ref.watch(weeklyChallengeCampProvider);
    final camp = campState.asData?.value;
    final joinedCamp =
        _joinedCamp ??
        switch (camp?.selectedSide) {
          'A' => ChallengeCamp.afrobeats,
          'B' => ChallengeCamp.zinli,
          _ => null,
        };
    final visibleError =
        _errorMessage ??
        (campState.hasError ? 'Impossible de charger ton camp.' : null);
    return AreneCard(
      padding: const EdgeInsets.all(AreneTokens.space12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Choisis ton camp',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: AreneTokens.space8),
          if (campState.isLoading)
            const Center(child: CircularProgressIndicator())
          else if (campState.hasError)
            TextButton(
              onPressed: () => ref.invalidate(weeklyChallengeCampProvider),
              child: const Text('Réessayer'),
            )
          else if (camp == null)
            const Text('Aucun camp n’est disponible cette semaine.')
          else
            ClipRRect(
              borderRadius: BorderRadius.circular(AreneTokens.radiusSmall),
              child: SizedBox(
                height: AreneTokens.weeklyCampCardHeight,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned.fill(
                      child: ClipPath(
                        clipper: const _WeeklyCampClipper(leftSide: true),
                        child: const ColoredBox(color: AreneColors.campA),
                      ),
                    ),
                    Positioned.fill(
                      child: ClipPath(
                        clipper: const _WeeklyCampClipper(leftSide: false),
                        child: const ColoredBox(color: AreneColors.campB),
                      ),
                    ),
                    Row(
                      children: [
                        _TeamChoice(
                          name: camp.nameA,
                          members: camp.membersA,
                          camp: ChallengeCamp.afrobeats,
                          isJoined: joinedCamp == ChallengeCamp.afrobeats,
                          enabled: joinedCamp == null,
                          onTap: () => setState(
                            () => _pendingCamp = ChallengeCamp.afrobeats,
                          ),
                        ),
                        _TeamChoice(
                          name: camp.nameB,
                          members: camp.membersB,
                          camp: ChallengeCamp.zinli,
                          isJoined: joinedCamp == ChallengeCamp.zinli,
                          enabled: joinedCamp == null,
                          onTap: () => setState(
                            () => _pendingCamp = ChallengeCamp.zinli,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      width: AreneTokens.weeklyCampVsBadgeSize,
                      height: AreneTokens.weeklyCampVsBadgeSize,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AreneColors.gold,
                        border: Border.all(
                          color: AreneColors.abyss,
                          width: AreneTokens.space2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AreneColors.abyss.withValues(alpha: .35),
                            blurRadius: AreneTokens.space8,
                          ),
                        ],
                      ),
                      child: Text(
                        'VS',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: context.palette.campForeground,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: AreneTokens.space8),
          if (camp != null && !campState.hasError)
            Text(
              'Tes votes de la semaine comptent pour ton camp',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: context.palette.secondaryText),
            ),
          if (camp?.winnerSide case final winner?)
            Padding(
              padding: const EdgeInsets.only(top: AreneTokens.space8),
              child: Text(
                'Camp gagnant : ${winner == 'A' ? camp!.nameA : camp!.nameB}',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(color: context.palette.goldText),
              ),
            ),
          if (joinedCamp == null && _pendingCamp != null) ...[
            const SizedBox(height: AreneTokens.space8),
            NeonButton(
              label: _isJoining
                  ? 'Enregistrement…'
                  : 'Rejoindre ${_teamName(camp, _pendingCamp!)}',
              onPressed: _isJoining ? null : _joinSelectedCamp,
            ),
          ],
          if (visibleError != null)
            Padding(
              padding: const EdgeInsets.only(top: AreneTokens.space8),
              child: Text(
                visibleError,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: AreneColors.error),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _joinSelectedCamp() async {
    final camp = _pendingCamp;
    if (camp == null) return;
    setState(() {
      _isJoining = true;
      _errorMessage = null;
    });
    try {
      await ref.read(challengeRepositoryProvider).joinCamp(camp);
      if (mounted) {
        ref.invalidate(weeklyChallengeCampProvider);
        setState(() {
          _joinedCamp = camp;
          _isJoining = false;
        });
      }
    } on ChallengeRepositoryException catch (error, stackTrace) {
      debugPrint('Échec du choix de camp : $error\n$stackTrace');
      if (mounted) {
        setState(() {
          _errorMessage = 'Une erreur est survenue. Réessaie.';
          _isJoining = false;
        });
      }
    }
  }
}

class _TeamChoice extends StatelessWidget {
  const _TeamChoice({
    required this.name,
    required this.members,
    required this.camp,
    required this.isJoined,
    required this.enabled,
    required this.onTap,
  });

  final String name;
  final int members;
  final ChallengeCamp camp;
  final bool isJoined;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: enabled ? onTap : null,
        child: SizedBox.expand(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AreneTokens.space8,
              vertical: AreneTokens.space8,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (isJoined)
                  Text(
                    'Ton camp',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: context.palette.campForeground,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                Icon(
                  camp == ChallengeCamp.afrobeats
                      ? Icons.music_note
                      : Icons.star,
                  size: AreneTokens.weeklyCampIconSize,
                  color: context.palette.campForeground,
                ),
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: context.palette.campForeground,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '${formatNumber(members)} ${members > 1 ? 'membres' : 'membre'}',
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(color: context.palette.campForeground),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _WeeklyCampClipper extends CustomClipper<Path> {
  const _WeeklyCampClipper({required this.leftSide});

  final bool leftSide;

  @override
  Path getClip(Size size) {
    final path = Path();
    if (leftSide) {
      path
        ..moveTo(0, 0)
        ..lineTo(size.width * .59, 0)
        ..lineTo(size.width * .48, size.height)
        ..lineTo(0, size.height);
    } else {
      path
        ..moveTo(size.width * .59, 0)
        ..lineTo(size.width, 0)
        ..lineTo(size.width, size.height)
        ..lineTo(size.width * .48, size.height);
    }
    return path..close();
  }

  @override
  bool shouldReclip(_WeeklyCampClipper oldClipper) =>
      oldClipper.leftSide != leftSide;
}

String _teamName(ChallengeWeeklyCamp? camp, ChallengeCamp side) {
  if (camp == null) return 'ce camp';
  return side == ChallengeCamp.afrobeats ? camp.nameA : camp.nameB;
}

void _showChallengeMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}
