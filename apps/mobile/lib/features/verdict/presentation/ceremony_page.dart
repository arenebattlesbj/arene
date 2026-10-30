import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/arene_colors.dart';
import '../../../core/design/arene_images.dart';
import '../../../core/design/tokens.dart';
import '../../../core/widgets/creator_emblem.dart';
import '../../../core/widgets/neon_button.dart';
import '../../duels/duels.dart';
import '../domain/ceremony_timeline.dart';
import '../domain/verdict.dart';
import '../tokens.dart';
import 'verdict_providers.dart';

class CeremonyPage extends ConsumerWidget {
  const CeremonyPage({
    super.key,
    required this.duelId,
    this.startDelay = CeremonyTokens.startDelay,
  });

  final String duelId;
  final Duration startDelay;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final verdicts = ref.watch(dayVerdictsProvider);
    return verdicts.when(
      loading: () => const Scaffold(
        backgroundColor: AreneColors.abyss,
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (error, stackTrace) => Scaffold(
        backgroundColor: AreneColors.abyss,
        body: Center(
          child: Text(
            'Impossible de charger cette cérémonie.',
            style: Theme.of(context).textTheme.bodyLarge
                ?.copyWith(color: AreneColors.error),
          ),
        ),
      ),
      data: (items) {
        final matches = items.where((item) => item.duel.id == duelId);
        if (matches.isEmpty) {
          return const Scaffold(
            backgroundColor: AreneColors.abyss,
            body: Center(child: Text('Ce verdict est introuvable.')),
          );
        }
        return _CeremonyExperience(
          verdict: matches.first,
          startDelay: startDelay,
        );
      },
    );
  }
}

class _CeremonyExperience extends StatefulWidget {
  const _CeremonyExperience({required this.verdict, required this.startDelay});

  final Verdict verdict;
  final Duration startDelay;

  @override
  State<_CeremonyExperience> createState() => _CeremonyExperienceState();
}

