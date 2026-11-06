import '../../../core/design/arene_palette.dart';

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/design/arene_colors.dart';
import '../../../core/design/arene_images.dart';
import '../../../core/design/camp_palette.dart';
import '../../../core/design/tokens.dart';
import '../../../core/widgets/toujours_nuit.dart';
import '../../../core/widgets/arene_bottom_bar.dart';
import '../../../core/widgets/arene_card.dart';
import '../../../core/widgets/arene_logo.dart';
import '../../../core/widgets/camp_identity_pill.dart';
import '../../../core/widgets/creator_emblem.dart';
import '../../../core/widgets/glow_image.dart';
import '../../../core/widgets/neon_button.dart';
import '../../../core/widgets/moderation_actions_menu.dart';
import '../../../core/widgets/vs_badge.dart';
import '../domain/duel.dart';
import '../domain/vote_state.dart';
import 'duel_feed.dart';
import 'duel_media.dart';
import 'duel_providers.dart';

class DuelCard extends ConsumerStatefulWidget {
  const DuelCard({super.key, required this.duel, this.compact = false});

  final Duel duel;
  final bool compact;

  @override
  ConsumerState<DuelCard> createState() => _DuelCardState();
}

class _DuelCardState extends ConsumerState<DuelCard> {
  final _playbackGroup = DuelMediaPlaybackGroup();

  @override
  void didUpdateWidget(covariant DuelCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.duel.id != widget.duel.id) {
      unawaited(_playbackGroup.stop());
    }
  }

  @override
  void dispose() {
    _playbackGroup.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final duel = widget.duel;
    final compact = widget.compact;
    final controller = ref.read(duelVoteProvider.notifier);
    void openDuel() => context.push('/duel/${duel.id}');
    final localVote = ref.watch(
      duelVoteProvider.select(
        (votes) => votes[duel.id] ?? const DuelVoteState(),
      ),
    );
    final vote = _voteForDuel(localVote, duel);
    final selectedId = vote.selectedCandidateId;

    final card = AreneCard(
      padding: const EdgeInsets.all(AreneTokens.space12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: AreneColors.action,
                child: Text(
                  _launcherInitial(duel),
                  style: const TextStyle(
                    color: AreneColors.ivory,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: AreneTokens.space8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${duel.launchedBy?.name ?? 'Arène'} · Duel du jour'),
                    Text(
                      duel.category,
                      style: Theme.of(context).textTheme.labelMedium
                          ?.copyWith(color: context.palette.secondaryText),
                    ),
                  ],
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ModerationActionsMenu(
                    targetType: 'duel',
                    targetId: duel.id,
                  ),
                  PopupMenuButton<String>(
                    tooltip: 'Plus d’options',
                    onSelected: (value) {
                      if (value == 'share') {
                        SharePlus.instance.share(
                          ShareParams(text: _shareText(duel)),
                        );
                      } else if (value == 'rules') {
                        _showRules(context);
                      }
                    },
                    itemBuilder: (context) => const [
                      PopupMenuItem(value: 'share', child: Text('Partager')),
                      PopupMenuItem(value: 'rules', child: Text('Règles du duel')),
                    ],
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AreneTokens.space8),
          Text(duel.question, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: AreneTokens.space12),
          SizedBox(
            height: compact ? 236 : 280,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _CandidatePanel(
                        candidate: duel.campA,
                        playbackGroup: compact ? null : _playbackGroup,
                        compact: compact,
                        selected: selectedId == duel.campA.id,
                        dimmed:
                            selectedId != null && selectedId != duel.campA.id,
                        voted:
                            vote.status == DuelVoteStatus.recorded &&
                            selectedId == duel.campA.id,
                        locked:
                            vote.status == DuelVoteStatus.sending ||
                            vote.status == DuelVoteStatus.recorded,
                        onTap: compact
                            ? openDuel
                            : () => controller.select(duel, duel.campA.id),
                      ),
                    ),
                    SizedBox(
                      width: compact ? AreneTokens.space4 : AreneTokens.space8,
                    ),
                    Expanded(
                      child: _CandidatePanel(
                        candidate: duel.campB,
                        playbackGroup: compact ? null : _playbackGroup,
                        compact: compact,
                        selected: selectedId == duel.campB.id,
                        dimmed:
                            selectedId != null && selectedId != duel.campB.id,
                        voted:
                            vote.status == DuelVoteStatus.recorded &&
                            selectedId == duel.campB.id,
                        locked:
                            vote.status == DuelVoteStatus.sending ||
                            vote.status == DuelVoteStatus.recorded,
                        onTap: compact
                            ? openDuel
                            : () => controller.select(duel, duel.campB.id),
                      ),
                    ),
                  ],
                ),
                const VsBadge(size: 42),
              ],
            ),
          ),
          const SizedBox(height: AreneTokens.space8),
          Text(
            '${_voterLabel(_shownVoterCount(duel, vote))} · verdict à ${duel.verdictTime}',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelMedium,
          ),
          const SizedBox(height: AreneTokens.space12),
          _VoteAction(
            duel: duel,
            vote: vote,
            compact: compact,
            onSubmit: () => controller.submit(duel),
            onOpen: openDuel,
          ),
          if (!compact && vote.status == DuelVoteStatus.recorded)
            _RecordedVote(
              receipt: vote.receipt,
              trend: vote.trend,
              candidateA: duel.campA,
              candidateB: duel.campB,
            ),
          if (vote.status == DuelVoteStatus.failed)
            Padding(
              padding: const EdgeInsets.only(top: AreneTokens.space8),
              child: Text(
                'Une erreur est survenue. Réessaie.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: AreneColors.error),
              ),
            ),
        ],
      ),
    );
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(AreneTokens.radiusCard),
      child: InkWell(
        onTap: compact ? openDuel : null,
        borderRadius: BorderRadius.circular(AreneTokens.radiusCard),
        child: card,
      ),
    );
  }
}

