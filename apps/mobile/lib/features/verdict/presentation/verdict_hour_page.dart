import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/arene_colors.dart';
import '../../../core/design/arene_images.dart';
import '../../../core/design/arene_palette.dart';
import '../../../core/design/arene_text.dart';
import '../../../core/design/camp_palette.dart';
import '../../../core/design/tokens.dart';
import '../../../core/widgets/arene_logo.dart';
import '../../../core/widgets/glow_image.dart';
import '../../duels/duels.dart';
import '../domain/verdict.dart';
import 'verdict_providers.dart';

class VerdictHourPage extends ConsumerStatefulWidget {
  const VerdictHourPage({super.key});

  @override
  ConsumerState<VerdictHourPage> createState() => _VerdictHourPageState();
}

class _VerdictHourPageState extends ConsumerState<VerdictHourPage> {
  Timer? _clockTimer;
  late DateTime _now;

  DateTime _readClock() => ref.read(verdictClockProvider)();

  @override
  void initState() {
    super.initState();
    _now = _readClock();
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      final now = _readClock();
      if (!mounted || now.isAtSameMomentAs(_now)) return;
      final previousDay = _beninDay(_now);
      final previousVerdictState = _isVerdictTime(_now);
      setState(() => _now = now);
      if (previousDay != _beninDay(now) ||
          previousVerdictState != _isVerdictTime(now)) {
        ref.invalidate(dayVerdictsProvider);
      }
    });
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final day = ref.watch(dayVerdictsProvider);
    final isVerdictTime = _isVerdictTime(_now);
    final countdown = _countdownLabel(_now);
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
          PopupMenuButton<void>(
            tooltip: 'Options',
            icon: const Icon(Icons.more_vert),
            itemBuilder: (_) => const [
              PopupMenuItem<void>(
                enabled: false,
                child: Text('Heure du Verdict'),
              ),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: day.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) => _LoadError(
            message: 'Une erreur est survenue. Réessaie.',
            onRetry: () => ref.invalidate(dayVerdictsProvider),
          ),
          data: (data) => _VerdictList(
            day: data,
            now: _now,
            isVerdictTime: isVerdictTime,
            countdown: countdown,
          ),
        ),
      ),
    );
  }
}

class _VerdictList extends StatelessWidget {
  const _VerdictList({
    required this.day,
    required this.now,
    required this.isVerdictTime,
    required this.countdown,
  });

  final VerdictDay day;
  final DateTime now;
  final bool isVerdictTime;
  final String countdown;

  @override
  Widget build(BuildContext context) {
    final duels = isVerdictTime
        ? day.items
        : day.items
              .where(
                (item) =>
                    item.status == VerdictDayStatus.pending &&
                    item.votingClosesAt.isAfter(now),
              )
              .toList(growable: false);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AreneTokens.space12,
            AreneTokens.space12,
            AreneTokens.space12,
            AreneTokens.space8,
          ),
          child: _VerdictBanner(
            isVerdictTime: isVerdictTime,
            countdown: countdown,
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AreneTokens.space16,
            AreneTokens.space8,
            AreneTokens.space16,
            AreneTokens.space8,
          ),
          child: Text('Mes duels du jour', style: AreneText.titleLarge),
        ),
        Expanded(
          child: duels.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(AreneTokens.space24),
                    child: Text(
                      isVerdictTime
                          ? 'Aucun duel révélé pour aujourd’hui.'
                          : 'Aucun duel ouvert pour le moment.',
                      textAlign: TextAlign.center,
                      style: AreneText.bodyMedium.copyWith(
                        color: context.palette.secondaryText,
                      ),
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AreneTokens.space16,
                  ),
                  itemCount: duels.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: AreneTokens.space8),
                  itemBuilder: (context, index) => _VerdictRow(
                    item: duels[index],
                    isVerdictTime: isVerdictTime,
                  ),
                ),
        ),
        if (isVerdictTime)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AreneTokens.space12,
              AreneTokens.space8,
              AreneTokens.space12,
              AreneTokens.space16,
            ),
            child: Text(
              day.summary.text,
              textAlign: TextAlign.center,
              style: AreneText.bodyMedium.copyWith(
                color: AreneColors.gold,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
      ],
    );
  }
}

class _VerdictBanner extends StatelessWidget {
  const _VerdictBanner({required this.isVerdictTime, required this.countdown});

