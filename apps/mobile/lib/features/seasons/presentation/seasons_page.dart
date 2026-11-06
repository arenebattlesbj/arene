import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/design/arene_palette.dart';
import '../../../core/design/arene_colors.dart';
import '../../../core/design/tokens.dart';
import '../../../core/widgets/arene_card.dart';
import '../../../core/widgets/season_subtabs.dart';
import '../../../core/widgets/toujours_nuit.dart';
import '../data/season_repository.dart';
import '../domain/season.dart';

class SeasonPage extends ConsumerWidget {
  const SeasonPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final season = ref.watch(currentSeasonProvider);
    return Scaffold(
      backgroundColor: context.palette.background,
      body: SafeArea(
        child: season.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => _SeasonError(
            onRetry: () => ref.invalidate(currentSeasonProvider),
          ),
          data: (value) => value == null
              ? const _SeasonEmpty()
              : _SeasonBracket(season: value),
        ),
      ),
    );
  }
}

class _SeasonEmpty extends StatelessWidget {
  const _SeasonEmpty();

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(AreneTokens.space16),
    children: [
      const SeasonSubtabs(selected: 'Saison'),
      const SizedBox(height: AreneTokens.space24),
      Text(
        'La prochaine saison se prépare.',
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.titleLarge,
      ),
      const SizedBox(height: AreneTokens.space8),
      Text(
        'Le tableau apparaîtra ici dès son ouverture.',
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodyMedium
            ?.copyWith(color: context.palette.secondaryText),
      ),
    ],
  );
}

class _SeasonError extends StatelessWidget {
  const _SeasonError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text('Impossible de charger la saison.'),
        TextButton(onPressed: onRetry, child: const Text('Réessayer')),
      ],
    ),
  );
}

class _SeasonBracket extends StatelessWidget {
  const _SeasonBracket({required this.season});

  final SeasonSnapshot season;

  @override
  Widget build(BuildContext context) {
    final rounds = <int, List<SeasonMatch>>{};
    for (final match in season.matches) {
      rounds.putIfAbsent(match.round, () => []).add(match);
    }
    return ListView(
      padding: const EdgeInsets.all(AreneTokens.space12),
      children: [
        const SeasonSubtabs(selected: 'Saison'),
        const SizedBox(height: AreneTokens.space12),
        AreneCard(
          padding: const EdgeInsets.all(AreneTokens.space12),
          child: Column(
            children: [
              Text(
                '${season.name} · Semaine ${season.currentWeek}',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: AreneTokens.space4),
              Text(
                '${_dateLabel(season.startsAt)} – ${_dateLabel(season.endsAt)}',
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: context.palette.secondaryText),
              ),
            ],
          ),
        ),
        if (season.status == 'completed') ...[
          const SizedBox(height: AreneTokens.space8),
          OutlinedButton.icon(
            onPressed: () => context.push('/generique/${season.id}'),
            icon: const Icon(Icons.movie_outlined),
            label: const Text('Voir le générique de la saison'),
          ),
        ],
        const SizedBox(height: AreneTokens.space12),
        SizedBox(
          height: 440,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              for (final round in rounds.keys.toList()..sort())
                _BracketRound(
                  title: _roundName(round, season.totalWeeks),
                  matches: rounds[round]!
                    ..sort(
                      (left, right) => left.position.compareTo(right.position),
                    ),
                ),
            ],
          ),
        ),
        const SizedBox(height: AreneTokens.space12),
        Text(
          'Classement des tribus',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: AreneTokens.space8),
        for (var index = 0; index < season.tribes.length; index++)
          _TribeRow(rank: index + 1, tribe: season.tribes[index]),
      ],
    );
  }
}

class _BracketRound extends StatelessWidget {
  const _BracketRound({required this.title, required this.matches});

  final String title;
  final List<SeasonMatch> matches;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 204,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: AreneTokens.space8),
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ),
        for (final match in matches)
          Expanded(
            child: Align(
              alignment: Alignment.center,
              child: _SeasonMatchCard(match: match),
            ),
          ),
      ],
    ),
  );
}

