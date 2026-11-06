import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/format/nombres.dart';
import '../../../core/design/arene_images.dart';
import '../../../core/design/arene_palette.dart';
import '../../../core/design/arene_colors.dart';
import '../../../core/design/camp_palette.dart';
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
    final rounds = _matchesByRound(season.matches);
    final nextMatch =
        season.matches.where((match) => match.status == 'live').firstOrNull ??
        season.matches.where((match) => match.status == 'ready').firstOrNull ??
        season.matches
            .where((match) => match.status == 'scheduled')
            .firstOrNull;
    final firstRoundMatchCount = rounds[1]?.length ?? 0;
    final totalWeeks = firstRoundMatchCount > 0
        ? firstRoundMatchCount
        : season.totalWeeks;
    return ListView(
      padding: const EdgeInsets.all(AreneTokens.space12),
      children: [
        const SeasonSubtabs(selected: 'Saison'),
        const SizedBox(height: AreneTokens.space12),
        AreneCard(
          padding: const EdgeInsets.all(AreneTokens.space12),
          child: Text(
            season.name,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        const SizedBox(height: AreneTokens.space8),
        AreneCard(
          padding: const EdgeInsets.symmetric(
            horizontal: AreneTokens.space16,
            vertical: AreneTokens.space12,
          ),
          child: Row(
            children: [
              const Icon(Icons.emoji_events_outlined, color: AreneColors.gold),
              const SizedBox(width: AreneTokens.space8),
              Expanded(
                child: Text(
                  'Semaine ${season.currentWeek} sur $totalWeeks',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              Text(
                rounds.entries
                    .where((entry) => entry.key < rounds.length)
                    .map((entry) => entry.value.length)
                    .join(' / '),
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
        _SeasonTree(matchesByRound: rounds),
        if (nextMatch != null) ...[
          const SizedBox(height: AreneTokens.space8),
          _NextSeasonMatchCard(match: nextMatch),
        ],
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

Map<int, List<SeasonMatch>> _matchesByRound(List<SeasonMatch> matches) {
  final rounds = <int, List<SeasonMatch>>{};
  for (final match in matches) {
    rounds.putIfAbsent(match.round, () => []).add(match);
  }
  for (final round in rounds.values) {
    round.sort((left, right) => left.position.compareTo(right.position));
  }
  return rounds;
}

class _SeasonTree extends StatelessWidget {
  const _SeasonTree({required this.matchesByRound});

  final Map<int, List<SeasonMatch>> matchesByRound;

  @override
  Widget build(BuildContext context) {
    final rounds = matchesByRound.keys.toList()..sort();
    final rows = [
      for (final round in rounds)
        [
          for (final match in matchesByRound[round]!) ...[
            _BracketNode(
              creator: match.creatorA,
              eliminated: _wasEliminated(match.creatorA, match),
              won:
                  match.winner?.id == match.creatorA.id &&
                  match.creatorA.id.isNotEmpty,
            ),
            _BracketNode(
              creator: match.creatorB,
              eliminated: _wasEliminated(match.creatorB, match),
              won:
                  match.winner?.id == match.creatorB.id &&
                  match.creatorB.id.isNotEmpty,
            ),
          ],
        ],
    ];
    final rowCounts = rows.map((row) => row.length).toList();
    final nodeDiameter =
        (MediaQuery.sizeOf(context).width - 48) / (rowCounts.firstOrNull ?? 2);
    final diameter = nodeDiameter.clamp(18.0, 46.0);
    const rowHeight = 62.0;
    final treeHeight = rounds.length * rowHeight + 58;
    return AreneCard(
      padding: const EdgeInsets.fromLTRB(
        AreneTokens.space8,
        AreneTokens.space12,
        AreneTokens.space8,
        AreneTokens.space8,
      ),
      child: SizedBox(
        height: treeHeight,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final treeWidth = constraints.maxWidth;
            return Stack(
              children: [
                CustomPaint(
                  size: Size(treeWidth, treeHeight),
                  painter: _BracketLinesPainter(
                    rowCounts: rowCounts,
                    rowHeight: rowHeight,
                    color: context.palette.line,
                    nodeDiameter: diameter,
                  ),
                ),
                for (var rowIndex = 0; rowIndex < rows.length; rowIndex++)
                  for (var index = 0; index < rows[rowIndex].length; index++)
                    Positioned(
                      left:
                          treeWidth * (index + .5) / rows[rowIndex].length -
                          diameter / 2,
                      top: rowIndex * rowHeight + 8,
                      width: diameter,
                      height: diameter + 15,
                      child: _BracketCreator(
                        node: rows[rowIndex][index],
                        diameter: diameter,
                      ),
                    ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Column(
                    children: [
                      Image.asset(
                        AreneImages.coupes.championSaison,
                        height: 42,
                        fit: BoxFit.contain,
                        semanticLabel: 'Coupe de champion de saison',
                      ),
                      Text(
                        'Finale · Champion de saison',
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: context.palette.goldText,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  bool _wasEliminated(SeasonCreator creator, SeasonMatch match) =>
      match.status == 'completed' &&
      match.winner != null &&
      creator.id.isNotEmpty &&
      creator.id != match.winner!.id;
}

class _BracketNode {
  const _BracketNode({
    required this.creator,
    this.eliminated = false,
    this.won = false,
  });

  final SeasonCreator creator;
  final bool eliminated;
  final bool won;
}

class _BracketCreator extends StatelessWidget {
  const _BracketCreator({required this.node, required this.diameter});

  final _BracketNode node;
  final double diameter;

  @override
  Widget build(BuildContext context) {
    final creator = node.creator;
    return Tooltip(
      message: creator.name,
      child: Semantics(
        label: creator.name,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: diameter,
              height: diameter,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: node.eliminated
                      ? AreneColors.error
                      : context.palette.line,
                  width: 1.5,
                ),
              ),
              child: CircleAvatar(
                radius: diameter / 2,
                backgroundColor: context.palette.cardRelief,
                foregroundImage: creator.avatarUrl == null
                    ? null
                    : NetworkImage(creator.avatarUrl!),
                child: Text(
                  creator.id.isEmpty || creator.name.isEmpty
                      ? '?'
                      : creator.name.characters.first,
                  style: TextStyle(fontSize: diameter * .45),
                ),
              ),
            ),
            if (node.won)
              Positioned(
                right: -3,
                bottom: -3,
                child: Icon(
                  Icons.emoji_events,
                  size: (diameter * .42).clamp(9, 15),
                  color: AreneColors.gold,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _BracketLinesPainter extends CustomPainter {
  const _BracketLinesPainter({
    required this.rowCounts,
    required this.rowHeight,
    required this.color,
    required this.nodeDiameter,
  });

  final List<int> rowCounts;
  final double rowHeight;
  final Color color;
  final double nodeDiameter;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    for (var row = 0; row + 1 < rowCounts.length; row++) {
      final currentCount = rowCounts[row];
      final nextCount = rowCounts[row + 1];
      if (currentCount == 0 || nextCount == 0) continue;
      final currentY = row * rowHeight + 8 + nodeDiameter / 2;
      final nextY = (row + 1) * rowHeight + 8 + nodeDiameter / 2;
      for (var node = 0; node + 1 < currentCount; node += 2) {
        final left = size.width * (node + .5) / currentCount;
        final right = size.width * (node + 1.5) / currentCount;
        final middle = (left + right) / 2;
        final path = Path()
          ..moveTo(left, currentY)
          ..lineTo(left, currentY + (nextY - currentY) / 2)
          ..lineTo(right, currentY + (nextY - currentY) / 2)
          ..lineTo(right, currentY)
          ..moveTo(middle, currentY + (nextY - currentY) / 2)
          ..lineTo(middle, nextY);
        canvas.drawPath(path, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_BracketLinesPainter oldDelegate) =>
      oldDelegate.rowCounts != rowCounts ||
      oldDelegate.rowHeight != rowHeight ||
      oldDelegate.color != color ||
      oldDelegate.nodeDiameter != nodeDiameter;
}

class _NextSeasonMatchCard extends StatefulWidget {
  const _NextSeasonMatchCard({required this.match});

  final SeasonMatch match;

  @override
  State<_NextSeasonMatchCard> createState() => _NextSeasonMatchCardState();
}

class _NextSeasonMatchCardState extends State<_NextSeasonMatchCard> {
  @override
  Widget build(BuildContext context) {
    final match = widget.match;
    final isLive = match.status == 'live';
    final date = match.scheduledAt;
    return AreneCard(
      padding: const EdgeInsets.all(AreneTokens.space12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isLive
                      ? 'En direct · ${match.creatorA.name} contre ${match.creatorB.name}'
                      : 'Prochain match',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: isLive ? AreneColors.error : context.palette.text,
                  ),
                ),
                if (date != null)
                  Text(
                    date,
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: context.palette.secondaryText),
                  ),
              ],
            ),
          ),
          TextButton(onPressed: null, child: const Text('Me le rappeler')),
        ],
      ),
    );
  }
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
          Text(
            '$rank.',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: AreneColors.action,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(width: AreneTokens.space8),
          CircleAvatar(
            radius: 22,
            backgroundColor: context.palette.cardRelief,
            foregroundImage: tribe.avatarUrl == null
                ? null
                : NetworkImage(tribe.avatarUrl!),
            child: Text(tribe.creatorName.characters.first),
          ),
          const SizedBox(width: AreneTokens.space8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tribe.tribeName),
                Text(
                  '${formatCompact(tribe.activeSupporters)} supporters actifs',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: context.palette.secondaryText),
                ),
              ],
            ),
          ),
          Text(
            '${formatCompact(tribe.energy)} énergie',
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(color: context.palette.actionText),
          ),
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
  var _category = 'general';
  var _period = 'season';
  SeasonTalent? _talent;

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
      'communities' => ref.watch(tribeRankingProvider((season.id, _period))),
      'voters' => ref.watch(voterRankingProvider((season.id, _period))),
      _ => ref.watch(creatorRankingProvider((season.id, _period))),
    };
    return ListView(
      padding: const EdgeInsets.all(AreneTokens.space12),
      children: [
        const SeasonSubtabs(selected: 'Classement'),
        const SizedBox(height: AreneTokens.space12),
        AreneCard(
          padding: const EdgeInsets.all(AreneTokens.space8),
          child: Row(
            children: [
              Image.asset(
                AreneImages.coupes.championSaison,
                width: 52,
                height: 52,
                fit: BoxFit.contain,
                semanticLabel: 'Coupe de champion de saison',
              ),
              const SizedBox(width: AreneTokens.space8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      season.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    Text(
                      '${_shortDate(season.startsAt)} – ${_shortDate(season.endsAt)}',
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: context.palette.secondaryText),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AreneTokens.space8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final (label, category) in [
                ('Général', 'general'),
                ('Créateurs', 'creators'),
                ('Communautés', 'communities'),
                ('Votants', 'voters'),
              ])
                Padding(
                  padding: const EdgeInsets.only(right: AreneTokens.space8),
                  child: _RankingChip(
                    label: label,
                    selected: _category == category,
                    onTap: () => setState(() => _category = category),
                  ),
                ),
            ],
          ),
        ),
        if (_category == 'general' || _category == 'creators') ...[
          const SizedBox(height: AreneTokens.space8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _RankingChip(
                  label: 'Toutes',
                  selected: _talent == null,
                  onTap: () => setState(() => _talent = null),
                ),
                for (final talent in SeasonTalent.values)
                  Padding(
                    padding: const EdgeInsets.only(left: AreneTokens.space4),
                    child: _RankingChip(
                      label: talent.label,
                      selected: _talent == talent,
                      onTap: () => setState(() => _talent = talent),
                    ),
                  ),
              ],
            ),
          ),
        ],
        const SizedBox(height: AreneTokens.space8),
        Row(
          children: [
            _RankingChip(
              label: 'Semaine',
              selected: _period == 'week',
              onTap: () => setState(() => _period = 'week'),
            ),
            const SizedBox(width: AreneTokens.space8),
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
            'general' ||
            'creators' => _creatorRows(items as List<SeasonCreatorStanding>),
            'communities' => Column(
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

  Widget _creatorRows(List<SeasonCreatorStanding> standings) {
    final filtered = _talent == null
        ? standings
        : standings.where((entry) => entry.creator.talent == _talent).toList();
    return Column(
      children: [
        for (final entry in filtered) _CreatorStandingRow(standing: entry),
        if (_talent != null && filtered.isEmpty)
          const Padding(
            padding: EdgeInsets.all(AreneTokens.space16),
            child: Text('Aucun créateur dans cette catégorie pour le moment.'),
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
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      border: Border(bottom: BorderSide(color: context.palette.line)),
    ),
    padding: const EdgeInsets.symmetric(vertical: AreneTokens.space8),
    child: Row(
      children: [
        Text(
          '${standing.rank}.',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: AreneColors.action,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(width: AreneTokens.space8),
        CircleAvatar(
          radius: 24,
          backgroundColor: context.palette.cardRelief,
          foregroundImage: standing.creator.avatarUrl == null
              ? null
              : NetworkImage(standing.creator.avatarUrl!),
          child: Text(standing.creator.name.characters.first),
        ),
        const SizedBox(width: AreneTokens.space8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                standing.creator.name,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              Text(
                '${_winCount(standing.wins)} · ${formatCompact(standing.votesReceived)} voix · ${standing.winStreak} de suite',
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: context.palette.secondaryText),
              ),
            ],
          ),
        ),
        if (standing.rank == 1)
          const Icon(Icons.emoji_events, color: AreneColors.gold, size: 30),
      ],
    ),
  );
}

String _winCount(int wins) => '$wins ${wins == 1 ? 'victoire' : 'victoires'}';

class _VoterStandingRow extends StatelessWidget {
  const _VoterStandingRow({required this.standing});

  final SeasonVoterStanding standing;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      border: Border(bottom: BorderSide(color: context.palette.line)),
    ),
    padding: const EdgeInsets.symmetric(vertical: AreneTokens.space8),
    child: Row(
      children: [
        Text(
          '${standing.rank}.',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: AreneColors.action,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(width: AreneTokens.space8),
        CircleAvatar(
          radius: 24,
          backgroundColor: context.palette.cardRelief,
          foregroundImage: standing.avatarUrl == null
              ? null
              : NetworkImage(standing.avatarUrl!),
          child: Text(standing.name.characters.first),
        ),
        const SizedBox(width: AreneTokens.space8),
        Expanded(
          child: Text(
            standing.isCurrentUser ? 'Toi · ${standing.name}' : standing.name,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: standing.isCurrentUser
                  ? context.palette.goldText
                  : context.palette.text,
            ),
          ),
        ),
        Text('${formatCompact(standing.flair)} flair'),
      ],
    ),
  );
}

String _shortDate(DateTime date) {
  const months = [
    'janv.',
    'févr.',
    'mars',
    'avr.',
    'mai',
    'juin',
    'juil.',
    'août',
    'sept.',
    'oct.',
    'nov.',
    'déc.',
  ];
  return '${date.day} ${months[date.month - 1]} ${date.year}';
}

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
                Row(
                  children: [
                    for (final contestant in panel.contestants)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AreneTokens.space4,
                          ),
                          child: _JuryContestantCard(contestant: contestant),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: AreneTokens.space20),
                Text(
                  panel.members.isEmpty
                      ? 'Le choix du Jury sera révélé au moment du verdict.'
                      : 'Le Jury du Peuple a choisi',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: AreneTokens.space12),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: AreneTokens.space4,
                  children: [
                    for (final member in panel.members)
                      SizedBox(
                        width: 44,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircleAvatar(
                              radius: 20,
                              backgroundColor: context.palette.card,
                              foregroundImage: member.avatarUrl == null
                                  ? null
                                  : NetworkImage(member.avatarUrl!),
                              child: Text(member.name.characters.first),
                            ),
                            Text(
                              member.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.labelSmall,
                            ),
                            if (member.choiceSide != null)
                              Text(
                                _juryChoiceName(panel, member.choiceSide!),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.labelSmall
                                    ?.copyWith(color: AreneColors.gold),
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
                if (panel.status == 'revealed') ...[
                  const SizedBox(height: AreneTokens.space24),
                  ExpansionTile(
                    title: const Text('Vérifier le tirage'),
                    children: [
                      SelectableText('Candidats · ${panel.candidateHash}'),
                      SelectableText('Scellement · ${panel.seedCommitment}'),
                      if (panel.verificationSeed case final seed?)
                        SelectableText('Clé révélée · $seed'),
                    ],
                  ),
                ],
              ],
            ),
          ),
    ),
  );
}

String _juryChoiceName(PeopleJuryPanel panel, String side) {
  for (final contestant in panel.contestants) {
    if (contestant.side == side) return contestant.name;
  }
  return '';
}

class _JuryContestantCard extends StatelessWidget {
  const _JuryContestantCard({required this.contestant});

  final PeopleJuryContestant contestant;

  @override
  Widget build(BuildContext context) {
    final color = CampPalette.colorFor(
      contestant.campColorId,
      fallback: contestant.side == 'A' ? AreneColors.campA : AreneColors.campB,
    );
    return Container(
      padding: const EdgeInsets.all(AreneTokens.space8),
      decoration: BoxDecoration(
        color: context.palette.card,
        border: Border.all(color: color, width: 1.5),
        borderRadius: BorderRadius.circular(AreneTokens.radiusCard),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: context.palette.cardRelief,
            foregroundImage: contestant.avatarUrl == null
                ? null
                : NetworkImage(contestant.avatarUrl!),
            child: Text(
              contestant.name.characters.first.toUpperCase(),
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          const SizedBox(height: AreneTokens.space8),
          Text(
            contestant.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          if (contestant.campName != null)
            Text(
              contestant.campName!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall
                  ?.copyWith(color: color),
            ),
        ],
      ),
    );
  }
}

class SeasonCreditsPage extends ConsumerStatefulWidget {
  const SeasonCreditsPage({super.key, required this.seasonId});

  final String seasonId;

  @override
  ConsumerState<SeasonCreditsPage> createState() => _SeasonCreditsPageState();
}

class _SeasonCreditsPageState extends ConsumerState<SeasonCreditsPage> {
  final ScrollController _scrollController = ScrollController();
  final List<String?> _cursors = [null];
  var _autoScrolling = false;
  var _autoScrollScheduled = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      if (_autoScrolling && _scrollController.hasClients) {
        _scrollController.jumpTo(_scrollController.offset);
      }
      _autoScrolling = false;
      return;
    }
    if (_autoScrolling) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_scrollCredits());
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pageStates = [
      for (final cursor in _cursors)
        ref.watch(seasonCreditsProvider((widget.seasonId, cursor))),
    ];
    final pages = <SeasonCreditsPageData>[];
    Object? loadError;
    for (final state in pageStates) {
      state.when(
        data: pages.add,
        error: (error, _) => loadError ??= error,
        loading: () {},
      );
    }
    if (pages.isEmpty) {
      return ToujoursNuit(
        child: Scaffold(
          backgroundColor: AreneColors.abyss,
          body: Center(
            child: loadError == null
                ? const CircularProgressIndicator()
                : const Text('Impossible de charger le générique. Réessaie.'),
          ),
        ),
      );
    }
    _scheduleAutoScroll();
    final credits = pages.first;
    final entries = pages.expand((page) => page.entries).toList();
    final nextCursor = pages.last.nextCursor;
    return ToujoursNuit(
      child: Scaffold(
        backgroundColor: AreneColors.abyss,
        body: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              AreneImages.fonds.ceremonie,
              fit: BoxFit.cover,
              semanticLabel: 'Arène de la cérémonie',
            ),
            ColoredBox(color: AreneColors.abyss.withValues(alpha: .8)),
            SafeArea(
              child: Column(
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      onPressed: () => context.pop(),
                      tooltip: 'Retour',
                      icon: const Icon(
                        Icons.arrow_back,
                        color: AreneColors.ivory,
                      ),
                    ),
                  ),
                  Expanded(
                    child: NotificationListener<ScrollNotification>(
                      onNotification: (notification) {
                        if (nextCursor != null &&
                            notification.metrics.extentAfter < 240) {
                          _loadNext(nextCursor);
                        }
                        return false;
                      },
                      child: ListView(
                        controller: _scrollController,
                        padding: const EdgeInsets.fromLTRB(
                          AreneTokens.space24,
                          AreneTokens.space24,
                          AreneTokens.space24,
                          AreneTokens.space24,
                        ),
                        children: [
                          Text(
                            '${credits.roll.seasonName.toUpperCase()} · UNE SAISON ÉCRITE PAR ${credits.roll.voteCount} VOIX',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(
                                  color: AreneColors.ivory,
                                  letterSpacing: 1.2,
                                ),
                          ),
                          const SizedBox(height: AreneTokens.space24),
                          Image.asset(
                            AreneImages.coupes.championSaison,
                            height: 112,
                            fit: BoxFit.contain,
                            semanticLabel: 'Coupe de champion de saison',
                          ),
                          Text(
                            'CHAMPION',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.labelLarge
                                ?.copyWith(
                                  color: AreneColors.gold,
                                  letterSpacing: 2,
                                ),
                          ),
                          if (credits.roll.championName case final name?)
                            Text(
                              name,
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.headlineMedium
                                  ?.copyWith(
                                    color: AreneColors.gold,
                                    fontWeight: FontWeight.w800,
                                  ),
                            ),
                          const SizedBox(height: AreneTokens.space24),
                          _CreditsNames(
                            title: 'Les créateurs',
                            names: credits.roll.creatorNames,
                          ),
                          if (credits.roll.juryNames.isNotEmpty)
                            _CreditsNames(
                              title: 'Le Jury',
                              names: credits.roll.juryNames,
                            ),
                          _CreditsNames(
                            title: 'Le Jury du Peuple',
                            names: credits.roll.peopleJuryNames,
                          ),
                          if (credits.roll.loudestTribe case final tribe?)
                            Padding(
                              padding: const EdgeInsets.only(
                                top: AreneTokens.space24,
                              ),
                              child: Text(
                                'Le plus grand cri : $tribe',
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.titleSmall
                                    ?.copyWith(color: AreneColors.ivory),
                              ),
                            ),
                          if (credits.roll.decisiveVoiceNames.isNotEmpty)
                            _CreditsNames(
                              title: 'La voix décisive de la finale',
                              names: credits.roll.decisiveVoiceNames,
                            ),
                          const SizedBox(height: AreneTokens.space24),
                          Text(
                            'ILS ONT VOTÉ',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(
                                  color: AreneColors.gold,
                                  letterSpacing: 2,
                                ),
                          ),
                          const SizedBox(height: AreneTokens.space8),
                          if (entries.isEmpty)
                            const Text(
                              'Aucun nom à afficher pour cette saison.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: AreneColors.ivory),
                            )
                          else
                            for (final entry in entries)
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: AreneTokens.space2,
                                ),
                                child: Text(
                                  entry.isCurrentUser
                                      ? '${entry.name} · toi'
                                      : entry.name,
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context).textTheme.bodyLarge
                                      ?.copyWith(
                                        color: entry.isCurrentUser
                                            ? AreneColors.gold
                                            : AreneColors.ivory,
                                        fontWeight: entry.isCurrentUser
                                            ? FontWeight.w800
                                            : FontWeight.w500,
                                      ),
                                ),
                              ),
                          if (loadError != null)
                            TextButton(
                              onPressed: () => _retryLastPage(),
                              child: const Text('Réessayer le chargement'),
                            ),
                          const SizedBox(height: AreneTokens.space24),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(AreneTokens.space12),
                    child: FilledButton.icon(
                      onPressed: () => _shareCredits(credits.shareUrl),
                      icon: const Icon(Icons.share),
                      label: const Text(
                        'Partager : mon nom est dans le générique',
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: AreneColors.action,
                        foregroundColor: AreneColors.ivory,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _scrollCredits() async {
    if (_autoScrolling ||
        !mounted ||
        MediaQuery.disableAnimationsOf(context) ||
        !_scrollController.hasClients) {
      return;
    }
    _autoScrolling = true;
    while (mounted &&
        !MediaQuery.disableAnimationsOf(context) &&
        _scrollController.hasClients) {
      final position = _scrollController.position;
      final distance = position.maxScrollExtent - position.pixels;
      if (distance <= 1) break;
      await _scrollController.animateTo(
        position.maxScrollExtent,
        duration: const Duration(seconds: 70),
        curve: Curves.linear,
      );
    }
    _autoScrolling = false;
  }

  void _scheduleAutoScroll() {
    if (_autoScrollScheduled ||
        _autoScrolling ||
        MediaQuery.disableAnimationsOf(context)) {
      return;
    }
    _autoScrollScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _autoScrollScheduled = false;
      if (mounted) unawaited(_scrollCredits());
    });
  }

  void _loadNext(String cursor) {
    if (_cursors.contains(cursor)) return;
    setState(() => _cursors.add(cursor));
  }

  void _retryLastPage() {
    if (_cursors.length < 2) return;
    final cursor = _cursors.last;
    ref.invalidate(seasonCreditsProvider((widget.seasonId, cursor)));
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

class _CreditsNames extends StatelessWidget {
  const _CreditsNames({required this.title, required this.names});

  final String title;
  final List<String> names;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AreneTokens.space24),
    child: Column(
      children: [
        Text(
          title,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(color: AreneColors.gold, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: AreneTokens.space8),
        for (final name in names)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AreneTokens.space2),
            child: Text(
              name,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: AreneColors.ivory),
            ),
          ),
      ],
    ),
  );
}