class _CeremonyExperienceState extends State<_CeremonyExperience>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: CeremonyTokens.fullDuration,
  )..addListener(_onAnimationTick);

  Timer? _startTimer;
  var _motionPreferenceLoaded = false;
  var _reducedMotion = false;
  var _reducedMotionOpacity = 0.0;
  var _holding = false;
  var _heldCamp = DuelCamp.a;
  var _heldForWinner = false;
  int? _lastLightSide;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_motionPreferenceLoaded) return;
    _motionPreferenceLoaded = true;
    _reducedMotion = MediaQuery.disableAnimationsOf(context);
    if (_reducedMotion) {
      _controller.value = 1;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _reducedMotionOpacity = 1);
      });
    } else {
      _startTimer = Timer(widget.startDelay, _controller.forward);
    }
  }

  @override
  void dispose() {
    _startTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onAnimationTick() {
    if (_reducedMotion) return;
    final frame = ceremonyTimeline(_elapsedMilliseconds, widget.verdict);
    final position = frame.lightPosition;
    if (frame.phase == CeremonyPhase.shadow && position != null) {
      final side = position < .5 ? 0 : 1;
      if (_lastLightSide != null && side != _lastLightSide) {
        unawaited(HapticFeedback.selectionClick());
      }
      _lastLightSide = side;
    } else {
      _lastLightSide = null;
    }
    if ((frame.phase == CeremonyPhase.boom ||
            frame.phase == CeremonyPhase.finish) &&
        _holding &&
        _heldCamp == widget.verdict.winnerCamp) {
      _heldForWinner = true;
    }
  }

  int get _elapsedMilliseconds => _reducedMotion
      ? CeremonyTokens.fullDuration.inMilliseconds
      : (_controller.value * CeremonyTokens.fullDuration.inMilliseconds)
            .round();

  void _hold(DuelCamp camp) {
    final frame = ceremonyTimeline(_elapsedMilliseconds, widget.verdict);
    if (_reducedMotion || frame.phase != CeremonyPhase.shadow) return;
    setState(() {
      _holding = true;
      _heldCamp = camp;
    });
  }

  void _release() {
    if (!_holding) return;
    setState(() => _holding = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AreneColors.abyss,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(AreneImages.fonds.ceremonie, fit: BoxFit.cover),
          ColoredBox(color: AreneColors.abyss.withValues(alpha: .52)),
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              final currentFrame = ceremonyTimeline(
                _elapsedMilliseconds,
                widget.verdict,
              );
              if (currentFrame.phase == CeremonyPhase.silence) {
                return const ColoredBox(color: AreneColors.abyss);
              }
              if (currentFrame.phase == CeremonyPhase.boom ||
                  currentFrame.phase == CeremonyPhase.finish) {
                return _buildResult(context, currentFrame);
              }
              return _buildNominees(context, currentFrame);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildNominees(BuildContext context, CeremonyFrame frame) {
    final inShadow = frame.phase == CeremonyPhase.shadow;
    final progress = frame.lightPosition;
    return SafeArea(
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AreneTokens.space16,
              AreneTokens.space24,
              AreneTokens.space16,
              AreneTokens.space16,
            ),
            child: Column(
              children: [
                Text(
                  'Le verdict, présenté par',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: AreneTokens.space8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AreneTokens.space24,
                    vertical: AreneTokens.space12,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: AreneColors.campB),
                    borderRadius: BorderRadius.circular(
                      AreneTokens.radiusSmall,
                    ),
                  ),
                  child: Text(
                    'VOTRE MARQUE',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: AreneColors.ivory,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
                const SizedBox(height: AreneTokens.space20),
                Expanded(
                  child: Row(
                    children: [
                      _nomineeCard(
                        widget.verdict.duel.campA,
                        inShadow,
                        progress,
                      ),
                      const SizedBox(width: AreneTokens.space8),
                      _nomineeCard(
                        widget.verdict.duel.campB,
                        inShadow,
                        progress,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AreneTokens.space12),
                if (inShadow) ...[
                  Text(
                    'Garde le doigt sur ton favori',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: AreneColors.ivory,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AreneTokens.space4),
                  Text(
                    'La lumière passe sur les finalistes.',
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: AreneColors.muted),
                  ),
                ] else ...[
                  Text(
                    'Le Jury du Peuple a choisi',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: AreneTokens.space8),
                  const _PeopleJury(),
                ],
                const Spacer(),
              ],
            ),
          ),
          if (inShadow && progress != null)
            Positioned.fill(
              child: IgnorePointer(
                child: Align(
                  alignment: Alignment(progress - .5, -.02),
                  child: Container(
                    width: 220,
                    height: 380,
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        colors: [
                          AreneColors.gold.withValues(alpha: .68),
                          AreneColors.gold.withValues(alpha: .32),
                          AreneColors.gold.withValues(alpha: 0),
                        ],
                        stops: const [0, .3, 1],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _nomineeCard(
    DuelCandidate candidate,
    bool inShadow,
    double? lightPosition,
  ) {
    final campColor = candidate.camp == DuelCamp.a
        ? AreneColors.campA
        : AreneColors.campB;
    final isLit =
        inShadow &&
        lightPosition != null &&
        (lightPosition < .5) == (candidate.camp == DuelCamp.a);
    return Expanded(
      child: Listener(
        key: ValueKey('candidate-${candidate.camp.name}'),
        behavior: HitTestBehavior.opaque,
        onPointerDown: (_) => _hold(candidate.camp),
        onPointerUp: (_) => _release(),
        onPointerCancel: (_) => _release(),
        child: AnimatedOpacity(
          duration: AreneTokens.motionFast,
          opacity: inShadow && !isLit ? .25 : 1,
          child: Container(
            padding: const EdgeInsets.all(AreneTokens.space8),
            decoration: BoxDecoration(
              color: AreneColors.surface.withValues(alpha: .86),
              border: Border.all(color: campColor, width: 1.4),
              borderRadius: BorderRadius.circular(AreneTokens.radiusCard),
              boxShadow: isLit
                  ? [
                      BoxShadow(
                        color: AreneColors.gold.withValues(alpha: .58),
                        blurRadius: AreneTokens.space20,
                        spreadRadius: AreneTokens.space2,
                      ),
                    ]
                  : null,
            ),
            child: Column(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(
                      AreneTokens.radiusSmall,
                    ),
                    child: DuelMedia(
                      initial: candidate.initial,
                      camp: candidate.camp,
                      height: 220,
                    ),
                  ),
                ),
                const SizedBox(height: AreneTokens.space8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Text(
                        candidate.name,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              color: AreneColors.ivory,
                              fontWeight: FontWeight.w700,
                            ),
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
                Text(
                  candidate.camp == DuelCamp.a ? 'Camp Orange' : 'Camp Bleu',
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(color: campColor),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildResult(BuildContext context, CeremonyFrame frame) {
    final winner = widget.verdict.winner;
    final campColor = winner.camp == DuelCamp.a
        ? AreneColors.campA
        : AreneColors.campB;
    final flash =
        frame.phase == CeremonyPhase.boom &&
        _elapsedMilliseconds -
                CeremonyTokens.nomineesDuration.inMilliseconds -
                CeremonyTokens.shadowDuration.inMilliseconds -
                CeremonyTokens.silenceDuration.inMilliseconds <
            180;
    return AnimatedOpacity(
      opacity: _reducedMotion ? _reducedMotionOpacity : 1,
      duration: _reducedMotion ? AreneTokens.motionFast : Duration.zero,
      child: SafeArea(
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(AreneTokens.space20),
              child: Column(
                children: [
                  const Spacer(),
                  Icon(Icons.bolt, size: 48, color: AreneColors.gold),
                  Text(
                    winner.name.toUpperCase(),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.displayMedium?.copyWith(
                      color: AreneColors.gold,
                      fontWeight: FontWeight.w900,
                      shadows: [
                        Shadow(
                          color: AreneColors.gold.withValues(alpha: .75),
                          blurRadius: AreneTokens.space12,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AreneTokens.space8),
                  Container(
                    height: 240,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      border: Border.all(color: campColor, width: 2),
                      borderRadius: BorderRadius.circular(
                        AreneTokens.radiusCard,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: DuelMedia(
                      initial: winner.initial,
                      camp: winner.camp,
                      height: 240,
                    ),
                  ),
                  const SizedBox(height: AreneTokens.space8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AreneTokens.space16,
                      vertical: AreneTokens.space8,
                    ),
                    decoration: BoxDecoration(
                      color: AreneColors.action,
                      borderRadius: BorderRadius.circular(
                        AreneTokens.radiusPill,
                      ),
                    ),
                    child: Text(
                      'Réaction en direct',
                      style: Theme.of(context).textTheme.labelLarge
                          ?.copyWith(color: AreneColors.ivory),
                    ),
                  ),
                  const SizedBox(height: AreneTokens.space16),
                  Text(
                    'Il a manqué ${widget.verdict.voteMargin} voix '
                    'à ${widget.verdict.loser.name}',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  if (_heldForWinner) ...[
                    const SizedBox(height: AreneTokens.space8),
                    Text(
                      'Tu y as cru jusqu’au bout · +40 flair',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleSmall
                          ?.copyWith(color: AreneColors.gold),
                    ),
                  ],
                  const Spacer(),
                  if (frame.phase == CeremonyPhase.finish ||
                      frame.phase == CeremonyPhase.boom)
                    NeonButton(
                      label: 'Continuer',
                      onPressed: () => context.go(
                        widget.verdict.viewerVotedForWinner
                            ? '/voix-decisive/${widget.verdict.duel.id}'
                            : '/verdict',
                      ),
                    ),
                ],
              ),
            ),
            Positioned.fill(
              child: IgnorePointer(
                child: RepaintBoundary(
                  child: CustomPaint(painter: _ConfettiPainter()),
                ),
              ),
            ),
            if (flash)
              Positioned.fill(
                child: IgnorePointer(
                  child: ColoredBox(
                    color: AreneColors.ivory.withValues(alpha: .72),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PeopleJury extends StatelessWidget {
  const _PeopleJury();

  static const _initials = ['A', 'K', 'M', 'S', 'T', 'Y', 'Z'];

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (final (index, initial) in _initials.indexed)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: CircleAvatar(
              radius: 16,
              backgroundColor: index.isEven
                  ? AreneColors.raised
                  : AreneColors.line,
              child: Text(
                initial,
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(color: AreneColors.ivory),
              ),
            ),
          ),
      ],
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(214);
    const colors = [AreneColors.gold, AreneColors.action, AreneColors.ivory];
    for (var index = 0; index < 120; index++) {
      final paint = Paint()..color = colors[index % colors.length];
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      final width = 2 + random.nextDouble() * 4;
      final height = 4 + random.nextDouble() * 7;
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(random.nextDouble() * math.pi);
      canvas.drawRect(
        Rect.fromCenter(center: Offset.zero, width: width, height: height),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) => false;
}