class _SeasonMatchCard extends StatelessWidget {
  const _SeasonMatchCard({required this.match});

  final SeasonMatch match;

  @override
  Widget build(BuildContext context) {
    final isNext = match.status == 'ready' || match.status == 'live';
    return InkWell(
      onTap: match.duelId == null && match.battleId == null
          ? null
          : () => context.push(
              match.duelId == null
                  ? '/direct/${match.battleId}'
                  : match.status == 'completed'
                  ? '/ceremonie/${match.duelId}'
                  : '/duel/${match.duelId}',
            ),
      borderRadius: BorderRadius.circular(AreneTokens.radiusCard),
      child: Container(
        width: 188,
        padding: const EdgeInsets.all(AreneTokens.space8),
        decoration: BoxDecoration(
          color: context.palette.card,
          borderRadius: BorderRadius.circular(AreneTokens.radiusCard),
          border: Border.all(
            color: isNext ? AreneColors.campB : context.palette.line,
            width: isNext ? 1.5 : 1,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _MatchCreator(creator: match.creatorA, winner: match.winner?.id),
            Divider(height: AreneTokens.space12, color: context.palette.line),
            _MatchCreator(creator: match.creatorB, winner: match.winner?.id),
            if (match.winner != null) ...[
              const SizedBox(height: AreneTokens.space4),
              Text(
                'Vainqueur : ${match.winner!.name}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(color: context.palette.goldText),
              ),
            ] else if (isNext)
              Text(
                'Prochain match',
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(color: AreneColors.campB),
              ),
          ],
        ),
      ),
    );
  }
}

class _MatchCreator extends StatelessWidget {
  const _MatchCreator({required this.creator, required this.winner});

  final SeasonCreator creator;
  final String? winner;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      CircleAvatar(
        radius: 16,
        backgroundColor: context.palette.cardRelief,
        foregroundImage: creator.avatarUrl == null
            ? null
            : NetworkImage(creator.avatarUrl!),
        child: Text(creator.name.isEmpty ? '?' : creator.name[0]),
      ),
      const SizedBox(width: AreneTokens.space8),
      Expanded(
        child: Text(
          creator.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            fontWeight: creator.id == winner ? FontWeight.bold : null,
            color: creator.id == winner
                ? context.palette.goldText
                : context.palette.text,
          ),
        ),
      ),
    ],
  );
}

class _TribeRow extends StatelessWidget {
  const _TribeRow({required this.rank, required this.tribe});

  final int rank;
  final SeasonTribe tribe;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AreneTokens.space4),
    child: AreneCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AreneTokens.space12,
        vertical: AreneTokens.space8,
      ),
      child: Row(
        children: [
          Text('$rank', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(width: AreneTokens.space8),
          const Icon(Icons.groups_outlined, color: AreneColors.campB),
          const SizedBox(width: AreneTokens.space8),
          Expanded(child: Text(tribe.creatorName)),
          Text('${tribe.activeSupporters} voix'),
        ],
      ),
    ),
  );
}

class RankingPage extends ConsumerStatefulWidget {
  const RankingPage({super.key});

  @override
  ConsumerState<RankingPage> createState() => _RankingPageState();
}

class _RankingPageState extends ConsumerState<RankingPage> {
  var _category = 'creators';
  var _period = 'season';

