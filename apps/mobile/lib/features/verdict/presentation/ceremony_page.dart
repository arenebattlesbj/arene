import '../../../core/design/arene_palette.dart';

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/arene_colors.dart';
import '../../../core/design/arene_images.dart';
import '../../../core/design/arene_text.dart';
import '../../../core/design/tokens.dart';
import '../../../core/widgets/neon_button.dart';
import '../../duels/duels.dart';
import '../domain/ceremony_timeline.dart';
import '../domain/official_verdict.dart';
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
    final officialVerdict = ref.watch(officialDuelVerdictProvider(duelId));
    return officialVerdict.when(
      loading: () => const Scaffold(
        backgroundColor: AreneColors.abyss,
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (error, stackTrace) => Scaffold(
        backgroundColor: AreneColors.abyss,
        body: Center(
          child: _VerdictStatusMessage(
            message: 'Une erreur est survenue. Réessaie.',
            onRetry: () => ref.invalidate(officialDuelVerdictProvider(duelId)),
          ),
        ),
      ),
      data: (verdict) {
        if (verdict.status == OfficialVerdictStatus.sealed) {
          return _SealedVerdictPage(
            verdict: verdict,
            onRefresh: () =>
                ref.invalidate(officialDuelVerdictProvider(duelId)),
          );
        }
        if (verdict.winnerId == null) {
          return _TiedVerdictPage(
            verdict: verdict,
            onRefresh: () =>
                ref.invalidate(officialDuelVerdictProvider(duelId)),
          );
        }
        final displayVerdict = displayVerdictFromOfficial(verdict);
        if (displayVerdict == null) {
          return Scaffold(
            backgroundColor: AreneColors.abyss,
            body: _VerdictStatusMessage(
              message:
                  'Le résultat n’est pas encore prêt. Reviens dans un instant.',
              onRetry: () =>
                  ref.invalidate(officialDuelVerdictProvider(duelId)),
            ),
          );
        }
        return _CeremonyExperience(
          verdict: displayVerdict,
          startDelay: startDelay,
        );
      },
    );
  }
}

class _SealedVerdictPage extends StatelessWidget {
  const _SealedVerdictPage({required this.verdict, required this.onRefresh});

  final OfficialVerdict verdict;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AreneColors.abyss,
    appBar: AppBar(
      backgroundColor: AreneColors.abyss,
      title: const Text('Cérémonie du verdict'),
      actions: [
        IconButton(
          tooltip: 'Actualiser',
          onPressed: onRefresh,
          icon: const Icon(Icons.refresh),
        ),
      ],
    ),
    body: Center(
      child: Padding(
        padding: const EdgeInsets.all(AreneTokens.space24),
        child: Text(
          'Le verdict est scellé. Le résultat reste caché jusqu’à '
          '${_formatTime(verdict.revealAt)}.',
          textAlign: TextAlign.center,
          style: AreneText.titleMedium.copyWith(color: AreneColors.ivory),
        ),
      ),
    ),
  );
}

class _TiedVerdictPage extends StatelessWidget {
  const _TiedVerdictPage({required this.verdict, required this.onRefresh});