  final bool isVerdictTime;
  final String countdown;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 128),
      padding: const EdgeInsets.symmetric(
        horizontal: AreneTokens.space8,
        vertical: AreneTokens.space12,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AreneColors.abyss,
            AreneColors.actionDeep.withValues(alpha: .5),
            AreneColors.abyss,
          ],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(AreneTokens.radiusCard),
        border: Border.all(color: AreneColors.gold.withValues(alpha: .75)),
        boxShadow: [
          BoxShadow(
            color: AreneColors.gold.withValues(alpha: .16),
            blurRadius: AreneTokens.space16,
          ),
        ],
      ),
      child: Row(
        children: [
          SizedBox(
            width: 96,
            height: 96,
            child: OverflowBox(
              minWidth: 112,
              maxWidth: 112,
              minHeight: 112,
              maxHeight: 112,
              child: GlowImage(
                image: AreneImages.coupes.heureDuVerdict,
                size: 96,
                glowColor: AreneColors.gold,
                semanticLabel: 'Trophée de l’Heure du Verdict',
              ),
            ),
          ),
          const SizedBox(width: AreneTokens.space8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'L’Heure du Verdict',
                  maxLines: 1,
                  style: AreneText.momentBanner.copyWith(fontSize: 22),
                ),
                const SizedBox(height: AreneTokens.space4),
                Text(
                  'Tous les duels du jour révélés',
                  style: AreneText.bodyMedium.copyWith(
                    color: context.palette.secondaryText,
                  ),
                ),
                const SizedBox(height: AreneTokens.space4),
                Text(
                  isVerdictTime ? '21 h' : 'Révélation dans $countdown',
                  style: AreneText.bodyMedium.copyWith(
                    color: isVerdictTime
                        ? context.palette.secondaryText
                        : AreneColors.gold,
                    fontWeight: isVerdictTime
                        ? FontWeight.normal
                        : FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _VerdictRow extends StatelessWidget {
  const _VerdictRow({required this.item, required this.isVerdictTime});

  final VerdictDayDuel item;
  final bool isVerdictTime;

  @override
  Widget build(BuildContext context) {
    final winner = isVerdictTime && item.status == VerdictDayStatus.revealed
        ? item.winner
        : null;
    final campColor = winner == null ? null : _campColor(winner);
    return Material(
      color: context.palette.card,
      borderRadius: BorderRadius.circular(AreneTokens.radiusCard),
      child: InkWell(
        borderRadius: BorderRadius.circular(AreneTokens.radiusCard),
        onTap: () => context.push('/ceremonie/${item.duel.id}'),
        child: SizedBox(
          height: 72,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AreneTokens.space12,
            ),
            child: Row(
              children: [
                Container(
                  width: AreneTokens.space4,
                  height: 48,
                  decoration: BoxDecoration(
                    color: campColor ?? context.palette.line,
                    borderRadius: BorderRadius.circular(AreneTokens.radiusPill),
                  ),
                ),
                const SizedBox(width: AreneTokens.space8),
                _WinnerAvatar(candidate: winner, tint: campColor),
                const SizedBox(width: AreneTokens.space8),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.duel.category,
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(color: context.palette.secondaryText),
                      ),
                      Text(
                        '${item.duel.campA.name} vs ${item.duel.campB.name}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                if (winner != null)
                  _WinnerPill(candidate: winner, color: campColor!)
                else if (isVerdictTime &&
                    item.status == VerdictDayStatus.revealed)
                  const _TiePill()
                else
                  Icon(
                    Icons.chevron_right,
                    color: context.palette.secondaryText,
                  ),
                if (winner != null)
                  Padding(
                    padding: const EdgeInsets.only(left: AreneTokens.space4),
                    child: Icon(
                      Icons.chevron_right,
                      color: context.palette.secondaryText,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _campColor(DuelCandidate candidate) => CampPalette.colorFor(
    candidate.campColorId,
    fallback: candidate.camp == DuelCamp.a
        ? CampPalette.options[0].color
        : CampPalette.options[1].color,
  );
}

class _WinnerAvatar extends StatelessWidget {
  const _WinnerAvatar({required this.candidate, required this.tint});

  final DuelCandidate? candidate;
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    final color = tint ?? context.palette.line;
    final imageUrl = candidate?.profilePictureUrl;
    return ClipOval(
      child: SizedBox(
        width: 44,
        height: 44,
        child: imageUrl == null
            ? _initial(color)
            : Image.network(
                imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => _initial(color),
              ),
      ),
    );
  }

  Widget _initial(Color color) => ColoredBox(
    color: color.withValues(alpha: .24),
    child: Center(
      child: candidate == null
          ? Icon(Icons.sports_kabaddi, color: color)
          : Text(
              candidate!.initial,
              style: AreneText.labelLarge.copyWith(color: color),
            ),
    ),
  );
}

class _WinnerPill extends StatelessWidget {
  const _WinnerPill({required this.candidate, required this.color});

  final DuelCandidate candidate;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(maxWidth: 104),
    padding: const EdgeInsets.symmetric(
      horizontal: AreneTokens.space12,
      vertical: AreneTokens.space8,
    ),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(AreneTokens.radiusPill),
    ),
    child: Text(
      candidate.name,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: Theme.of(context).textTheme.labelLarge
          ?.copyWith(color: AreneColors.abyss, fontWeight: FontWeight.w800),
    ),
  );
}

class _TiePill extends StatelessWidget {
  const _TiePill();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AreneTokens.space12,
      vertical: AreneTokens.space8,
    ),
    decoration: BoxDecoration(
      color: context.palette.cardRelief,
      borderRadius: BorderRadius.circular(AreneTokens.radiusPill),
    ),
    child: Text('Égalité', style: AreneText.labelLarge),
  );
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            message,
            style: Theme.of(context).textTheme.bodyLarge
                ?.copyWith(color: AreneColors.error),
          ),
          TextButton(onPressed: onRetry, child: const Text('Réessayer')),
        ],
      ),
    );
  }
}

bool _isVerdictTime(DateTime now) {
  final beninNow = now.toUtc().add(const Duration(hours: 1));
  return beninNow.hour >= 21;
}

String _beninDay(DateTime now) {
  final beninNow = now.toUtc().add(const Duration(hours: 1));
  return '${beninNow.year}-${beninNow.month}-${beninNow.day}';
}

String _countdownLabel(DateTime now) {
  final beninNow = now.toUtc().add(const Duration(hours: 1));
  var target = DateTime.utc(beninNow.year, beninNow.month, beninNow.day, 20);
  if (!target.isAfter(now.toUtc())) {
    target = target.add(const Duration(days: 1));
  }
  final seconds = target.difference(now.toUtc()).inSeconds;
  final hours = seconds ~/ Duration.secondsPerHour;
  final minutes = (seconds ~/ Duration.secondsPerMinute) % 60;
  final remainingSeconds = seconds % Duration.secondsPerMinute;
  return '${hours.toString().padLeft(2, '0')}:'
      '${minutes.toString().padLeft(2, '0')}:'
      '${remainingSeconds.toString().padLeft(2, '0')}';
}