  @override
  Widget build(BuildContext context) {
    final season = ref.watch(currentSeasonProvider);
    return Scaffold(
      backgroundColor: context.palette.background,
      body: SafeArea(
        child: season.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => _SeasonError(
            onRetry: () => ref.invalidate(currentSeasonProvider),
          ),
          data: (value) => value == null
              ? const _SeasonEmpty()
              : _rankingBody(context, value),
        ),
      ),
    );
  }

  Widget _rankingBody(BuildContext context, SeasonSnapshot season) {
    final ranking = switch (_category) {
      'creators' => ref.watch(creatorRankingProvider((season.id, _period))),
      'tribes' => ref.watch(tribeRankingProvider((season.id, _period))),
      _ => ref.watch(voterRankingProvider((season.id, _period))),
    };
    return ListView(
      padding: const EdgeInsets.all(AreneTokens.space12),
      children: [
        const SeasonSubtabs(selected: 'Classement'),
        const SizedBox(height: AreneTokens.space12),
        AreneCard(
          child: Text(
            season.name,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ),
        const SizedBox(height: AreneTokens.space8),
        Wrap(
          spacing: AreneTokens.space8,
          children: [
            _RankingChip(
              label: 'Créateurs',
              selected: _category == 'creators',
              onTap: () => setState(() => _category = 'creators'),
            ),
            _RankingChip(
              label: 'Tribus',
              selected: _category == 'tribes',
              onTap: () => setState(() => _category = 'tribes'),
            ),
            _RankingChip(
              label: 'Votants',
              selected: _category == 'voters',
              onTap: () => setState(() => _category = 'voters'),
            ),
          ],
        ),
        const SizedBox(height: AreneTokens.space8),
        Wrap(
          spacing: AreneTokens.space8,
          children: [
            _RankingChip(
              label: 'Semaine',
              selected: _period == 'week',
              onTap: () => setState(() => _period = 'week'),
            ),
            _RankingChip(
              label: 'Saison',
              selected: _period == 'season',
              onTap: () => setState(() => _period = 'season'),
            ),
          ],
        ),
        const SizedBox(height: AreneTokens.space12),
        ranking.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) =>
              const Center(child: Text('Impossible de charger le classement.')),
          data: (items) => switch (_category) {
            'creators' => Column(
              children: [
                for (final entry in items as List<SeasonCreatorStanding>)
                  _CreatorStandingRow(standing: entry),
              ],
            ),
            'tribes' => Column(
              children: [
                for (
                  var index = 0;
                  index < (items as List<SeasonTribe>).length;
                  index++
                )
                  _TribeRow(rank: index + 1, tribe: items[index]),
              ],
            ),
            _ => _voterRankingRows(context, items as SeasonVoterRankingPage),
          },
        ),
      ],
    );
  }

  Widget _voterRankingRows(BuildContext context, SeasonVoterRankingPage page) =>
      Column(
        children: [
          for (final entry in page.items) _VoterStandingRow(standing: entry),
          if (page.myRank case final rank?)
            Padding(
              padding: const EdgeInsets.all(AreneTokens.space8),
              child: Text(
                'Tu es ${rank}e',
                style: Theme.of(context).textTheme.titleSmall
                    ?.copyWith(color: context.palette.goldText),
              ),
            ),
        ],
      );
}

class _RankingChip extends StatelessWidget {
  const _RankingChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ChoiceChip(
    label: Text(label),
    selected: selected,
    onSelected: (_) => onTap(),
    selectedColor: AreneColors.action,
    labelStyle: TextStyle(
      color: selected
          ? context.palette.followButtonForeground
          : context.palette.text,
    ),
  );
}

class _CreatorStandingRow extends StatelessWidget {
  const _CreatorStandingRow({required this.standing});