  final OfficialVerdict verdict;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final votesA = verdict.votesA;
    final votesB = verdict.votesB;
    if (votesA == null || votesB == null) {
      return Scaffold(
        backgroundColor: AreneColors.abyss,
        body: _VerdictStatusMessage(
          message:
              'Le résultat n’est pas encore prêt. Reviens dans un instant.',
          onRetry: onRefresh,
        ),
      );
    }
    return Scaffold(
      backgroundColor: AreneColors.abyss,
      appBar: AppBar(
        backgroundColor: AreneColors.abyss,
        title: const Text('Cérémonie du verdict'),
        actions: [
          IconButton(
            tooltip: 'Actualiser',
            onPressed: onRefresh,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AreneTokens.space24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Le verdict officiel confirme une égalité.',
                textAlign: TextAlign.center,
                style: AreneText.titleMedium.copyWith(color: AreneColors.ivory),
              ),
              const SizedBox(height: AreneTokens.space12),
              Text(
                'Camp A : $votesA voix · Camp B : $votesB voix',
                textAlign: TextAlign.center,
                style: AreneText.bodyMedium.copyWith(
                  color: context.palette.secondaryText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _VerdictStatusMessage extends StatelessWidget {
  const _VerdictStatusMessage({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        message,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodyLarge
            ?.copyWith(color: AreneColors.error),
      ),
      const SizedBox(height: AreneTokens.space12),
      TextButton(onPressed: onRetry, child: const Text('Réessayer')),
    ],
  );
}

String _formatTime(DateTime value) =>
    '${value.hour.toString().padLeft(2, '0')} h '
    '${value.minute.toString().padLeft(2, '0')}';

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
  Offset? _fingerPosition;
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
  }

  int get _elapsedMilliseconds => _reducedMotion
      ? CeremonyTokens.fullDuration.inMilliseconds
      : (_controller.value * CeremonyTokens.fullDuration.inMilliseconds)
            .round();

  void _hold(DuelCamp camp, Offset position) {
    final frame = ceremonyTimeline(_elapsedMilliseconds, widget.verdict);
    if (_reducedMotion ||
        frame.phase == CeremonyPhase.silence ||
        frame.phase == CeremonyPhase.boom ||
        frame.phase == CeremonyPhase.finish) {
      return;
    }
    setState(() {
      _holding = true;
      _heldCamp = camp;
      _fingerPosition = position;
    });
  }

  void _moveFinger(DuelCamp camp, Offset position) {
    if (!_holding || _heldCamp != camp) return;
    setState(() => _fingerPosition = position);
  }

  void _release() {
    if (!_holding) return;
    setState(() {
      _holding = false;
      _fingerPosition = null;
    });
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
    if (frame.phase == CeremonyPhase.shadow) {
      return _buildShadow(frame);
    }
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
                Row(
                  children: [
                    IconButton(
                      tooltip: 'Retour',
                      onPressed: () => context.pop(),
                      icon: const Icon(Icons.arrow_back),
                    ),
                    Text('La cérémonie', style: AreneText.titleLarge),
                  ],
                ),
                const SizedBox(height: AreneTokens.space8),
                Text(
                  'Résultat officiel',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: AreneTokens.space20),
                SizedBox(
                  height: MediaQuery.sizeOf(context).height * .5,
                  child: Row(
                    children: [
                      _nomineeCard(widget.verdict.duel.campA),
                      const SizedBox(width: AreneTokens.space8),
                      _nomineeCard(widget.verdict.duel.campB),
                    ],
                  ),
                ),
                const SizedBox(height: AreneTokens.space12),
                Text(
                  'Les noms et les médias des candidats ne sont pas fournis '
                  'par la route actuelle.',
                  textAlign: TextAlign.center,
                  style: AreneText.bodyMedium.copyWith(
                    color: context.palette.secondaryText,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShadow(CeremonyFrame frame) {
    final position = frame.lightPosition ?? .5;
    return Stack(
      fit: StackFit.expand,
      children: [
        ColoredBox(
          color: AreneColors.abyss,
          child: Row(
            children: [
              _shadowCandidate(widget.verdict.duel.campA),
              _shadowCandidate(widget.verdict.duel.campB),
            ],
          ),
        ),
        IgnorePointer(child: CustomPaint(painter: _GoldBeamPainter(position))),
        IgnorePointer(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AreneTokens.space16,
              ),
              child: Text(
                'Garde le doigt sur ton favori',
                textAlign: TextAlign.center,
                style: AreneText.momentInstruction.copyWith(
                  color: AreneColors.ivory,
                  shadows: [
                    Shadow(
                      color: AreneColors.abyss.withValues(alpha: .9),
                      blurRadius: AreneTokens.space12,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _shadowCandidate(DuelCandidate candidate) {
    final campColor = candidate.camp == DuelCamp.a
        ? AreneColors.campA
        : AreneColors.campB;
    final isHeld = _holding && _heldCamp == candidate.camp;
    final fingerPosition = isHeld ? _fingerPosition : null;
    final pulse = .8 + (math.sin(_elapsedMilliseconds / 240) + 1) * .18;
    return Expanded(
      child: Listener(
        key: ValueKey('candidate-${candidate.camp.name}'),
        behavior: HitTestBehavior.opaque,
        onPointerDown: (event) => _hold(candidate.camp, event.localPosition),
        onPointerMove: (event) =>
            _moveFinger(candidate.camp, event.localPosition),
        onPointerUp: (_) => _release(),
        onPointerCancel: (_) => _release(),
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColorFiltered(
              colorFilter: const ColorFilter.matrix([
                .06,
                0,
                0,
                0,
                0,
                0,
                .06,
                0,
                0,
                0,
                0,
                0,
                .06,
                0,
                0,
                0,
                0,
                0,
                1,
                0,
              ]),
              child: DuelMedia(
                initial: candidate.initial,
                camp: candidate.camp,
                expand: true,
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: candidate.camp == DuelCamp.a
                      ? Alignment.centerLeft
                      : Alignment.centerRight,
                  end: candidate.camp == DuelCamp.a
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  colors: [
                    campColor.withValues(alpha: .18),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(
                  painter: _NomineeSilhouettePainter(
                    campColor: campColor,
                    facesCenter: candidate.camp == DuelCamp.a,
                  ),
                ),
              ),
            ),
            if (fingerPosition != null)
              Positioned(
                left: fingerPosition.dx - 28,
                top: fingerPosition.dy - 28,
                child: IgnorePointer(
                  child: Transform.scale(
                    scale: pulse,
                    child: Container(
                      key: const ValueKey('ceremony-finger-light'),
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            AreneColors.gold.withValues(alpha: .9),
                            AreneColors.gold.withValues(alpha: .4),
                            AreneColors.gold.withValues(alpha: 0),
                          ],
                          stops: const [0, .24, 1],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AreneColors.gold.withValues(alpha: .75),
                            blurRadius: AreneTokens.space20,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _nomineeCard(DuelCandidate candidate) {
    final campColor = candidate.camp == DuelCamp.a
        ? AreneColors.campA
        : AreneColors.campB;
    return Expanded(
      child: Container(
        decoration: BoxDecoration(
          color: context.palette.card.withValues(alpha: .86),
          border: Border.all(color: campColor, width: 1.4),
          borderRadius: BorderRadius.circular(AreneTokens.radiusCard),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            DuelMedia(
              initial: candidate.initial,
              camp: candidate.camp,
              expand: true,
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, AreneColors.abyss],
                  stops: [.35, 1],
                ),
              ),
            ),
            Positioned(
              left: AreneTokens.space8,
              right: AreneTokens.space8,
              bottom: AreneTokens.space8,
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Text(
                          candidate.name,
                          overflow: TextOverflow.ellipsis,
                          style: AreneText.labelLarge.copyWith(
                            color: AreneColors.ivory,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Text(
                    candidate.camp == DuelCamp.a ? 'Camp Orange' : 'Camp Bleu',
                    style: AreneText.labelMedium.copyWith(color: campColor),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResult(BuildContext context, CeremonyFrame frame) {
    final winner = widget.verdict.winner;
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
      child: Stack(
        fit: StackFit.expand,
        children: [
          DuelMedia(initial: winner.initial, camp: winner.camp, expand: true),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AreneColors.abyss.withValues(alpha: .14),
                  Colors.transparent,
                  AreneColors.abyss.withValues(alpha: .94),
                ],
                stops: [0, .45, 1],
              ),
            ),
          ),
          Align(
            alignment: const Alignment(0, .28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.bolt, size: 64, color: AreneColors.gold),
                Text(
                  winner.name.toUpperCase(),
                  textAlign: TextAlign.center,
                  style: AreneText.momentWinner.copyWith(
                    color: AreneColors.gold,
                    shadows: [
                      Shadow(
                        color: AreneColors.gold.withValues(alpha: .85),
                        blurRadius: AreneTokens.space20,
                      ),
                      Shadow(
                        color: AreneColors.gold.withValues(alpha: .55),
                        blurRadius: AreneTokens.space12,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AreneTokens.space16),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AreneTokens.space16,
                    vertical: AreneTokens.space8,
                  ),
                  decoration: BoxDecoration(
                    color: AreneColors.action,
                    borderRadius: BorderRadius.circular(AreneTokens.radiusPill),
                  ),
                  child: Text(
                    'Verdict officiel',
                    style: AreneText.labelLarge.copyWith(
                      color: AreneColors.ivory,
                    ),
                  ),
                ),
                const SizedBox(height: AreneTokens.space16),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AreneTokens.space24,
                  ),
                  child: Text(
                    'Il a manqué ${widget.verdict.voteMargin} voix '
                    'à ${widget.verdict.loser.name}',
                    textAlign: TextAlign.center,
                    style: AreneText.resultMargin,
                  ),
                ),
                const SizedBox(height: AreneTokens.space8),
                const _CurrentFlair(),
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
          if (frame.phase == CeremonyPhase.finish ||
              frame.phase == CeremonyPhase.boom)
            Positioned(
              left: AreneTokens.space20,
              right: AreneTokens.space20,
              bottom: AreneTokens.space16,
              child: SafeArea(
                top: false,
                child: NeonButton(
                  label: 'Continuer',
                  onPressed: () => context.go('/verdict'),
                ),
              ),
            ),
          if (flash)
            IgnorePointer(
              child: ColoredBox(
                color: AreneColors.ivory.withValues(alpha: .72),
              ),
            ),
        ],
      ),
    );
  }
}

class _CurrentFlair extends ConsumerWidget {
  const _CurrentFlair();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final flair = ref.watch(currentFlairProvider);
    return flair.when(
      loading: () => const CircularProgressIndicator(),
      error: (error, stackTrace) => Text(
        'Une erreur est survenue. Réessaie.',
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.labelMedium
            ?.copyWith(color: AreneColors.error),
      ),
      data: (value) => Text(
        'Ton flair actuel · $value',
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.titleSmall
            ?.copyWith(color: AreneColors.gold),
      ),
    );
  }
}

class _GoldBeamPainter extends CustomPainter {
  const _GoldBeamPainter(this.position);

  final double position;

  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width * (.25 + position * .5);
    final haze = Paint()
      ..shader = RadialGradient(
        center: Alignment((centerX / size.width) * 2 - 1, -1),
        radius: 1.15,
        colors: [
          AreneColors.gold.withValues(alpha: .24),
          AreneColors.gold.withValues(alpha: .08),
          Colors.transparent,
        ],
        stops: const [0, .35, 1],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, haze);

    final beam = Path()
      ..moveTo(centerX - 10, 0)
      ..lineTo(centerX + 10, 0)
      ..cubicTo(
        centerX + size.width * .08,
        size.height * .28,
        centerX + size.width * .22,
        size.height * .7,
        centerX + size.width * .34,
        size.height,
      )
      ..lineTo(centerX - size.width * .34, size.height)
      ..cubicTo(
        centerX - size.width * .22,
        size.height * .7,
        centerX - size.width * .08,
        size.height * .28,
        centerX - 10,
        0,
      )
      ..close();
    final beamPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          AreneColors.gold.withValues(alpha: .72),
          AreneColors.gold.withValues(alpha: .38),
          AreneColors.gold.withValues(alpha: .04),
        ],
        stops: const [0, .24, 1],
      ).createShader(Offset.zero & size)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14);
    canvas.drawPath(beam, beamPaint);
    final lamp = Paint()
      ..color = AreneColors.gold.withValues(alpha: .72)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
    canvas.drawCircle(Offset(centerX, 2), 12, lamp);
  }

  @override
  bool shouldRepaint(covariant _GoldBeamPainter oldDelegate) =>
      oldDelegate.position != position;
}

class _NomineeSilhouettePainter extends CustomPainter {
  const _NomineeSilhouettePainter({
    required this.campColor,
    required this.facesCenter,
  });

  final Color campColor;
  final bool facesCenter;

  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width * (facesCenter ? .62 : .38);
    final headCenter = Offset(centerX, size.height * .32);
    final headRadius = size.width * .2;
    final silhouette = Paint()..color = AreneColors.abyss;
    final rim = Paint()
      ..color = campColor.withValues(alpha: .54)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);

    final head = Rect.fromCenter(
      center: headCenter,
      width: headRadius * 1.75,
      height: headRadius * 2.15,
    );
    canvas.drawOval(head, silhouette);
    canvas.drawOval(head, rim);

    final neckTop = headCenter.dy + headRadius * .72;
    final shoulders = Path()
      ..moveTo(centerX - headRadius * 2.35, size.height)
      ..lineTo(centerX - headRadius * 1.75, neckTop + headRadius * 1.3)
      ..cubicTo(
        centerX - headRadius * 1.15,
        neckTop + headRadius * .2,
        centerX - headRadius * .55,
        neckTop,
        centerX,
        neckTop,
      )
      ..cubicTo(
        centerX + headRadius * .55,
        neckTop,
        centerX + headRadius * 1.15,
        neckTop + headRadius * .2,
        centerX + headRadius * 1.75,
        neckTop + headRadius * 1.3,
      )
      ..lineTo(centerX + headRadius * 2.35, size.height)
      ..close();
    canvas.drawPath(shoulders, silhouette);
    canvas.drawPath(shoulders, rim);
  }

  @override
  bool shouldRepaint(covariant _NomineeSilhouettePainter oldDelegate) =>
      oldDelegate.campColor != campColor ||
      oldDelegate.facesCenter != facesCenter;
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
