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
import '../../../core/design/camp_palette.dart';
import '../../../core/design/tokens.dart';
import '../../../core/widgets/neon_button.dart';
import '../../duels/duels.dart';
import '../../duels/domain/duel.dart';
import '../data/verdict_repository.dart';
import '../domain/ceremony_timeline.dart';
import '../domain/official_verdict.dart';
import '../domain/verdict.dart';
import '../tokens.dart';
import 'verdict_providers.dart';

class CeremonyPage extends ConsumerWidget {
  const CeremonyPage({super.key, required this.duelId, this.startDelay});

  final String duelId;
  final Duration? startDelay;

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
        final duel = verdict.duel;
        if (duel == null) {
          return Scaffold(
            backgroundColor: AreneColors.abyss,
            body: _VerdictStatusMessage(
              message:
                  'Les candidats de cette cérémonie ne sont pas disponibles.',
              onRetry: () =>
                  ref.invalidate(officialDuelVerdictProvider(duelId)),
            ),
          );
        }
        final displayVerdict = displayVerdictFromOfficial(verdict);
        if (verdict.status == OfficialVerdictStatus.revealed &&
            verdict.winnerId == null) {
          return _TiedVerdictPage(
            verdict: verdict,
            onRefresh: () =>
                ref.invalidate(officialDuelVerdictProvider(duelId)),
          );
        }
        if (verdict.status == OfficialVerdictStatus.revealed &&
            displayVerdict == null) {
          return Scaffold(
            backgroundColor: AreneColors.abyss,
            body: _VerdictStatusMessage(
              message: 'Le résultat de cette cérémonie est invalide.',
              onRetry: () =>
                  ref.invalidate(officialDuelVerdictProvider(duelId)),
            ),
          );
        }
        return _CeremonyExperience(
          official: verdict,
          verdict: displayVerdict,
          startDelay: startDelay,
        );
      },
    );
  }
}

class _TiedVerdictPage extends StatelessWidget {
  const _TiedVerdictPage({required this.verdict, required this.onRefresh});

  final OfficialVerdict verdict;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final duel = verdict.duel!;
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
    final campAColor = CampPalette.colorFor(
      duel.campA.campColorId,
      fallback: AreneColors.campA,
    );
    final campBColor = CampPalette.colorFor(
      duel.campB.campColorId,
      fallback: AreneColors.campB,
    );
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
              Column(
                children: [
                  Text(
                    '${duel.campA.name} · ${duel.campA.campName ?? 'Camp'}',
                    textAlign: TextAlign.center,
                    style: AreneText.labelLarge.copyWith(color: campAColor),
                  ),
                  Text(
                    '$votesA voix',
                    textAlign: TextAlign.center,
                    style: AreneText.bodyMedium.copyWith(
                      color: context.palette.secondaryText,
                    ),
                  ),
                  const SizedBox(height: AreneTokens.space8),
                  Text(
                    '${duel.campB.name} · ${duel.campB.campName ?? 'Camp'}',
                    textAlign: TextAlign.center,
                    style: AreneText.labelLarge.copyWith(color: campBColor),
                  ),
                  Text(
                    '$votesB voix',
                    textAlign: TextAlign.center,
                    style: AreneText.bodyMedium.copyWith(
                      color: context.palette.secondaryText,
                    ),
                  ),
                ],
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

class _CeremonyExperience extends ConsumerStatefulWidget {
  const _CeremonyExperience({
    required this.official,
    required this.verdict,
    required this.startDelay,
  });

  final OfficialVerdict official;
  final Verdict? verdict;
  final Duration? startDelay;

  @override
  ConsumerState<_CeremonyExperience> createState() =>
      _CeremonyExperienceState();
}

class _CeremonyExperienceState extends ConsumerState<_CeremonyExperience>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: CeremonyTokens.fullDuration,
  )..addListener(_onAnimationTick);