  final SeasonCreatorStanding standing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AreneTokens.space4),
    child: AreneCard(
      padding: const EdgeInsets.all(AreneTokens.space8),
      child: Row(
        children: [
          Text('${standing.rank}.'),
          const SizedBox(width: AreneTokens.space8),
          CircleAvatar(
            backgroundColor: context.palette.cardRelief,
            foregroundImage: standing.creator.avatarUrl == null
                ? null
                : NetworkImage(standing.creator.avatarUrl!),
            child: Text(standing.creator.name[0]),
          ),
          const SizedBox(width: AreneTokens.space8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(standing.creator.name),
                Text(
                  '${standing.wins} victoires · ${standing.votesReceived} voix · ${standing.winStreak} de suite',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: context.palette.secondaryText),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _VoterStandingRow extends StatelessWidget {
  const _VoterStandingRow({required this.standing});

  final SeasonVoterStanding standing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AreneTokens.space4),
    child: AreneCard(
      padding: const EdgeInsets.all(AreneTokens.space8),
      child: Row(
        children: [
          Text('${standing.rank}.'),
          const SizedBox(width: AreneTokens.space8),
          Expanded(
            child: Text(
              standing.isCurrentUser ? 'Toi · ${standing.name}' : standing.name,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: standing.isCurrentUser
                    ? context.palette.goldText
                    : context.palette.text,
              ),
            ),
          ),
          Text('${standing.flair} flair'),
        ],
      ),
    ),
  );
}

String _roundName(int round, int totalRounds) {
  final remaining = totalRounds - round;
  return switch (remaining) {
    0 => 'Finale',
    1 => 'Demi-finales',
    2 => 'Quarts de finale',
    3 => 'Huitièmes de finale',
    _ => 'Tour $round',
  };
}

String _dateLabel(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';

class PeopleJuryPage extends ConsumerWidget {
  const PeopleJuryPage({super.key, required this.battleId});

  final String battleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ToujoursNuit(
    child: Scaffold(
      backgroundColor: AreneColors.abyss,
      appBar: AppBar(
        backgroundColor: AreneColors.abyss,
        title: const Text('Le Jury du Peuple'),
      ),
      body: ref
          .watch(peopleJuryProvider(battleId))
          .when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => const Center(
              child: Text('Impossible de charger le Jury du Peuple.'),
            ),
            data: (panel) => ListView(
              padding: const EdgeInsets.all(AreneTokens.space16),
              children: [
                Text(
                  panel.members.isEmpty
                      ? 'Le choix du Jury sera révélé au moment du verdict.'
                      : 'Le Jury du Peuple a choisi',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: AreneTokens.space16),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: AreneTokens.space8,
                  runSpacing: AreneTokens.space8,
                  children: [
                    for (final member in panel.members)
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircleAvatar(
                            radius: 25,
                            backgroundColor: context.palette.card,
                            foregroundImage: member.avatarUrl == null
                                ? null
                                : NetworkImage(member.avatarUrl!),
                            child: Text(member.name[0]),
                          ),
                          Text(
                            member.name,
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                          if (member.choiceSide != null)
                            Text(
                              'Camp ${member.choiceSide}',
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(color: AreneColors.gold),
                            ),
                        ],
                      ),
                  ],
                ),
                if (panel.status == 'revealed') ...[
                  const SizedBox(height: AreneTokens.space24),
                  Text(
                    'Tirage vérifiable',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  SelectableText('Candidats · ${panel.candidateHash}'),
                  SelectableText('Scellement · ${panel.seedCommitment}'),
                  if (panel.verificationSeed case final seed?)
                    SelectableText('Clé révélée · $seed'),
                ],
              ],
            ),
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
  Widget build(BuildContext context) =>
      ToujoursNuit(child: _buildCredits(context));

  Widget _buildCredits(BuildContext context) {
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
            FilledButton.icon(
              onPressed: () => _shareCredits(credits.shareUrl),
              icon: const Icon(Icons.share_outlined),
              label: const Text('Partager : mon nom est dans le générique'),
              style: FilledButton.styleFrom(
                backgroundColor: AreneColors.action,
                foregroundColor: context.palette.followButtonForeground,
              ),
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
              for (final entry in credits.entries)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: AreneTokens.space2,
                  ),
                  child: Text(
                    entry.name,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: entry.isCurrentUser
                          ? context.palette.goldText
                          : context.palette.text,
                    ),
                  ),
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

  Future<void> _shareCredits(String? shareUrl) async {
    if (shareUrl == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Le lien de partage n’est pas configuré sur le serveur.',
          ),
        ),
      );
      return;
    }
    try {
      await SharePlus.instance.share(
        ShareParams(text: 'Mon nom est dans le générique d’Arène : $shareUrl'),
      );
    } on Exception catch (error, stackTrace) {
      debugPrint('Échec du partage du générique : $error\n$stackTrace');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Impossible de partager le générique.')),
      );
    }
  }
}