class _RecordedReceipt extends StatelessWidget {
  const _RecordedReceipt({required this.receipt});

  final VoteReceipt receipt;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AreneTokens.space8),
      decoration: BoxDecoration(
        color: AreneColors.success.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(AreneTokens.radiusSmall),
      ),
      child: Row(
        children: [
          const Icon(Icons.check_circle, color: AreneColors.success),
          const SizedBox(width: AreneTokens.space8),
          Expanded(
            child: Text(
              'Voix enregistrée · ${receipt.time} · reçu n° ${_formatVoterCount(receipt.number)}',
              style: Theme.of(context).textTheme.labelMedium
                  ?.copyWith(color: context.palette.text),
            ),
          ),
        ],
      ),
    );
  }
}

String _launcherInitial(Duel duel) {
  final name = duel.launchedBy?.name ?? 'Arène';
  if (duel.launchedBy?.isArene == true) return 'A';
  final runes = name.runes;
  return runes.isEmpty ? 'C' : String.fromCharCode(runes.first).toUpperCase();
}

String _shareText(Duel duel) =>
    '${duel.campA.name} contre ${duel.campB.name} : ${duel.question} Vote avant 20 h 55 sur Arène.';

void _showRules(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: context.palette.card,
    showDragHandle: true,
    builder: (sheetContext) => ToujoursNuit(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: const [
            Text(
              'Règles du duel',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
            ),
            SizedBox(height: 12),
            Text('1. Vote gratuit, une voix par personne'),
            SizedBox(height: 8),
            Text('2. Le résultat est officiel et basé sur les votes du public'),
            SizedBox(height: 8),
            Text(
              '3. Les cadeaux soutiennent les créateurs mais ne changent pas le score',
            ),
            SizedBox(height: 16),
            Text('Résultat officiel à 21 h', textAlign: TextAlign.center),
          ],
        ),
      ),
    ),
  );
}

class _CandidatePanel extends StatelessWidget {
  const _CandidatePanel({
    required this.candidate,
    required this.playbackGroup,
    required this.selected,
    required this.dimmed,
    required this.voted,
    required this.locked,
    required this.compact,
    required this.onTap,
  });