  Timer? _startTimer;
  Timer? _fallbackTimer;
  StreamSubscription<OfficialVerdict>? _revealSubscription;
  late OfficialVerdict _official;
  Verdict? _verdict;
  String? _connectionMessage;
  var _fallbackInProgress = false;
  var _continuing = false;
  var _motionPreferenceLoaded = false;
  var _reducedMotion = false;
  var _reducedMotionOpacity = 0.0;
  var _holding = false;
  var _heldCamp = DuelCamp.a;
  int? _holdingPointer;
  Offset? _fingerPosition;
  int? _lastLightSide;
  int? _lastHapticElapsedMilliseconds;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_motionPreferenceLoaded) return;
    _motionPreferenceLoaded = true;
    _official = widget.official;
    _verdict = widget.verdict;
    _reducedMotion = MediaQuery.disableAnimationsOf(context);
    if (_reducedMotion) {
      _controller.value = 1;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _reducedMotionOpacity = 1);
      });
    } else {
      _startTimer = Timer(_animationStartDelay, _controller.forward);
    }
    if (_official.status == OfficialVerdictStatus.sealed) {
      _watchReveal();
      _scheduleFallback(_official.revealAt.difference(_readClock()));
    }
  }

  DateTime _readClock() => ref.read(verdictClockProvider)();

  Duration get _animationStartDelay {
    final requestedDelay = widget.startDelay;
    if (requestedDelay != null) return requestedDelay;
    if (_official.status != OfficialVerdictStatus.sealed) {
      return CeremonyTokens.startDelay;
    }
    final revealLead =
        CeremonyTokens.nomineesDuration +
        CeremonyTokens.shadowDuration +
        CeremonyTokens.silenceDuration;
    final delay = _official.revealAt
        .subtract(revealLead)
        .difference(_readClock());
    return delay.isNegative ? Duration.zero : delay;
  }

  void _watchReveal() {
    _revealSubscription = ref
        .read(verdictRepositoryProvider)
        .watchDuelReveal(widget.official.sourceId)
        .listen(
          _acceptRealtimeReveal,
          onError: (Object error, StackTrace stackTrace) {
            if (!mounted) return;
            setState(() {
              _connectionMessage =
                  'Connexion interrompue. Le verdict sera vérifié.';
            });
          },
        );
  }

  void _acceptRealtimeReveal(OfficialVerdict revealed) {
    if (!mounted) return;
    final duel = _official.duel;
    if (duel == null ||
        revealed.status != OfficialVerdictStatus.revealed ||
        revealed.candidateAId != duel.campA.id ||
        revealed.candidateBId != duel.campB.id) {
      setState(() {
        _connectionMessage =
            'Le verdict reçu ne correspond pas à cette cérémonie.';
      });
      return;
    }
    _acceptOfficialVerdict(revealed.withDuel(duel));
    unawaited(_refreshFromServer());
  }

  void _acceptOfficialVerdict(OfficialVerdict revealed) {
    final displayVerdict = displayVerdictFromOfficial(revealed);
    if (displayVerdict == null) {
      setState(() {
        _connectionMessage = 'Le résultat reçu est incomplet.';
      });
      return;
    }
    final revealElapsed =
        CeremonyTokens.nomineesDuration +
        CeremonyTokens.shadowDuration +
        CeremonyTokens.silenceDuration;
    final boomValue =
        revealElapsed.inMilliseconds /
        CeremonyTokens.fullDuration.inMilliseconds;
    if (!_reducedMotion && _controller.value < boomValue) {
      _controller.value = boomValue;
    }
    _fallbackTimer?.cancel();
    setState(() {
      _official = revealed;
      _verdict = displayVerdict;
      _connectionMessage = null;
    });
  }

  Future<void> _continueToNext() async {
    if (_continuing) return;
    var official = _official;
    if (official.isDecisiveVoter == null) {
      setState(() {
        _continuing = true;
        _connectionMessage = null;
      });
      try {
        official = await ref
            .read(verdictRepositoryProvider)
            .fetchDuelVerdict(widget.official.sourceId);
        final duel = official.duel ?? _official.duel;
        if (official.status != OfficialVerdictStatus.revealed ||
            official.isDecisiveVoter == null ||
            duel == null ||
            official.candidateAId != duel.campA.id ||
            official.candidateBId != duel.campB.id) {
          throw const VerdictRepositoryException(
            'La suite du verdict n’est pas encore confirmée.',
          );
        }
        official = official.withDuel(duel);
        _acceptOfficialVerdict(official);
      } on Exception {
        if (mounted) {
          setState(() {
            _connectionMessage =
                'Impossible de confirmer la suite du verdict. Réessaie.';
          });
        }
        return;
      } finally {
        if (mounted) setState(() => _continuing = false);
      }
    }
    if (!mounted) return;
    context.go(
      official.isDecisiveVoter == true
          ? '/voix-decisive/${widget.official.sourceId}'
          : '/verdict',
    );
  }

  void _scheduleFallback(Duration delay) {
    _fallbackTimer?.cancel();
    _fallbackTimer = Timer(
      delay.isNegative ? Duration.zero : delay,
      () => unawaited(_refreshFromServer()),
    );
  }

  Future<void> _refreshFromServer() async {
    if (_fallbackInProgress || !mounted) return;
    _fallbackInProgress = true;
    try {
      final latest = await ref
          .read(verdictRepositoryProvider)
          .fetchDuelVerdict(widget.official.sourceId);
      if (!mounted) return;
      if (latest.status == OfficialVerdictStatus.revealed) {
        final initialDuel = _official.duel;
        if (latest.duel == null && initialDuel == null) {
          throw const VerdictRepositoryException(
            'Les candidats du verdict sont indisponibles.',
          );
        }
        final enriched = latest.duel == null
            ? latest.withDuel(initialDuel!)
            : latest;
        if (enriched.candidateAId != enriched.duel!.campA.id ||
            enriched.candidateBId != enriched.duel!.campB.id) {
          throw const VerdictRepositoryException(
            'Le verdict reçu ne correspond pas aux candidats.',
          );
        }
        _acceptOfficialVerdict(enriched);
      } else {
        _scheduleFallback(const Duration(seconds: 1));
      }
    } on Exception {
      if (!mounted) return;
      setState(() {
        _connectionMessage = 'Connexion interrompue. Le verdict sera vérifié.';
      });
      _scheduleFallback(const Duration(seconds: 2));
    } finally {
      _fallbackInProgress = false;
    }
  }

  @override
  void dispose() {
    _startTimer?.cancel();
    _fallbackTimer?.cancel();
    unawaited(_revealSubscription?.cancel());
    _controller.dispose();
    super.dispose();
  }

  void _onAnimationTick() {
    if (_reducedMotion) return;
    final frame = ceremonyTimeline(_elapsedMilliseconds, _verdict);
    final position = frame.lightPosition;
    if (frame.phase == CeremonyPhase.shadow && position != null) {
      final side = position < .5 ? 0 : 1;
      if (_lastLightSide != null && side != _lastLightSide) {
        _lastHapticElapsedMilliseconds = _elapsedMilliseconds;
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

  void _holdAt(Offset position, int pointer) {
    final frame = ceremonyTimeline(_elapsedMilliseconds, _verdict);
    if (_reducedMotion || frame.phase != CeremonyPhase.shadow) {
      return;
    }
    final camp = position.dx < MediaQuery.sizeOf(context).width / 2
        ? DuelCamp.a
        : DuelCamp.b;
    setState(() {
      _holding = true;
      _heldCamp = camp;
      _holdingPointer = pointer;
      _fingerPosition = position;
    });
  }

  void _moveFinger(Offset position, int pointer) {
    if (!_holding || _holdingPointer != pointer) return;
    setState(() => _fingerPosition = position);
  }

  void _release(int pointer) {
    if (!_holding || _holdingPointer != pointer) return;
    setState(() {
      _holding = false;
      _holdingPointer = null;
      _fingerPosition = null;
      _lastHapticElapsedMilliseconds = null;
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
          Positioned.fill(
            child: Listener(
              behavior: HitTestBehavior.translucent,
              onPointerDown: (event) =>
                  _holdAt(event.localPosition, event.pointer),
              onPointerMove: (event) =>
                  _moveFinger(event.localPosition, event.pointer),
              onPointerUp: (event) => _release(event.pointer),
              onPointerCancel: (event) => _release(event.pointer),
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  final currentFrame = ceremonyTimeline(
                    _elapsedMilliseconds,
                    _verdict,
                  );
                  if (currentFrame.phase == CeremonyPhase.silence ||
                      ((currentFrame.phase == CeremonyPhase.boom ||
                              currentFrame.phase == CeremonyPhase.finish) &&
                          _verdict == null)) {
                    return _buildWaitingForReveal(currentFrame);
                  }
                  if (currentFrame.phase == CeremonyPhase.boom ||
                      currentFrame.phase == CeremonyPhase.finish) {
                    return _buildResult(context, currentFrame);
                  }
                  return _buildNominees(context, currentFrame);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNominees(BuildContext context, CeremonyFrame frame) {
    final duel = _official.duel!;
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
                  duel.question,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: AreneTokens.space20),
                SizedBox(
                  height: MediaQuery.sizeOf(context).height * .5,
                  child: Row(
                    children: [
                      _nomineeCard(duel.campA),
                      const SizedBox(width: AreneTokens.space8),
                      _nomineeCard(duel.campB),
                    ],
                  ),
                ),
                const SizedBox(height: AreneTokens.space12),
                Text(
                  'Le verdict officiel tombe à ${duel.verdictTime}.',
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
    final duel = _official.duel!;
    final position = frame.lightPosition ?? .5;
    return Stack(
      fit: StackFit.expand,
      children: [
        ColoredBox(
          color: AreneColors.abyss,
          child: Row(
            children: [
              _shadowCandidate(duel.campA),
              _shadowCandidate(duel.campB),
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
    final campColor = CampPalette.colorFor(
      candidate.campColorId,
      fallback: candidate.camp == DuelCamp.a
          ? AreneColors.campA
          : AreneColors.campB,
    );
    final isHeld = _holding && _heldCamp == candidate.camp;
    final fingerPosition = isHeld ? _positionInCamp(candidate.camp) : null;
    return Expanded(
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
            child: _candidateMedia(candidate, campColor),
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
                colors: [campColor.withValues(alpha: .18), Colors.transparent],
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
            _buildFingerHalo(
              position: fingerPosition,
              color: campColor,
              pulseScale: _haloPulseScale,
              key: const ValueKey('ceremony-finger-halo'),
            ),
        ],
      ),
    );
  }

  Offset? _positionInCamp(DuelCamp camp) {
    final position = _fingerPosition;
    if (position == null) return null;
    if (camp == DuelCamp.b) {
      return position.translate(-MediaQuery.sizeOf(context).width / 2, 0);
    }
    return position;
  }

  double get _haloPulseScale {
    final pulseAt = _lastHapticElapsedMilliseconds;
    if (pulseAt == null) return 1;
    const pulseDuration = 420;
    final progress = ((_elapsedMilliseconds - pulseAt) / pulseDuration).clamp(
      0.0,
      1.0,
    );
    return 1 + .2 * math.sin(progress * math.pi);
  }

  Widget _buildFingerHalo({
    required Offset position,
    required Color color,
    required double pulseScale,
    required Key key,
  }) => Positioned(
    left: position.dx - 48,
    top: position.dy - 48,
    child: IgnorePointer(
      child: AnimatedScale(
        key: key,
        scale: pulseScale,
        duration: const Duration(milliseconds: 90),
        curve: Curves.easeOut,
        child: Container(
          width: 96,
          height: 96,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                color.withValues(alpha: .48),
                color.withValues(alpha: .24),
                color.withValues(alpha: 0),
              ],
              stops: const [0, .38, 1],
            ),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: .36),
                blurRadius: AreneTokens.space24,
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _nomineeCard(DuelCandidate candidate) {
    final campColor = CampPalette.colorFor(
      candidate.campColorId,
      fallback: candidate.camp == DuelCamp.a
          ? AreneColors.campA
          : AreneColors.campB,
    );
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
            _candidateMedia(candidate, campColor),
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
                    candidate.campName ?? 'Camp',
                    style: AreneText.labelMedium.copyWith(
                      color: campColor,
                      fontWeight: FontWeight.w700,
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

  Widget _buildResult(BuildContext context, CeremonyFrame frame) {
    final verdict = _verdict!;
    final winner = verdict.winner;
    final winnerColor = CampPalette.colorFor(
      winner.campColorId,
      fallback: winner.camp == DuelCamp.a
          ? AreneColors.campA
          : AreneColors.campB,
    );
    final isHeldFavorite = _holding && _fingerPosition != null;
    final favoriteWon = isHeldFavorite && _heldCamp == winner.camp;
    final heldCandidate = _heldCamp == DuelCamp.a
        ? _official.duel!.campA
        : _official.duel!.campB;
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
          _candidateMedia(winner, winnerColor),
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
          if (isHeldFavorite)
            _buildRevealHalo(
              color: favoriteWon
                  ? AreneColors.gold
                  : CampPalette.colorFor(
                      heldCandidate.campColorId,
                      fallback: _heldCamp == DuelCamp.a
                          ? AreneColors.campA
                          : AreneColors.campB,
                    ),
              fades: !favoriteWon,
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
                const SizedBox(height: AreneTokens.space8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AreneTokens.space16,
                    vertical: AreneTokens.space8,
                  ),
                  decoration: BoxDecoration(
                    color: winnerColor,
                    borderRadius: BorderRadius.circular(AreneTokens.radiusPill),
                  ),
                  child: Text(
                    winner.campName ?? 'Camp',
                    style: AreneText.labelLarge.copyWith(
                      color: AreneColors.abyss,
                      fontWeight: FontWeight.w700,
                    ),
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
                    'Il a manqué ${verdict.voteMargin} voix '
                    'à ${verdict.loser.name}',
                    textAlign: TextAlign.center,
                    style: AreneText.resultMargin,
                  ),
                ),
                if (isHeldFavorite && !favoriteWon) ...[
                  const SizedBox(height: AreneTokens.space12),
                  Text(
                    'Merci d’avoir fait vibrer l’arène',
                    textAlign: TextAlign.center,
                    style: AreneText.bodyMedium.copyWith(
                      color: AreneColors.ivory,
                    ),
                  ),
                ],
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
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_connectionMessage != null)
                      Padding(
                        padding: const EdgeInsets.only(
                          bottom: AreneTokens.space8,
                        ),
                        child: Text(
                          _connectionMessage!,
                          textAlign: TextAlign.center,
                          style: AreneText.labelMedium.copyWith(
                            color: AreneColors.ivory,
                          ),
                        ),
                      ),
                    NeonButton(
                      label: _continuing ? 'Vérification…' : 'Continuer',
                      onPressed: _continuing
                          ? null
                          : () => unawaited(_continueToNext()),
                    ),
                  ],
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

  Widget _buildRevealHalo({required Color color, required bool fades}) {
    final position = _fingerPosition!;
    final revealStart =
        CeremonyTokens.nomineesDuration.inMilliseconds +
        CeremonyTokens.shadowDuration.inMilliseconds +
        CeremonyTokens.silenceDuration.inMilliseconds;
    final progress =
        ((_elapsedMilliseconds - revealStart) / (fades ? 1000 : 850)).clamp(
          0.0,
          1.0,
        );
    final opacity = 1 - progress;
    final scale = fades ? 1 + .6 * progress : .8 + 2.8 * progress;
    return Positioned(
      left: position.dx - 64,
      top: position.dy - 64,
      child: IgnorePointer(
        child: Opacity(
          opacity: opacity,
          child: Transform.scale(
            scale: scale,
            child: Container(
              key: ValueKey(
                fades
                    ? 'ceremony-finger-halo-fade'
                    : 'ceremony-finger-halo-burst',
              ),
              width: 128,
              height: 128,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    color.withValues(alpha: .72),
                    color.withValues(alpha: .32),
                    color.withValues(alpha: 0),
                  ],
                  stops: const [0, .35, 1],
                ),
                boxShadow: [
                  BoxShadow(
                    color: color.withValues(alpha: .55 * opacity),
                    blurRadius: AreneTokens.space24,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _candidateMedia(DuelCandidate candidate, Color campColor) {
    final imageUrl =
        candidate.posterUrl ??
        candidate.imageUrl ??
        candidate.profilePictureUrl;
    final mediaType =
        candidate.mediaType ?? (imageUrl == null ? null : DuelMediaType.image);
    return DuelMedia(
      initial: candidate.initial,
      camp: candidate.camp,
      expand: true,
      mediaType: mediaType,
      imageUrl: imageUrl,
      campColor: campColor,
      allowVideoPlayback: false,
    );
  }

  Widget _buildWaitingForReveal(CeremonyFrame frame) {
    if (frame.phase == CeremonyPhase.silence) {
      return const ColoredBox(color: AreneColors.abyss);
    }
    return ColoredBox(
      color: AreneColors.abyss,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(AreneTokens.space24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(color: AreneColors.gold),
              const SizedBox(height: AreneTokens.space16),
              Text(
                _connectionMessage ?? 'Le verdict est en cours de révélation.',
                textAlign: TextAlign.center,
                style: AreneText.bodyLarge.copyWith(color: AreneColors.ivory),
              ),
              if (_connectionMessage != null) ...[
                const SizedBox(height: AreneTokens.space12),
                TextButton(
                  onPressed: () => unawaited(_refreshFromServer()),
                  child: const Text('Vérifier le verdict'),
                ),
              ],
            ],
          ),
        ),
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