  final DuelCandidate candidate;
  final DuelMediaPlaybackGroup? playbackGroup;
  final bool selected;
  final bool dimmed;
  final bool voted;
  final bool locked;
  final bool compact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final campColor = _campColor(candidate);
    // Toucher le média l'ouvre en grand (photo) ou le lit (vidéo) : ce n'est jamais un choix.
    // Le camp se choisit avec le bouton « Choisir », puis le vote se confirme plus bas.
    return AnimatedOpacity(
      duration: AreneTokens.motionFast,
      opacity: dimmed ? .48 : 1,
      child: AnimatedContainer(
        duration: AreneTokens.motionFast,
        // Dans le fil, les photos vont bord à bord, sans cadre (p1-03).
        padding: compact
            ? EdgeInsets.zero
            : const EdgeInsets.all(AreneTokens.space6),
        clipBehavior: compact ? Clip.antiAlias : Clip.none,
        decoration: BoxDecoration(
          color: compact ? Colors.transparent : context.palette.cardRelief,
          borderRadius: BorderRadius.circular(AreneTokens.radiusSmall),
          border: Border.all(
            color: selected || voted ? campColor : Colors.transparent,
            width: selected || voted ? AreneTokens.space2 : 1,
          ),
          boxShadow: selected || voted
              ? [
                  BoxShadow(
                    color: campColor.withValues(alpha: .45),
                    blurRadius: AreneTokens.space12,
                  ),
                ]
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Semantics(
                button: true,
                label: candidate.mediaType == DuelMediaType.video
                    ? 'Voir la vidéo de ${candidate.name} en grand'
                    : 'Voir la photo de ${candidate.name} en grand',
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () =>
                      _openCandidateMedia(context, candidate, campColor),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      AbsorbPointer(
                        child: DuelMedia(
                          initial: candidate.initial,
                          camp: candidate.camp,
                          height: 120,
                          mediaType: candidate.mediaType,
                          imageUrl: candidate.posterUrl ?? candidate.imageUrl,
                          videoUrl: candidate.videoUrl,
                          campColor: campColor,
                          candidateId: candidate.id,
                          playbackGroup: playbackGroup,
                          allowVideoPlayback: false,
                        ),
                      ),
                      if (compact)
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          child: Container(
                            padding: const EdgeInsets.fromLTRB(10, 18, 10, 8),
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [Colors.transparent, Colors.black87],
                              ),
                            ),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    CircleAvatar(
                                      radius: 11,
                                      backgroundColor:
                                          context.palette.cardRelief,
                                      backgroundImage:
                                          candidate.profilePictureUrl == null
                                          ? null
                                          : NetworkImage(
                                              candidate.profilePictureUrl!,
                                            ),
                                      child: candidate.profilePictureUrl == null
                                          ? Text(
                                              candidate.initial,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .labelSmall,
                                            )
                                          : null,
                                    ),
                                    const SizedBox(width: AreneTokens.space4),
                                    Flexible(
                                      child: Text(
                                        candidate.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium
                                            ?.copyWith(
                                              color: AreneColors.ivory,
                                              fontWeight: FontWeight.w800,
                                            ),
                                      ),
                                    ),
                                  ],
                                ),
                                Text(
                                  _campLabel(candidate),
                                  style: Theme.of(context).textTheme.labelMedium
                                      ?.copyWith(
                                        color: _campColor(candidate),
                                        fontWeight: FontWeight.w700,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      if (compact && candidate.mediaType == DuelMediaType.video)
                        Center(
                          child: Container(
                            padding: const EdgeInsets.all(AreneTokens.space8),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: .45),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.play_arrow_rounded,
                              size: 32,
                              color: Colors.white,
                            ),
                          ),
                        )
                      else if (!compact)
                        Positioned(
                          right: AreneTokens.space4,
                          bottom: AreneTokens.space4,
                          child: Container(
                            padding: const EdgeInsets.all(AreneTokens.space4),
                            decoration: BoxDecoration(
                              color: context.palette.background.withValues(
                                alpha: .75,
                              ),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              candidate.mediaType == DuelMediaType.video
                                  ? Icons.play_arrow_rounded
                                  : Icons.open_in_full_rounded,
                              size: AreneTokens.space16,
                              color: AreneColors.ivory,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            if (compact)
              const SizedBox.shrink()
            else ...[
              const SizedBox(height: AreneTokens.space4),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircleAvatar(
                    radius: 12,
                    backgroundColor: context.palette.card,
                    backgroundImage: candidate.profilePictureUrl == null
                        ? null
                        : NetworkImage(candidate.profilePictureUrl!),
                    child: candidate.profilePictureUrl == null
                        ? Text(
                            candidate.initial,
                            style: Theme.of(context).textTheme.labelSmall,
                          )
                        : null,
                  ),
                  const SizedBox(width: AreneTokens.space4),
                  Flexible(
                    child: Text(
                      candidate.name,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                  ),
                  const SizedBox(width: AreneTokens.space4),
                  CreatorEmblem(
                    rank: candidate.emblem == DuelEmblem.champion
                        ? CreatorRank.champion
                        : CreatorRank.creator,
                    size: AreneTokens.space12,
                  ),
                ],
              ),
              _DuelCampLabel(candidate: candidate, color: campColor),
              const SizedBox(height: AreneTokens.space4),
              if (voted)
                Text(
                  'Tu as voté',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelMedium
                      ?.copyWith(color: AreneColors.success),
                )
              else if (locked)
                const SizedBox(height: 40)
              else
                Semantics(
                  button: true,
                  selected: selected,
                  label: selected
                      ? '${_campLabel(candidate)} choisi'
                      : 'Choisir ${_campLabel(candidate)}',
                  child: OutlinedButton(
                    onPressed: onTap,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(40),
                      padding: EdgeInsets.zero,
                      backgroundColor: selected ? campColor : null,
                      foregroundColor: selected
                          ? context.palette.campForeground
                          : context.palette.text,
                      side: BorderSide(
                        color: selected
                            ? campColor
                            : context.palette.secondaryButtonBorder,
                      ),
                      shape: const StadiumBorder(),
                    ),
                    child: Text(selected ? 'Choisi' : 'Choisir'),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

void _openCandidateMedia(
  BuildContext context,
  DuelCandidate candidate,
  Color campColor,
) {
  Navigator.of(context, rootNavigator: true).push(
    MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (context) => ToujoursNuit(
        child: _CandidateMediaViewer(
          candidate: candidate,
          campColor: campColor,
        ),
      ),
    ),
  );
}

class _CandidateMediaViewer extends StatefulWidget {
  const _CandidateMediaViewer({
    required this.candidate,
    required this.campColor,
  });

  final DuelCandidate candidate;
  final Color campColor;

  @override
  State<_CandidateMediaViewer> createState() => _CandidateMediaViewerState();
}

class _CandidateMediaViewerState extends State<_CandidateMediaViewer> {
  final _playbackGroup = DuelMediaPlaybackGroup();

  @override
  Widget build(BuildContext context) {
    final candidate = widget.candidate;
    final isVideo = candidate.mediaType == DuelMediaType.video;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: context.palette.campForeground,
        title: Text('${candidate.name} · ${_campLabel(candidate)}'),
      ),
      body: SafeArea(
        child: Center(
          child: isVideo
              ? DuelMedia(
                  initial: candidate.initial,
                  camp: candidate.camp,
                  expand: true,
                  mediaType: candidate.mediaType,
                  imageUrl: candidate.posterUrl ?? candidate.imageUrl,
                  videoUrl: candidate.videoUrl,
                  campColor: widget.campColor,
                  candidateId: '${candidate.id}-plein-ecran',
                  playbackGroup: _playbackGroup,
                  allowVideoPlayback: true,
                )
              : candidate.imageUrl == null
              ? Text(
                  'Image indisponible.',
                  style: Theme.of(context).textTheme.bodyLarge,
                )
              : InteractiveViewer(
                  minScale: 1,
                  maxScale: 4,
                  child: Image.network(
                    candidate.imageUrl!,
                    fit: BoxFit.contain,
                    errorBuilder: (context, _, _) => Text(
                      'Image indisponible.',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}

class _VoteAction extends StatelessWidget {
  const _VoteAction({
    required this.duel,
    required this.vote,
    required this.compact,
    required this.onSubmit,
    required this.onOpen,
  });

  final Duel duel;
  final DuelVoteState vote;
  final bool compact;
  final VoidCallback onSubmit;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    if (compact) {
      final votedId = vote.status == DuelVoteStatus.recorded
          ? vote.selectedCandidateId
          : null;
      final voted = votedId == null ? null : duel.candidate(votedId);
      if (voted != null) {
        // Après le vote, le fil dit pour qui on a voté, dans la couleur du camp.
        return SizedBox(
          height: AreneTokens.buttonHeight,
          child: FilledButton(
            onPressed: onOpen,
            style: FilledButton.styleFrom(
              backgroundColor: _campColor(voted),
              foregroundColor: context.palette.campForeground,
              shape: const StadiumBorder(),
              textStyle: Theme.of(context).textTheme.labelLarge,
            ),
            child: Text('Tu as voté pour ${voted.name}'),
          ),
        );
      }
      return OutlineNeonButton(label: 'Choisis ton favori', onPressed: onOpen);
    }
    if (vote.status == DuelVoteStatus.recorded) {
      return const SizedBox.shrink();
    }
    if (vote.status == DuelVoteStatus.sending) {
      final selected = duel.candidate(vote.selectedCandidateId ?? '');
      return SizedBox(
        height: AreneTokens.buttonHeight,
        child: FilledButton(
          onPressed: null,
          style: FilledButton.styleFrom(
            backgroundColor: selected == null
                ? context.palette.line
                : _campColor(selected),
            shape: const StadiumBorder(),
          ),
          child: const Text('Envoi…'),
        ),
      );
    }
    if (vote.status == DuelVoteStatus.selected ||
        vote.status == DuelVoteStatus.failed) {
      final selected = duel.candidate(vote.selectedCandidateId ?? '');
      if (selected != null) {
        if (vote.status == DuelVoteStatus.failed) {
          final color = _campColor(selected);
          return SizedBox(
            height: AreneTokens.buttonHeight,
            child: FilledButton(
              onPressed: onSubmit,
              style: FilledButton.styleFrom(
                backgroundColor: color,
                foregroundColor: context.palette.campForeground,
                shape: const StadiumBorder(),
              ),
              child: const Text('Réessayer'),
            ),
          );
        } else {
          return SizedBox(
            height: AreneTokens.buttonHeight,
            child: FilledButton(
              onPressed: onSubmit,
              style: FilledButton.styleFrom(
                backgroundColor: _campColor(selected),
                foregroundColor: context.palette.campForeground,
                shape: const StadiumBorder(),
              ),
              child: Text('Voter pour ${selected.name}'),
            ),
          );
        }
      }
    }
    return OutlineNeonButton(label: 'Choisis ton favori', onPressed: null);
  }
}

class _RecordedVote extends StatelessWidget {
  const _RecordedVote({
    this.receipt,
    this.trend,
    this.candidateA,
    this.candidateB,
    this.showReceipt = true,
  });

  final VoteReceipt? receipt;
  final DuelTrend? trend;
  final DuelCandidate? candidateA;
  final DuelCandidate? candidateB;
  final bool showReceipt;

  @override
  Widget build(BuildContext context) {
    final visibleTrend =
        trend ??
        (receipt == null
            ? null
            : DuelTrend(
                campAPercentage: receipt!.campAPercentage,
                campBPercentage: receipt!.campBPercentage,
              ));
    return Padding(
      padding: const EdgeInsets.only(top: AreneTokens.space12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (showReceipt && receipt != null)
            _RecordedReceipt(receipt: receipt!),
          if (receipt == null)
            Text(
              'Tu as déjà voté',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelMedium
                  ?.copyWith(color: AreneColors.success),
            ),
          if (visibleTrend != null) ...[
            if (showReceipt && receipt != null)
              const SizedBox(height: AreneTokens.space12),
            Text(
              'Tendance',
              style: Theme.of(context).textTheme.labelMedium
                  ?.copyWith(color: context.palette.actionText),
            ),
            const SizedBox(height: AreneTokens.space4),
            ClipRRect(
              borderRadius: BorderRadius.circular(AreneTokens.radiusPill),
              child: Row(
                children: [
                  Expanded(
                    flex: visibleTrend.campAPercentage,
                    child: Container(
                      height: AreneTokens.space24,
                      alignment: Alignment.centerLeft,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AreneTokens.space8,
                      ),
                      color: candidateA == null
                          ? AreneColors.campA
                          : _campColor(candidateA!),
                      child: Text(
                        '${visibleTrend.campAPercentage} %',
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(
                              color: context.palette.campForeground,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ),
                  ),
                  Expanded(
                    flex: visibleTrend.campBPercentage,
                    child: Container(
                      height: AreneTokens.space24,
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AreneTokens.space8,
                      ),
                      color: candidateB == null
                          ? AreneColors.campB
                          : _campColor(candidateB!),
                      child: Text(
                        '${visibleTrend.campBPercentage} %',
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(
                              color: context.palette.campForeground,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AreneTokens.space4),
            Text(
              'Résultat officiel à 21 h',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelMedium,
            ),
          ],
        ],
      ),
    );
  }
}

class DuelPage extends StatelessWidget {
  const DuelPage({super.key, required this.duelId});

  final String duelId;

  @override
  Widget build(BuildContext context) => DuelFeedScreen(initialDuelId: duelId);
}

class DuelScreen extends ConsumerStatefulWidget {
  const DuelScreen({
    super.key,
    required this.duel,
    this.isActive = true,
    this.sponsored = false,
    this.embedded = false,
  });

  final Duel duel;
  final bool isActive;
  final bool sponsored;

  /// Affiché dans l'onglet Duels : la barre de navigation et le retour
  /// appartiennent déjà à l'application, l'écran ne les dessine pas.
  final bool embedded;

  @override
  ConsumerState<DuelScreen> createState() => _DuelScreenState();
}

class _DuelScreenState extends ConsumerState<DuelScreen> {
  final _playbackGroup = DuelMediaPlaybackGroup();

  @override
  void didUpdateWidget(covariant DuelScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.duel.id != widget.duel.id ||
        (oldWidget.isActive && !widget.isActive)) {
      unawaited(_playbackGroup.stop());
    }
  }

  @override
  void dispose() {
    _playbackGroup.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final duel = widget.duel;
    final isActive = widget.isActive;
    final sponsored = widget.sponsored;
    final controller = ref.read(duelVoteProvider.notifier);
    final localVote = ref.watch(
      duelVoteProvider.select(
        (votes) => votes[duel.id] ?? const DuelVoteState(),
      ),
    );
    final vote = _voteForDuel(localVote, duel);
    final selectedId = vote.selectedCandidateId;

    return TickerMode(
      enabled: isActive,
      child: Scaffold(
        backgroundColor: context.palette.background,
        body: SafeArea(
          child: Column(
            children: [
              _DuelTopBar(duel: duel, showBack: !widget.embedded),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final mediaHeight = constraints.maxHeight * .56;
                    return SingleChildScrollView(
                      physics: const NeverScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(
                        AreneTokens.space16,
                        AreneTokens.space8,
                        AreneTokens.space16,
                        AreneTokens.space16,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (sponsored) const _DuelSponsorLabel(),
                          _DuelStatus(duel: duel, vote: vote),
                          if (vote.status == DuelVoteStatus.recorded &&
                              vote.receipt != null) ...[
                            const SizedBox(height: AreneTokens.space8),
                            _RecordedReceipt(receipt: vote.receipt!),
                          ],
                          const SizedBox(height: AreneTokens.space12),
                          Text(
                            duel.question,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: AreneTokens.space12),
                          SizedBox(
                            height: mediaHeight,
                            child: _CandidateSwipeRegion(
                              onSwipe: (towardRight) => controller.select(
                                duel,
                                towardRight ? duel.campB.id : duel.campA.id,
                              ),
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  Row(
                                    children: [
                                      for (final candidate in duel.candidates)
                                        Expanded(
                                          child: Padding(
                                            padding: EdgeInsets.only(
                                              right: candidate == duel.campA
                                                  ? AreneTokens.space4
                                                  : 0,
                                              left: candidate == duel.campB
                                                  ? AreneTokens.space4
                                                  : 0,
                                            ),
                                            child: _DuelScreenCandidate(
                                              candidate: candidate,
                                              playbackGroup: _playbackGroup,
                                              allowVideoPlayback: isActive,
                                              selected:
                                                  candidate.id == selectedId,
                                              dimmed:
                                                  selectedId != null &&
                                                  selectedId != candidate.id,
                                              voted:
                                                  vote.status ==
                                                      DuelVoteStatus.recorded &&
                                                  selectedId == candidate.id,
                                              locked:
                                                  vote.status ==
                                                      DuelVoteStatus.sending ||
                                                  vote.status ==
                                                      DuelVoteStatus.recorded,
                                              onTap: () => controller.select(
                                                duel,
                                                candidate.id,
                                              ),
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                  const VsBadge(),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: AreneTokens.space8),
                          Text(
                            'Gratuit · 1 voix par personne · le résultat ne s’achète pas',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.labelMedium
                                ?.copyWith(
                                  color: context.palette.secondaryText,
                                ),
                          ),
                          const SizedBox(height: AreneTokens.space12),
                          _VoteAction(
                            duel: duel,
                            vote: vote,
                            compact: false,
                            onSubmit: () => controller.submit(duel),
                            onOpen: () {},
                          ),
                          if (vote.status == DuelVoteStatus.recorded)
                            _RecordedVote(
                              receipt: vote.receipt,
                              trend: vote.trend,
                              candidateA: duel.campA,
                              candidateB: duel.campB,
                              showReceipt: false,
                            ),
                          if (vote.status == DuelVoteStatus.failed)
                            Padding(
                              padding: const EdgeInsets.only(
                                top: AreneTokens.space8,
                              ),
                              child: Text(
                                'Une erreur est survenue. Réessaie.',
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(color: AreneColors.error),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: widget.embedded
            ? null
            : AreneBottomBar(
                currentIndex: 1,
                onDestinationSelected: (index) => context.go(switch (index) {
                  0 => '/accueil',
                  1 => '/duels',
                  2 => '/defis',
                  _ => '/profil',
                }),
                onPublish: () => context.push('/publier'),
              ),
      ),
    );
  }
}

class _DuelSponsorLabel extends StatelessWidget {
  const _DuelSponsorLabel();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AreneTokens.space8),
    child: Text(
      'Défi présenté par VOTRE MARQUE · Sponsorisé',
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.labelMedium
          ?.copyWith(color: context.palette.secondaryText),
    ),
  );
}

class _CandidateSwipeRegion extends StatefulWidget {
  const _CandidateSwipeRegion({required this.onSwipe, required this.child});

  final ValueChanged<bool> onSwipe;
  final Widget child;

  @override
  State<_CandidateSwipeRegion> createState() => _CandidateSwipeRegionState();
}

class _CandidateSwipeRegionState extends State<_CandidateSwipeRegion> {
  double _dragDistance = 0;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.translucent,
    onHorizontalDragStart: (_) => _dragDistance = 0,
    onHorizontalDragUpdate: (details) => _dragDistance += details.delta.dx,
    onHorizontalDragEnd: (details) {
      final distance = _dragDistance;
      final velocity = details.primaryVelocity ?? 0;
      if (distance.abs() >= AreneTokens.space24 || velocity.abs() >= 300) {
        widget.onSwipe(
          distance.abs() >= AreneTokens.space24 ? distance > 0 : velocity > 0,
        );
      }
    },
    child: widget.child,
  );
}

class _DuelTopBar extends StatelessWidget {
  const _DuelTopBar({required this.duel, this.showBack = true});

  final Duel duel;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: Row(
        children: [
          if (showBack)
            IconButton(
              tooltip: 'Retour',
              onPressed: () =>
                  context.canPop() ? context.pop() : context.go('/accueil'),
              icon: const Icon(Icons.arrow_back),
            )
          else
            // Même largeur que le retour, pour garder le logo centré.
            const SizedBox(width: 48),
          const Expanded(
            child: Center(child: AreneLogo(size: AreneTokens.logoSize)),
          ),
          PopupMenuButton<String>(
            tooltip: 'Plus d’options',
            icon: const Icon(Icons.more_vert),
            onSelected: (value) {
              if (value == 'pronostic') {
                context.push('/pronostic/${duel.id}');
              } else if (value == 'share') {
                SharePlus.instance.share(ShareParams(text: _shareText(duel)));
              } else if (value == 'rules') {
                _showRules(context);
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: 'pronostic',
                child: Text('Faire un pronostic'),
              ),
              PopupMenuItem(value: 'share', child: Text('Partager')),
              PopupMenuItem(value: 'rules', child: Text('Règles du duel')),
              PopupMenuItem(value: 'report', child: Text('Signaler le duel')),
            ],
          ),
        ],
      ),
    );
  }
}

class _VoteCountdown extends ConsumerStatefulWidget {
  const _VoteCountdown({required this.closesAt});
  final DateTime? closesAt;

  @override
  ConsumerState<_VoteCountdown> createState() => _VoteCountdownState();
}

class _VoteCountdownState extends ConsumerState<_VoteCountdown> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final closesAt = widget.closesAt;
    if (closesAt == null) return const SizedBox.shrink();
    final now = ref.watch(duelClockProvider)();
    final remaining = closesAt.difference(now);
    if (remaining.isNegative) {
      return const Text(
        'Vote fermé · résultat à 21 h',
        textAlign: TextAlign.center,
      );
    }
    final hours = remaining.inHours.toString().padLeft(2, '0');
    final minutes = (remaining.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (remaining.inSeconds % 60).toString().padLeft(2, '0');
    return Text(
      'Fin du vote dans $hours:$minutes:$seconds',
      textAlign: TextAlign.center,
    );
  }
}

class _DuelStatus extends StatelessWidget {
  const _DuelStatus({required this.duel, required this.vote});

  final Duel duel;
  final DuelVoteState vote;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        GlowImage(
          image: AreneImages.coupes.heureDuVerdict,
          size: 52,
          glowColor: AreneColors.gold,
          intensite: .8,
          semanticLabel: 'Trophée du duel',
        ),
        const SizedBox(width: AreneTokens.space8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Duel en cours',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AreneTokens.space8,
                  vertical: AreneTokens.space4,
                ),
                decoration: BoxDecoration(
                  border: Border.all(color: context.palette.line),
                  borderRadius: BorderRadius.circular(AreneTokens.radiusPill),
                ),
                child: Text(
                  '${_voterLabel(_shownVoterCount(duel, vote))} · verdict à ${duel.verdictTime}',
                  style: Theme.of(context).textTheme.labelMedium,
                ),
              ),
              const SizedBox(height: AreneTokens.space4),
              _VoteCountdown(closesAt: duel.votingClosesAt),
            ],
          ),
        ),
      ],
    );
  }
}

class _DuelScreenCandidate extends StatelessWidget {
  const _DuelScreenCandidate({
    required this.candidate,
    required this.playbackGroup,
    required this.allowVideoPlayback,
    required this.selected,
    required this.dimmed,
    required this.voted,
    required this.locked,
    required this.onTap,
  });

  final DuelCandidate candidate;
  final DuelMediaPlaybackGroup playbackGroup;
  final bool allowVideoPlayback;
  final bool selected;
  final bool dimmed;
  final bool voted;
  final bool locked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final campColor = _campColor(candidate);
    final isVideo = candidate.mediaType == DuelMediaType.video;
    // Toucher le média l'ouvre en grand : ce n'est jamais un choix ni un vote.
    // Le camp se choisit avec « Choisir » (ou en glissant), le vote se confirme plus bas.
    return AnimatedOpacity(
      duration: AreneTokens.motionFast,
      opacity: dimmed ? .48 : 1,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AreneTokens.radiusCard),
          border: Border.all(
            color: selected || voted ? campColor : Colors.transparent,
            width: selected || voted ? AreneTokens.space2 : 1,
          ),
          boxShadow: selected || voted
              ? [
                  BoxShadow(
                    color: campColor.withValues(alpha: .42),
                    blurRadius: AreneTokens.space12,
                  ),
                ]
              : null,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AreneTokens.radiusCard),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Semantics(
                button: true,
                label: isVideo
                    ? 'Voir la vidéo de ${candidate.name} en grand'
                    : 'Voir la photo de ${candidate.name} en grand',
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () =>
                      _openCandidateMedia(context, candidate, campColor),
                  child: DuelMedia(
                    initial: candidate.initial,
                    camp: candidate.camp,
                    expand: true,
                    mediaType: candidate.mediaType,
                    imageUrl: candidate.posterUrl ?? candidate.imageUrl,
                    videoUrl: candidate.videoUrl,
                    campColor: campColor,
                    candidateId: candidate.id,
                    playbackGroup: playbackGroup,
                    allowVideoPlayback: allowVideoPlayback,
                  ),
                ),
              ),
              const IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Color(0x0001070F),
                        Color(0xF201070F),
                      ],
                      stops: [0.42, 0.62, 1],
                    ),
                  ),
                ),
              ),
              Positioned(
                top: AreneTokens.space8,
                right: AreneTokens.space8,
                child: IgnorePointer(
                  child: Container(
                    padding: const EdgeInsets.all(AreneTokens.space4),
                    decoration: BoxDecoration(
                      color: context.palette.background.withValues(alpha: .75),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.open_in_full_rounded,
                      size: AreneTokens.space16,
                      color: AreneColors.ivory,
                    ),
                  ),
                ),
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AreneTokens.space8,
                    AreneTokens.space4,
                    AreneTokens.space8,
                    AreneTokens.space12,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Flexible(
                            child: Text(
                              candidate.name,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                          ),
                          const SizedBox(width: AreneTokens.space4),
                          CreatorEmblem(
                            rank: candidate.emblem == DuelEmblem.champion
                                ? CreatorRank.champion
                                : CreatorRank.creator,
                            size: AreneTokens.emblemSize,
                          ),
                        ],
                      ),
                      // Écran toujours sombre (ToujoursNuit) : le camp reste en texte coloré.
                      Text(
                        _campLabel(candidate),
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(color: campColor),
                      ),
                      const SizedBox(height: AreneTokens.space6),
                      if (voted)
                        Text(
                          'Tu as voté',
                          style: Theme.of(context).textTheme.labelMedium
                              ?.copyWith(color: AreneColors.success),
                        )
                      else if (locked)
                        // Après le vote, l'autre camp n'a plus de bouton : rien à choisir.
                        const SizedBox(height: 40)
                      else
                        Semantics(
                          button: true,
                          selected: selected,
                          label: selected
                              ? '${_campLabel(candidate)} choisi'
                              : 'Choisir ${_campLabel(candidate)}',
                          excludeSemantics: true,
                          child: OutlinedButton(
                            onPressed: onTap,
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size.fromHeight(40),
                              padding: EdgeInsets.zero,
                              backgroundColor: selected
                                  ? campColor
                                  : context.palette.background.withValues(
                                      alpha: .6,
                                    ),
                              foregroundColor: selected
                                  ? context.palette.campForeground
                                  : context.palette.text,
                              disabledForegroundColor: selected
                                  ? context.palette.campForeground
                                  : context.palette.text,
                              disabledBackgroundColor: selected
                                  ? campColor
                                  : Colors.transparent,
                              side: BorderSide(
                                color: selected
                                    ? campColor
                                    : context.palette.secondaryButtonBorder,
                              ),
                              shape: const StadiumBorder(),
                            ),
                            child: Text(selected ? 'Choisi' : 'Choisir'),
                          ),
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

Color _campColor(DuelCandidate candidate) => CampPalette.colorFor(
  candidate.campColorId,
  fallback: candidate.camp == DuelCamp.a
      ? AreneColors.campA
      : AreneColors.campB,
);

String _campLabel(DuelCandidate candidate) =>
    candidate.campName ?? (candidate.camp == DuelCamp.a ? 'Camp A' : 'Camp B');

class _DuelCampLabel extends StatelessWidget {
  const _DuelCampLabel({required this.candidate, required this.color});

  final DuelCandidate candidate;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final name = _campLabel(candidate);
    if (Theme.of(context).brightness == Brightness.light) {
      return CampIdentityPill(name: name, color: color);
    }
    return Text(
      name,
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.labelMedium?.copyWith(color: color),
    );
  }
}

DuelVoteState _voteForDuel(DuelVoteState localVote, Duel duel) {
  if (localVote.status != DuelVoteStatus.none ||
      duel.selectedCandidateId == null) {
    return localVote;
  }
  return DuelVoteState(
    status: DuelVoteStatus.recorded,
    selectedCandidateId: duel.selectedCandidateId,
    trend: duel.trend,
  );
}

/// Compte officiel, plus sa voix quand elle a été confirmée.
/// par un reçu et que le duel affiché a été chargé avant ce vote.
int _shownVoterCount(Duel duel, DuelVoteState vote) =>
    vote.status == DuelVoteStatus.recorded &&
        vote.receipt != null &&
        duel.selectedCandidateId == null
    ? duel.voterCount + 1
    : duel.voterCount;

String _voterLabel(int count) =>
    '${_formatVoterCount(count)} ${count > 1 ? 'votants' : 'votant'}';

String _formatVoterCount(int count) {
  final digits = count.toString();
  final buffer = StringBuffer();
  for (var index = 0; index < digits.length; index++) {
    if (index > 0 && (digits.length - index) % 3 == 0) buffer.write(' ');
    buffer.write(digits[index]);
  }
  return buffer.toString();
}
