import '../../../core/design/arene_palette.dart';

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/arene_colors.dart';
import '../../../core/design/camp_palette.dart';
import '../../../core/design/tokens.dart';
import '../../../core/format/nombres.dart';
import '../../../core/settings/gift_sounds_preference.dart';
import '../../../core/widgets/arene_card.dart';
import '../../../core/widgets/arene_bottom_bar.dart';
import '../../../core/widgets/arene_logo.dart';
import '../../../core/widgets/glow_image.dart';
import '../../../core/widgets/neon_button.dart';
import '../../duels/duels.dart';
import '../domain/gift_cry_queue.dart';
import '../domain/live_battle.dart';
import '../data/live_repository.dart';
import '../data/live_video_session.dart';
import 'live_providers.dart';
import '../../shop/shop.dart';

class LivePage extends ConsumerStatefulWidget {
  const LivePage({super.key, required this.battleId});

  final String battleId;

  @override
  ConsumerState<LivePage> createState() => _LivePageState();
}

class _LivePageState extends ConsumerState<LivePage> {
  LiveBattleState _state = const LiveBattleState();
  final ValueNotifier<LiveEnergyFrame> _energy = ValueNotifier(
    const LiveEnergyFrame(),
  );
  DuelCamp? _supportCamp;
  DuelCamp? _selectedVoteCamp;
  LiveGiftConfirmed? _visibleGift;
  LiveReactionSent? _visibleReaction;
  Timer? _giftTimer;
  Timer? _reactionTimer;
  Timer? _highlightTimer;
  Timer? _audioUnavailableTimer;
  GiftCryQueue? _giftCryQueue;
  LiveGiftConfirmed? _announcingGift;
  LiveGiftConfirmed? _audioUnavailableGift;
  String? _streamError;
  var _arenaFlare = false;
  Timer? _flareTimer;
  final Map<String, String> _pendingGiftRequestKeys = {};
  final Set<String> _sendingGiftRequests = {};
  final Set<String> _watchedPassages = {};
  final Set<String> _confirmedPassages = {};
  LiveVideoSession? _videoSession;
  LiveBattleParticipants? _videoParticipants;
  DuelCamp? _publisherCamp;
  String? _videoStatus;
  int? _remoteVideoUid;
  var _videoConnected = false;
  var _videoStarting = false;
  var _videoStarted = false;
  var _creatorReady = false;
  var _publishingVideo = false;

  @override
  void dispose() {
    _giftTimer?.cancel();
    _reactionTimer?.cancel();
    _highlightTimer?.cancel();
    _audioUnavailableTimer?.cancel();
    _flareTimer?.cancel();
    _giftCryQueue?.clearPending();
    _energy.dispose();
    final videoSession = _videoSession;
    if (videoSession != null) unawaited(videoSession.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(liveEventsProvider(widget.battleId), (previous, next) {
      next.when(
        data: _handleEvent,
        loading: () {},
        error: (error, stackTrace) {
          FlutterError.reportError(
            FlutterErrorDetails(
              exception: error,
              stack: stackTrace,
              library: 'connexion au direct',
            ),
          );
          setState(
            () => _streamError =
                'Impossible de rejoindre le direct. Vérifie ta connexion.',
          );
        },
      );
    });
    ref.listen(giftSoundsEnabledProvider, (previous, next) {
      if (next.asData?.value == false) {
        final queue = _giftCryQueue;
        queue?.clearPending();
        if (queue?.isPlaying == true) unawaited(_stopGiftCryAudio());
      }
    });

    final isPerformance = _state.isLive && _state.performanceActive;
    final isVote = _state.voteOpen || _state.voteClosed;
    return Scaffold(
      backgroundColor: AreneColors.abyss,
      bottomNavigationBar: AreneBottomBar(
        currentIndex: isVote ? -1 : 0,
        onDestinationSelected: (index) {
          final route = switch (index) {
            0 => '/accueil',
            1 => '/duels',
            2 => '/defis',
            _ => '/profil',
          };
          context.go(route);
        },
        onPublish: () => context.push('/publier'),
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: isPerformance || isVote
                ? const ColoredBox(color: AreneColors.abyss)
                : _LiveVideoSurface(
                    session: _videoSession,
                    publisherCamp: _publisherCamp,
                    state: _state,
                    creatorReady: _creatorReady,
                    remoteVideoUid: _remoteVideoUid,
                    status: _videoStatus,
                    connected: _videoConnected,
                    onRetry: _retryVideo,
                    retrying: _videoStarting,
                  ),
          ),
          const _LiveBackdropShade(),
          SafeArea(
            child: Stack(
              children: [
                if (isPerformance || isVote)
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    height: 56,
                    child: _LiveAppBar(
                      onBack: () => context.pop(),
                      showCommunities: isPerformance,
                    ),
                  ),
                if (isPerformance)
                  Positioned.fill(
                    top: 56,
                    child: _LivePerformanceHud(
                      state: _state,
                      videoSurface: _LiveVideoSurface(
                        session: _videoSession,
                        publisherCamp: _publisherCamp,
                        state: _state,
                        creatorReady: _creatorReady,
                        remoteVideoUid: _remoteVideoUid,
                        status: _videoStatus,
                        connected: _videoConnected,
                        onRetry: _retryVideo,
                        retrying: _videoStarting,
                      ),
                      energy: _energy,
                      campAColor: _campColor(_state.campAColorId, DuelCamp.a),
                      campBColor: _campColor(_state.campBColorId, DuelCamp.b),
                      onDrum: _drumWithCampSelection,
                      onGifts: _showGiftPanel,
                      onReaction: _sendReaction,
                    ),
                  )
                else if (isVote)
                  Positioned.fill(
                    top: 56,
                    child: _LiveVotePanel(
                      state: _state,
                      selectedCamp: _selectedVoteCamp,
                      canVote: _canVoteInCurrentRound,
                      creatorAAvatarUrl: _videoParticipants?.creatorAAvatarUrl,
                      creatorBAvatarUrl: _videoParticipants?.creatorBAvatarUrl,
                      onSelectCamp: _selectVoteCamp,
                      onVote: _vote,
                      onMomentOfTruth: () =>
                          context.go('/ceremonie/${widget.battleId}'),
                    ),
                  )
                else
                  _LiveTopBar(
                    round: _state.round,
                    spectatorCount: _state.spectatorCount,
                    scoreA: _state.scoreA,
                    scoreB: _state.scoreB,
                    connected: _state.connected,
                    isLive: _state.isLive,
                    hasAudienceCount: _state.hasAudienceCount,
                    scoresVisible: _state.scoresVisible,
                    creatorAName: _state.creatorAName,
                    campAName: _state.campAName,
                    campAColor: _campColor(_state.campAColorId, DuelCamp.a),
                    creatorBName: _state.creatorBName,
                    campBName: _state.campBName,
                    campBColor: _campColor(_state.campBColorId, DuelCamp.b),
                    onBack: () => context.pop(),
                  ),
                if (_videoSession?.isPublisher == true)
                  Positioned(
                    top: 64,
                    right: AreneTokens.space12,
                    child: FilledButton(
                      onPressed: _creatorReady ? null : _markCreatorReady,
                      child: Text(_creatorReady ? 'Prêt·e' : 'Je suis prêt'),
                    ),
                  ),
                if (_state.scoresVisible && !_state.isLive)
                  Positioned(
                    top: 72,
                    right: AreneTokens.space12,
                    child: TextButton.icon(
                      onPressed: () =>
                          context.push('/jury-du-peuple/${widget.battleId}'),
                      icon: const Icon(Icons.groups_outlined),
                      label: const Text('Jury du Peuple'),
                    ),
                  ),
                if (!isPerformance && !isVote)
                  Positioned(
                    left: AreneTokens.space12,
                    right: AreneTokens.space12,
                    bottom: AreneTokens.space12,
                    child: _state.connected && _state.isLive
                        ? _LiveActions(
                            supportCamp: _supportCamp,
                            campAName: _state.campAName,
                            campAColor: _campColor(
                              _state.campAColorId,
                              DuelCamp.a,
                            ),
                            campBName: _state.campBName,
                            campBColor: _campColor(
                              _state.campBColorId,
                              DuelCamp.b,
                            ),
                            onSelectCamp: _selectSupportCamp,
                            onDrum: _sendDrum,
                            onGifts: _showGiftPanel,
                            onReaction: _sendReaction,
                          )
                        : _LiveWaitingPanel(connected: _state.connected),
                  ),
                if (_visibleGift case final gift?)
                  _GiftFlightOverlay(confirmed: gift),
                if (_announcementToDisplay case final gift?)
                  Positioned(
                    top: 84,
                    left: AreneTokens.space12,
                    right: AreneTokens.space12,
                    child: _GiftAnnouncementBanner(
                      confirmation: gift,
                      soundUnavailable:
                          _audioUnavailableGift?.confirmation ==
                          gift.confirmation,
                    ),
                  ),
                if (_visibleReaction case final reaction?)
                  _ReactionToast(reaction: reaction.reaction),
                if (_streamError case final error?)
                  Positioned(
                    top: 100,
                    left: AreneTokens.space12,
                    right: AreneTokens.space12,
                    child: AreneCard(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            error,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: AreneColors.error),
                          ),
                          TextButton(
                            onPressed: () {
                              ref.invalidate(
                                liveEventsProvider(widget.battleId),
                              );
                              setState(() => _streamError = null);
                            },
                            child: const Text('Réessayer'),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          IgnorePointer(
            child: AnimatedOpacity(
              opacity: _arenaFlare ? .55 : 0,
              duration: const Duration(milliseconds: 180),
              child: const ColoredBox(color: AreneColors.gold),
            ),
          ),
        ],
      ),
    );
  }

  void _handleEvent(LiveEvent event) {
    final oldEnergy = _energy.value;
    final nextState = event.applyTo(_state);
    if (event is LiveEnergyTick) {
      if (!_state.hasEnergy) {
        setState(() => _state = nextState);
      } else {
        _state = nextState;
      }
      final nextEnergy = event.camp == DuelCamp.a
          ? oldEnergy.energyA
          : oldEnergy.energyB;
      final crossedThreshold = _crossedThreshold(nextEnergy, event.percentage);
      _energy.value = oldEnergy.withEnergy(
        event.camp,
        event.percentage,
        flashCamp: crossedThreshold ? event.camp : null,
      );
      if (crossedThreshold) _clearHighlightSoon();
      return;
    }

    setState(() {
      _state = nextState;
      _streamError = null;
      if (event is LiveVoteOpened) _selectedVoteCamp = null;
      if (event is LiveVoteRegistered) {
        _selectedVoteCamp = event.camp;
      }
      if (event is LiveGiftConfirmed && !event.isHistorical) {
        _visibleGift = event;
        _giftTimer?.cancel();
        _giftTimer = Timer(const Duration(milliseconds: 1100), () {
          if (mounted) setState(() => _visibleGift = null);
        });
      } else if (event is LiveReactionSent) {
        _visibleReaction = event;
        _reactionTimer?.cancel();
        _reactionTimer = Timer(const Duration(milliseconds: 900), () {
          if (mounted) setState(() => _visibleReaction = null);
        });
      }
    });
    if (_state.isLive && !_videoStarted && !_videoStarting) {
      unawaited(_connectVideo());
    } else if (event is LiveBattleStatusChanged ||
        event is LivePassageStarted ||
        event is LiveVoteOpened ||
        event is LiveVoteClosed) {
      unawaited(_syncVideoPublishing());
    }
    if (event is LiveGiftConfirmed && !event.isHistorical) {
      if (event.gift.lightsUpArena) _flashArena();
      if (event.donorName.trim().isEmpty) {
        _showGiftSoundUnavailable(event);
      } else {
        _queueGiftCry.enqueue(event);
      }
    }
  }

  Future<void> _connectVideo() async {
    if (_videoStarting || _videoStarted) return;
    _videoStarting = true;
    _videoStarted = true;
    if (mounted) setState(() {});
    try {
      final repository = ref.read(liveRepositoryProvider);
      final access = await repository.requestVideoAccess(widget.battleId);
      final participants = await repository.liveParticipants(widget.battleId);
      if (participants == null) {
        throw const LiveRepositoryException(
          'Les créateurs de ce direct ne sont pas disponibles.',
        );
      }
      _videoParticipants = participants;
      DuelCamp? publisherCamp;
      if (access.isPublisher) {
        publisherCamp = access.userAccount == participants.creatorAId
            ? DuelCamp.a
            : access.userAccount == participants.creatorBId
            ? DuelCamp.b
            : null;
        if (publisherCamp == null) {
          throw const LiveRepositoryException(
            'Le jeton vidéo ne correspond pas à un créateur de ce direct.',
          );
        }
      }

      final session = ref.read(liveVideoSessionFactoryProvider)();
      _videoSession = session;
      _publisherCamp = publisherCamp;
      await session.connect(
        access,
        onRemoteUserChanged: (uid) {
          if (mounted) setState(() => _remoteVideoUid = uid);
        },
        onConnectionChanged: (connected) {
          if (mounted) {
            setState(() => _videoConnected = connected);
            if (connected) unawaited(_syncVideoPublishing());
          }
        },
        onStatusChanged: (status) {
          if (mounted) setState(() => _videoStatus = status);
        },
        onActiveRemoteVideoFrame: () {
          unawaited(_markWatchingActivePassage());
        },
      );
      await _syncVideoPublishing();
      if (mounted) setState(() => _videoStatus = null);
    } on Exception catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stackTrace,
          library: 'connexion vidéo Agora',
        ),
      );
      if (mounted) {
        setState(
          () => _videoStatus =
              'Vidéo indisponible. Vérifie ta connexion puis réessaie.',
        );
      }
    } finally {
      _videoStarting = false;
      if (mounted) setState(() {});
    }
  }

  bool get _shouldPublishVideo =>
      _creatorReady &&
      _publisherCamp != null &&
      _state.performanceActive &&
      _state.activeCamp == _publisherCamp;

  Future<void> _syncVideoPublishing() async {
    final session = _videoSession;
    if (session == null || !_videoConnected) return;
    if (!session.isPublisher) {
      final participants = _videoParticipants;
      final activeUserAccount = _state.performanceActive && participants != null
          ? _state.activeCamp == DuelCamp.a
                ? participants.creatorAId
                : participants.creatorBId
          : null;
      await session.setActiveRemoteUser(activeUserAccount);
      return;
    }
    final shouldPublish = _shouldPublishVideo;
    if (_publishingVideo == shouldPublish) return;
    try {
      await session.setPublishing(shouldPublish);
      _publishingVideo = shouldPublish;
    } on Exception catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stackTrace,
          library: 'publication vidéo Agora',
        ),
      );
      if (mounted) {
        setState(
          () =>
              _videoStatus = 'La diffusion vidéo a été interrompue. Réessaie.',
        );
      }
    }
  }

  Future<void> _markWatchingActivePassage() async {
    if (!_state.performanceActive || _state.round < 1) return;
    final camp = _state.activeCamp;
    final key = '${_state.round}:${camp.name}';
    if (!_watchedPassages.add(key)) return;
    try {
      await ref
          .read(liveRepositoryProvider)
          .markWatching(widget.battleId, camp);
      if (mounted) setState(() => _confirmedPassages.add(key));
    } on Exception catch (error, stackTrace) {
      _watchedPassages.remove(key);
      _showError(error, stackTrace);
    }
  }

  bool get _canVoteInCurrentRound =>
      _state.voteRecorded ||
      (_confirmedPassages.contains('${_state.round}:a') &&
          _confirmedPassages.contains('${_state.round}:b'));

  void _markCreatorReady() {
    setState(() => _creatorReady = true);
    unawaited(_syncVideoPublishing());
  }

  Future<void> _retryVideo() async {
    final previous = _videoSession;
    _videoSession = null;
    _videoParticipants = null;
    _publisherCamp = null;
    _remoteVideoUid = null;
    _videoConnected = false;
    _publishingVideo = false;
    _videoStarted = false;
    if (previous != null) await previous.dispose();
    if (mounted) {
      setState(() {
        _videoStatus = null;
        _creatorReady = false;
      });
    }
    await _connectVideo();
  }

  LiveGiftConfirmed? get _announcementToDisplay =>
      _audioUnavailableGift ?? _announcingGift ?? _visibleGift;

  GiftCryQueue get _queueGiftCry => _giftCryQueue ??= GiftCryQueue(
    play: (gift) async {
      final enabled = await ref.read(giftSoundsEnabledProvider.future);
      if (!enabled ||
          ref.read(giftSoundsEnabledProvider).asData?.value != true) {
        return;
      }
      if (mounted) setState(() => _announcingGift = gift);
      try {
        await ref.read(giftCryPlayerProvider).play(gift);
      } finally {
        if (mounted && _announcingGift?.confirmation == gift.confirmation) {
          setState(() => _announcingGift = null);
        }
      }
    },
    onError: (gift, error, stackTrace) {
      _showGiftSoundUnavailable(gift);
      _showError(error, stackTrace);
    },
    onOverflow: _showGiftSoundUnavailable,
  );

  void _showGiftSoundUnavailable(LiveGiftConfirmed gift) {
    if (!mounted) return;
    setState(() => _audioUnavailableGift = gift);
    _audioUnavailableTimer?.cancel();
    _audioUnavailableTimer = Timer(const Duration(seconds: 2), () {
      if (mounted && _audioUnavailableGift?.confirmation == gift.confirmation) {
        setState(() => _audioUnavailableGift = null);
      }
    });
  }

  Future<void> _stopGiftCryAudio() async {
    try {
      await ref.read(giftCryPlayerProvider).stop();
    } on Exception catch (error, stackTrace) {
      _showError(error, stackTrace);
    }
  }

  bool _crossedThreshold(int previous, int current) => const [
    25,
    50,
    75,
    100,
  ].any((threshold) => previous < threshold && current >= threshold);

  void _clearHighlightSoon() {
    _highlightTimer?.cancel();
    _highlightTimer = Timer(const Duration(milliseconds: 500), () {
      if (mounted) {
        final current = _energy.value;
        _energy.value = current.withoutHighlight();
      }
    });
  }

  void _selectSupportCamp(DuelCamp camp) {
    if (_supportCamp != null) return;
    setState(() => _supportCamp = camp);
  }

  Future<void> _drumWithCampSelection() async {
    await _chooseSupportCamp();
    await _sendDrum();
  }

  Future<void> _chooseSupportCamp() async {
    if (_supportCamp != null) return;
    final camp = await showDialog<DuelCamp>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Choisis ton camp pour soutenir'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, DuelCamp.a),
            child: Text(_state.campAName),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, DuelCamp.b),
            child: Text(_state.campBName),
          ),
        ],
      ),
    );
    if (camp != null && mounted) _selectSupportCamp(camp);
  }

  void _selectVoteCamp(DuelCamp camp) {
    if (_selectedVoteCamp == camp || _state.voteRecorded) return;
    setState(() => _selectedVoteCamp = camp);
  }

  Future<void> _sendDrum() async {
    final camp = _supportCamp;
    if (camp == null) return;
    try {
      await ref.read(liveRepositoryProvider).sendDrum(widget.battleId, camp);
    } on Exception catch (error, stackTrace) {
      _showError(error, stackTrace);
    }
  }

  Future<void> _sendReaction(LiveReaction reaction) async {
    try {
      await ref
          .read(liveRepositoryProvider)
          .sendReaction(widget.battleId, reaction);
    } on Exception catch (error, stackTrace) {
      _showError(error, stackTrace);
    }
  }

  Future<void> _showGiftPanel() async {
    await _chooseSupportCamp();
    if (!mounted) return;
    final camp = _supportCamp;
    if (camp == null) return;
    final gift = await showModalBottomSheet<ShopGift>(
      context: context,
      backgroundColor: context.palette.card,
      isScrollControlled: true,
      builder: (context) => _GiftPanel(
        gifts: giftCatalog.where((gift) => gift.isSponsorGift).toList(),
        camp: camp,
      ),
    );
    if (gift == null || !mounted) return;
    final requestId = '${camp.name}:${gift.id}';
    if (!_sendingGiftRequests.add(requestId)) return;
    final idempotencyKey = _pendingGiftRequestKeys.putIfAbsent(
      requestId,
      () =>
          'live-${widget.battleId}-${gift.id}-'
          '${DateTime.now().microsecondsSinceEpoch}',
    );
    try {
      await ref
          .read(liveRepositoryProvider)
          .sendGift(
            widget.battleId,
            LiveGift(
              id: gift.id,
              name: gift.name,
              image: gift.image,
              priceFcfa: gift.priceFcfa,
              energyGain: gift.energyGain,
              isSponsorGift: gift.isSponsorGift,
              lightsUpArena: gift.lightsUpArena,
            ),
            camp,
            idempotencyKey: idempotencyKey,
          );
      _pendingGiftRequestKeys.remove(requestId);
    } on Exception catch (error, stackTrace) {
      _showError(error, stackTrace);
    } finally {
      _sendingGiftRequests.remove(requestId);
    }
  }

  Future<void> _vote(DuelCamp camp) async {
    if (!_canVoteInCurrentRound || !_state.voteOpen || _state.voteRecorded) {
      return;
    }
    try {
      await ref.read(liveRepositoryProvider).castVote(widget.battleId, camp);
    } on Exception catch (error, stackTrace) {
      _showError(error, stackTrace);
    }
  }

  void _flashArena() {
    _flareTimer?.cancel();
    setState(() => _arenaFlare = true);
    _flareTimer = Timer(const Duration(milliseconds: 420), () {
      if (mounted) setState(() => _arenaFlare = false);
    });
  }

  void _showError(Object error, StackTrace stackTrace) {
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stackTrace,
        library: 'direct',
      ),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Une erreur est survenue. Réessaie.'),
        backgroundColor: AreneColors.error,
      ),
    );
  }
}

class LiveEnergyFrame {
  const LiveEnergyFrame({this.energyA = 0, this.energyB = 0, this.flashCamp});

  final int energyA;
  final int energyB;
  final DuelCamp? flashCamp;

  LiveEnergyFrame withEnergy(
    DuelCamp camp,
    int percentage, {
    DuelCamp? flashCamp,
  }) => LiveEnergyFrame(
    energyA: camp == DuelCamp.a ? percentage : energyA,
    energyB: camp == DuelCamp.b ? percentage : energyB,
    flashCamp: flashCamp ?? this.flashCamp,
  );

  LiveEnergyFrame withoutHighlight() =>
      LiveEnergyFrame(energyA: energyA, energyB: energyB);
}

class _LiveVideoSurface extends StatelessWidget {
  const _LiveVideoSurface({
    required this.session,
    required this.publisherCamp,
    required this.state,
    required this.creatorReady,
    required this.remoteVideoUid,
    required this.status,
    required this.connected,
    required this.onRetry,
    required this.retrying,
  });

  final LiveVideoSession? session;
  final DuelCamp? publisherCamp;
  final LiveBattleState state;
  final bool creatorReady;
  final int? remoteVideoUid;
  final String? status;
  final bool connected;
  final VoidCallback onRetry;
  final bool retrying;

  @override
  Widget build(BuildContext context) {
    final videoSession = session;
    final showingCreator =
        videoSession?.isPublisher == true &&
        publisherCamp == state.activeCamp &&
        state.performanceActive &&
        creatorReady;
    final showingRemote =
        videoSession != null &&
        !videoSession.isPublisher &&
        state.performanceActive &&
        remoteVideoUid != null;

    return Stack(
      fit: StackFit.expand,
      children: [
        if (showingCreator)
          videoSession!.localVideoView()
        else if (showingRemote)
          videoSession.remoteVideoView()
        else if (videoSession?.isPublisher == true)
          Positioned(
            right: AreneTokens.space12,
            bottom: 176,
            width: 112,
            height: 156,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: ColoredBox(
                color: context.palette.card,
                child: videoSession!.localVideoView(),
              ),
            ),
          )
        else if (!state.voteOpen && !state.voteClosed)
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.videocam_outlined,
                  color: context.palette.secondaryText,
                  size: 48,
                ),
                const SizedBox(height: AreneTokens.space12),
                Text(
                  state.performanceActive
                      ? 'Le créateur arrive dans l’arène'
                      : 'Le prochain passage se prépare',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
          ),
        if (status != null)
          Positioned(
            left: AreneTokens.space16,
            right: AreneTokens.space16,
            bottom: 148,
            child: AreneCard(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(status!, textAlign: TextAlign.center),
                  if (!connected && !retrying)
                    TextButton(
                      onPressed: onRetry,
                      child: const Text('Réessayer'),
                    ),
                ],
              ),
            ),
          ),
        if (videoSession != null && !connected && status == null)
          const Positioned(
            left: AreneTokens.space16,
            right: AreneTokens.space16,
            bottom: 148,
            child: Text(
              'Connexion vidéo en cours…',
              textAlign: TextAlign.center,
              style: TextStyle(color: AreneColors.ivory),
            ),
          ),
      ],
    );
  }
}

class _LiveWaitingPanel extends StatelessWidget {
  const _LiveWaitingPanel({required this.connected});

  final bool connected;

  @override
  Widget build(BuildContext context) => AreneCard(
    padding: const EdgeInsets.all(AreneTokens.space12),
    child: Text(
      connected ? 'Aucun grand direct en ce moment.' : 'Connexion au direct…',
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.labelLarge,
    ),
  );
}

class _LiveBackdropShade extends StatelessWidget {
  const _LiveBackdropShade();

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AreneColors.abyss.withValues(alpha: .8),
            AreneColors.abyss.withValues(alpha: .13),
            AreneColors.abyss.withValues(alpha: 0),
            AreneColors.abyss.withValues(alpha: .8),
          ],
          stops: [0, .28, .58, 1],
        ),
      ),
    ),
  );
}

Color _campColor(String? colorId, DuelCamp camp) => CampPalette.colorFor(
  colorId,
  fallback: camp == DuelCamp.a ? AreneColors.campA : AreneColors.campB,
);

class _LiveAppBar extends StatelessWidget {
  const _LiveAppBar({required this.onBack, required this.showCommunities});

  final VoidCallback onBack;
  final bool showCommunities;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 56,
    child: Stack(
      alignment: Alignment.center,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: IconButton(
            onPressed: onBack,
            tooltip: 'Retour',
            icon: const Icon(Icons.arrow_back, color: AreneColors.ivory),
          ),
        ),
        const AreneLogo(size: 44),
        Align(
          alignment: Alignment.centerRight,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AreneTokens.space16,
            ),
            child: Icon(
              showCommunities ? Icons.groups_2_outlined : Icons.more_vert,
              color: AreneColors.ivory,
            ),
          ),
        ),
      ],
    ),
  );
}

class _LiveTopBar extends StatelessWidget {
  const _LiveTopBar({
    required this.round,
    required this.spectatorCount,
    required this.scoreA,
    required this.scoreB,
    required this.connected,
    required this.isLive,
    required this.hasAudienceCount,
    required this.scoresVisible,
    required this.creatorAName,
    required this.campAName,
    required this.campAColor,
    required this.creatorBName,
    required this.campBName,
    required this.campBColor,
    required this.onBack,
  });
  final int round;
  final int spectatorCount;
  final int scoreA;
  final int scoreB;
  final bool connected;
  final bool isLive;
  final bool hasAudienceCount;
  final bool scoresVisible;
  final String creatorAName;
  final String campAName;
  final Color campAColor;
  final String creatorBName;
  final String campBName;
  final Color campBColor;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: AreneTokens.space8),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: AreneTokens.space32 + AreneTokens.space12,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  onPressed: onBack,
                  tooltip: 'Retour',
                  icon: const Icon(Icons.arrow_back, color: AreneColors.ivory),
                ),
              ),
              const Center(child: AreneLogo(size: AreneTokens.space24)),
              Align(
                alignment: Alignment.centerRight,
                child: hasAudienceCount
                    ? Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.remove_red_eye_outlined,
                            color: AreneColors.ivory,
                          ),
                          const SizedBox(width: AreneTokens.space4),
                          Text(
                            formatCompact(spectatorCount),
                            style: Theme.of(context).textTheme.labelLarge,
                          ),
                          const SizedBox(width: AreneTokens.space8),
                        ],
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AreneTokens.space8,
              vertical: AreneTokens.space4,
            ),
            decoration: BoxDecoration(
              color: isLive
                  ? AreneColors.error
                  : connected
                  ? AreneColors.action
                  : context.palette.secondaryText,
              borderRadius: BorderRadius.circular(AreneTokens.radiusPill),
            ),
            child: Text(
              isLive
                  ? 'EN DIRECT'
                  : connected
                  ? 'EN ATTENTE'
                  : 'CONNEXION',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: AreneColors.ivory,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
        Row(
          children: [
            Expanded(
              child: _ScorePlate(
                creatorName: creatorAName,
                name: campAName,
                color: campAColor,
                score: scoreA,
                showScore: scoresVisible,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AreneTokens.space8,
                vertical: AreneTokens.space4,
              ),
              decoration: BoxDecoration(
                color: AreneColors.abyss.withValues(alpha: .8),
                borderRadius: BorderRadius.circular(AreneTokens.radiusPill),
                border: Border.all(color: context.palette.line),
              ),
              child: Text(
                round > 0 ? 'Manche $round' : 'État du direct en attente',
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ),
            Expanded(
              child: _ScorePlate(
                creatorName: creatorBName,
                name: campBName,
                color: campBColor,
                score: scoreB,
                showScore: scoresVisible,
                alignEnd: true,
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

class _LivePerformanceHud extends StatelessWidget {
  const _LivePerformanceHud({
    required this.state,
    required this.videoSurface,
    required this.energy,
    required this.campAColor,
    required this.campBColor,
    required this.onDrum,
    required this.onGifts,
    required this.onReaction,
  });

  final LiveBattleState state;
  final Widget videoSurface;
  final ValueListenable<LiveEnergyFrame> energy;
  final Color campAColor;
  final Color campBColor;
  final VoidCallback onDrum;
  final VoidCallback onGifts;
  final ValueChanged<LiveReaction> onReaction;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(28),
                  child: videoSurface,
                ),
              ),
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: state.activeCamp == DuelCamp.a
                            ? campAColor
                            : campBColor,
                        width: 2,
                      ),
                      borderRadius: BorderRadius.circular(28),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: AreneTokens.space12,
                right: AreneTokens.space12,
                top: AreneTokens.space12,
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AreneTokens.space8,
                        vertical: AreneTokens.space4,
                      ),
                      decoration: BoxDecoration(
                        color: AreneColors.error,
                        borderRadius: BorderRadius.circular(
                          AreneTokens.radiusPill,
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.local_fire_department_rounded,
                            color: AreneColors.ivory,
                            size: 14,
                          ),
                          const SizedBox(width: AreneTokens.space4),
                          Text(
                            'EN DIRECT',
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(
                                  color: AreneColors.ivory,
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AreneTokens.space8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AreneTokens.space8,
                        vertical: AreneTokens.space4,
                      ),
                      decoration: BoxDecoration(
                        color: AreneColors.abyss.withValues(alpha: .75),
                        borderRadius: BorderRadius.circular(
                          AreneTokens.radiusPill,
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.people_alt_outlined,
                            color: AreneColors.ivory,
                            size: 14,
                          ),
                          const SizedBox(width: AreneTokens.space4),
                          Text(
                            formatCompact(state.spectatorCount),
                            style: Theme.of(context).textTheme.labelMedium
                                ?.copyWith(
                                  color: AreneColors.ivory,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                top: 58,
                left: AreneTokens.space12,
                right: 62,
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${state.creatorAName}  VS  ${state.creatorBName}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: AreneColors.ivory,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: AreneTokens.space8),
                    Text(
                      'Manche ${state.round}',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AreneColors.ivory,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                right: AreneTokens.space8,
                top: 104,
                child: Column(
                  children: [
                    const _LiveRoundAction(
                      icon: Icons.favorite_border,
                      color: AreneColors.error,
                    ),
                    const SizedBox(height: AreneTokens.space8),
                    const _LiveRoundAction(
                      icon: Icons.search,
                      color: AreneColors.ivory,
                    ),
                    const SizedBox(height: AreneTokens.space8),
                    const _LiveRoundAction(
                      icon: Icons.share,
                      color: AreneColors.ivory,
                    ),
                    const SizedBox(height: AreneTokens.space8),
                    const _LiveRoundAction(
                      icon: Icons.videocam_outlined,
                      color: AreneColors.ivory,
                    ),
                  ],
                ),
              ),
              Positioned(
                left: AreneTokens.space12,
                right: AreneTokens.space12,
                bottom: AreneTokens.space12,
                child: Row(
                  children: [
                    for (final reaction in LiveReaction.values)
                      Padding(
                        padding: const EdgeInsets.only(
                          right: AreneTokens.space6,
                        ),
                        child: _LiveReactionBubble(
                          reaction: reaction,
                          onPressed: () => onReaction(reaction),
                        ),
                      ),
                    const Spacer(),
                    _LiveRoundAction(
                      icon: Icons.whatshot_rounded,
                      color: AreneColors.ivory,
                    ),
                    const SizedBox(width: AreneTokens.space6),
                    _LiveRoundAction(
                      icon: Icons.waving_hand_rounded,
                      color: AreneColors.ivory,
                    ),
                    const SizedBox(width: AreneTokens.space6),
                    _LiveRoundAction(
                      icon: Icons.celebration_rounded,
                      color: AreneColors.ivory,
                    ),
                  ],
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: -AreneTokens.space24,
                child: Center(child: _LiveDrumButton(onPressed: onDrum)),
              ),
            ],
          ),
        ),
        const SizedBox(height: AreneTokens.space32),
        Row(
          children: [
            Text(
              '${formatNumber(state.spectatorCount)} votants',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: AreneColors.ivory,
                fontWeight: FontWeight.w700,
              ),
            ),
            const Spacer(),
            for (final reaction in LiveReaction.values.take(3))
              Padding(
                padding: const EdgeInsets.only(left: AreneTokens.space6),
                child: _LiveReactionBubble(
                  reaction: reaction,
                  onPressed: () => onReaction(reaction),
                ),
              ),
            IconButton(
              tooltip: 'Cadeaux',
              onPressed: onGifts,
              icon: const Icon(Icons.card_giftcard, color: AreneColors.ivory),
            ),
          ],
        ),
        if (state.hasEnergy) ...[
          const SizedBox(height: AreneTokens.space8),
          _LiveEnergyStrip(
            energy: energy,
            campAName: state.campAName,
            campAColor: campAColor,
            campBName: state.campBName,
            campBColor: campBColor,
          ),
        ],
      ],
    );
  }
}

class _LiveDrumButton extends StatelessWidget {
  const _LiveDrumButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        customBorder: const CircleBorder(),
        child: Semantics(
          button: true,
          label: 'Tambour',
          child: Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AreneColors.action,
              boxShadow: [
                BoxShadow(
                  color: AreneColors.action.withValues(alpha: .6),
                  blurRadius: 22,
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.music_note_rounded,
                  color: AreneColors.ivory,
                  size: 30,
                ),
                const SizedBox(height: AreneTokens.space2),
                Text(
                  'Tambour',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AreneColors.ivory,
                    fontWeight: FontWeight.w700,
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

class _LiveRoundAction extends StatelessWidget {
  const _LiveRoundAction({required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: 42,
    height: 42,
    decoration: BoxDecoration(
      color: AreneColors.abyss.withValues(alpha: .45),
      shape: BoxShape.circle,
      border: Border.all(color: AreneColors.ivory.withValues(alpha: .5)),
    ),
    child: Icon(icon, color: color, size: 20),
  );
}

class _LiveReactionBubble extends StatelessWidget {
  const _LiveReactionBubble({required this.reaction, required this.onPressed});

  final LiveReaction reaction;
  final VoidCallback onPressed;

  static const _icons = {
    LiveReaction.fire: Icons.local_fire_department_rounded,
    LiveReaction.heartEyes: Icons.favorite_rounded,
    LiveReaction.clap: Icons.waving_hand_rounded,
    LiveReaction.drum: Icons.music_note_rounded,
  };

  @override
  Widget build(BuildContext context) => Material(
    color: AreneColors.abyss.withValues(alpha: .42),
    shape: CircleBorder(
      side: BorderSide(color: AreneColors.ivory.withValues(alpha: .6)),
    ),
    child: InkWell(
      onTap: onPressed,
      customBorder: const CircleBorder(),
      child: SizedBox.square(
        dimension: 34,
        child: Icon(
          _icons[reaction] ?? Icons.celebration_rounded,
          color: AreneColors.ivory,
          size: 18,
        ),
      ),
    ),
  );
}

class _LiveEnergyStrip extends StatelessWidget {
  const _LiveEnergyStrip({
    required this.energy,
    required this.campAColor,
    required this.campAName,
    required this.campBColor,
    required this.campBName,
  });

  final ValueListenable<LiveEnergyFrame> energy;
  final String campAName;
  final Color campAColor;
  final String campBName;
  final Color campBColor;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<LiveEnergyFrame>(
    valueListenable: energy,
    builder: (context, frame, child) {
      final aValue = frame.energyA.clamp(0, 100);
      final bValue = frame.energyB.clamp(0, 100);
      return Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AreneTokens.space8,
          vertical: AreneTokens.space8,
        ),
        decoration: BoxDecoration(
          color: AreneColors.abyss.withValues(alpha: .56),
          borderRadius: BorderRadius.circular(AreneTokens.radiusCard),
          border: Border.all(color: AreneColors.ivory.withValues(alpha: .2)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    campAName,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: campAColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AreneTokens.space4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AreneTokens.radiusPill),
                    child: LinearProgressIndicator(
                      value: aValue / 100,
                      minHeight: 6,
                      backgroundColor: AreneColors.ivory.withValues(alpha: .18),
                      valueColor: AlwaysStoppedAnimation<Color>(campAColor),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AreneTokens.space12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    campBName,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: campBColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AreneTokens.space4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AreneTokens.radiusPill),
                    child: LinearProgressIndicator(
                      value: bValue / 100,
                      minHeight: 6,
                      backgroundColor: AreneColors.ivory.withValues(alpha: .18),
                      valueColor: AlwaysStoppedAnimation<Color>(campBColor),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );
}

class _ScorePlate extends StatelessWidget {
  const _ScorePlate({
    required this.creatorName,
    required this.name,
    required this.color,
    required this.score,
    required this.showScore,
    this.alignEnd = false,
  });

  final String creatorName;
  final String name;
  final Color color;
  final int score;
  final bool showScore;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: alignEnd
          ? MainAxisAlignment.end
          : MainAxisAlignment.start,
      children: [
        if (alignEnd && showScore) ...[
          Text(
            '$score',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: AreneColors.ivory,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(width: AreneTokens.space6),
        ],
        Flexible(
          child: Column(
            crossAxisAlignment: alignEnd
                ? CrossAxisAlignment.end
                : CrossAxisAlignment.start,
            children: [
              Text(
                creatorName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(color: AreneColors.ivory),
              ),
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(color: color, fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
        if (!alignEnd && showScore) ...[
          const SizedBox(width: AreneTokens.space6),
          Text(
            '$score',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: AreneColors.ivory,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ],
    );
  }
}

class _LiveActions extends StatelessWidget {
  const _LiveActions({
    required this.supportCamp,
    required this.campAName,
    required this.campAColor,
    required this.campBName,
    required this.campBColor,
    required this.onSelectCamp,
    required this.onDrum,
    required this.onGifts,
    required this.onReaction,
  });

  final DuelCamp? supportCamp;
  final String campAName;
  final Color campAColor;
  final String campBName;
  final Color campBColor;
  final ValueChanged<DuelCamp> onSelectCamp;
  final VoidCallback onDrum;
  final VoidCallback onGifts;
  final ValueChanged<LiveReaction> onReaction;

  static const _reactionIcons = {
    LiveReaction.fire: Icons.local_fire_department,
    LiveReaction.heartEyes: Icons.favorite,
    LiveReaction.clap: Icons.waving_hand,
    LiveReaction.drum: Icons.music_note,
    LiveReaction.wow: Icons.celebration,
  };

  static const _reactionNames = {
    LiveReaction.fire: 'Flamme',
    LiveReaction.heartEyes: 'Coup de cœur',
    LiveReaction.clap: 'Applaudissements',
    LiveReaction.drum: 'Tambour',
    LiveReaction.wow: 'Émerveillement',
  };

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (final reaction in LiveReaction.values)
            IconButton(
              visualDensity: VisualDensity.compact,
              tooltip: 'Réagir : ${_reactionNames[reaction]}',
              onPressed: () => onReaction(reaction),
              icon: Icon(
                _reactionIcons[reaction],
                color: AreneColors.ivory,
                size: AreneTokens.iconSize,
              ),
            ),
        ],
      ),
      if (supportCamp == null)
        AreneCard(
          padding: const EdgeInsets.all(AreneTokens.space8),
          child: Column(
            children: [
              Text(
                'Choisis ton camp pour soutenir',
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(height: AreneTokens.space6),
              Row(
                children: [
                  Expanded(
                    child: _CampSupportButton(
                      name: campAName,
                      color: campAColor,
                      onPressed: () => onSelectCamp(DuelCamp.a),
                    ),
                  ),
                  const SizedBox(width: AreneTokens.space8),
                  Expanded(
                    child: _CampSupportButton(
                      name: campBName,
                      color: campBColor,
                      onPressed: () => onSelectCamp(DuelCamp.b),
                    ),
                  ),
                ],
              ),
            ],
          ),
        )
      else
        Row(
          children: [
            Expanded(
              child: OutlineNeonButton(label: 'Cadeaux', onPressed: onGifts),
            ),
            const SizedBox(width: AreneTokens.space12),
            DecoratedBox(
              decoration: BoxDecoration(
                color: AreneColors.action,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AreneColors.action.withValues(alpha: .55),
                    blurRadius: 20,
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onDrum,
                  customBorder: const CircleBorder(),
                  child: SizedBox(
                    width: 68,
                    height: 68,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.shopping_basket_outlined,
                          color: AreneColors.ivory,
                          size: 25,
                        ),
                        Text(
                          'Tambour',
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: AreneColors.ivory,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: AreneTokens.space12),
            Expanded(
              child: Text(
                supportCamp == DuelCamp.a ? campAName : campBName,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: supportCamp == DuelCamp.a ? campAColor : campBColor,
                ),
              ),
            ),
          ],
        ),
    ],
  );
}

class _CampSupportButton extends StatelessWidget {
  const _CampSupportButton({
    required this.name,
    required this.color,
    required this.onPressed,
  });

  final String name;
  final Color color;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: color,
        side: BorderSide(color: color),
        padding: const EdgeInsets.symmetric(vertical: AreneTokens.space8),
      ),
      child: Text(name),
    );
  }
}

class _LiveVotePanel extends StatelessWidget {
  const _LiveVotePanel({
    required this.state,
    required this.selectedCamp,
    required this.canVote,
    required this.creatorAAvatarUrl,
    required this.creatorBAvatarUrl,
    required this.onSelectCamp,
    required this.onVote,
    required this.onMomentOfTruth,
  });

  final LiveBattleState state;
  final DuelCamp? selectedCamp;
  final bool canVote;
  final String? creatorAAvatarUrl;
  final String? creatorBAvatarUrl;
  final ValueChanged<DuelCamp> onSelectCamp;
  final ValueChanged<DuelCamp> onVote;
  final VoidCallback onMomentOfTruth;

  @override
  Widget build(BuildContext context) {
    final voteCamp = selectedCamp;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AreneTokens.space12),
        child: AreneCard(
          padding: const EdgeInsets.all(AreneTokens.space12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (state.voteClosed) ...[
                if (state.truthMomentReached) ...[
                  Text(
                    'Moment de vérité',
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(color: AreneColors.gold),
                  ),
                  const SizedBox(height: AreneTokens.space8),
                  NeonButton(
                    label: 'Voir la cérémonie',
                    onPressed: onMomentOfTruth,
                  ),
                ] else
                  Text(
                    'Vote scellé · verdict au moment de vérité',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
              ] else ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.auto_awesome, color: AreneColors.gold),
                    const SizedBox(width: AreneTokens.space8),
                    Text(
                      'Vote ouvert ·',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(width: AreneTokens.space4),
                    Text(
                      '${state.voteRemainingSeconds} s',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: AreneColors.action,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(width: AreneTokens.space8),
                    const Icon(Icons.auto_awesome, color: AreneColors.gold),
                  ],
                ),
                const SizedBox(height: AreneTokens.space4),
                Text(
                  state.voteRecorded
                      ? 'Ta voix compte.'
                      : canVote
                      ? 'Choisis ton favori maintenant !'
                      : 'Regarde les deux passages pour voter à la prochaine manche',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: AreneTokens.space12),
                if (state.voteRecorded) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AreneTokens.space8,
                    ),
                    child: _VoteButton(
                      label:
                          'Voter pour ${selectedCamp == DuelCamp.a ? state.campAName : state.campBName}',
                      color: selectedCamp == DuelCamp.a
                          ? _campColor(state.campAColorId, DuelCamp.a)
                          : _campColor(state.campBColorId, DuelCamp.b),
                      textColor: context.palette.campForeground,
                      onPressed: null,
                    ),
                  ),
                  Text(
                    'Voix enregistrée',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleSmall
                        ?.copyWith(color: AreneColors.success),
                  ),
                ] else ...[
                  SizedBox(
                    height: 300,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _VoteChoiceButton(
                                creatorName: state.creatorAName,
                                campName: state.campAName,
                                avatarUrl: creatorAAvatarUrl,
                                color: _campColor(
                                  state.campAColorId,
                                  DuelCamp.a,
                                ),
                                selected: selectedCamp == DuelCamp.a,
                                onPressed: canVote
                                    ? () => onSelectCamp(DuelCamp.a)
                                    : null,
                              ),
                            ),
                            const SizedBox(width: AreneTokens.space8),
                            Expanded(
                              child: _VoteChoiceButton(
                                creatorName: state.creatorBName,
                                campName: state.campBName,
                                avatarUrl: creatorBAvatarUrl,
                                color: _campColor(
                                  state.campBColorId,
                                  DuelCamp.b,
                                ),
                                selected: selectedCamp == DuelCamp.b,
                                onPressed: canVote
                                    ? () => onSelectCamp(DuelCamp.b)
                                    : null,
                              ),
                            ),
                          ],
                        ),
                        IgnorePointer(
                          child: Container(
                            width: AreneTokens.vsBadgeSize,
                            height: AreneTokens.vsBadgeSize,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: AreneColors.abyss,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AreneColors.gold,
                                width: 2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AreneColors.abyss.withValues(
                                    alpha: .8,
                                  ),
                                  blurRadius: AreneTokens.space8,
                                ),
                              ],
                            ),
                            child: Text(
                              'VS',
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(
                                    color: AreneColors.ivory,
                                    fontWeight: FontWeight.w800,
                                  ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AreneTokens.space12),
                  if (canVote)
                    _VoteButton(
                      label: selectedCamp == null
                          ? 'Choisis ton favori'
                          : 'Voter pour ${selectedCamp == DuelCamp.a ? state.campAName : state.campBName}',
                      color: selectedCamp == DuelCamp.a
                          ? _campColor(state.campAColorId, DuelCamp.a)
                          : selectedCamp == DuelCamp.b
                          ? _campColor(state.campBColorId, DuelCamp.b)
                          : context.palette.card,
                      textColor: selectedCamp == null
                          ? AreneColors.ivory
                          : context.palette.campForeground,
                      onPressed: voteCamp == null
                          ? null
                          : () => onVote(voteCamp),
                    ),
                ],
                const SizedBox(height: AreneTokens.space8),
                Text(
                  'Le résultat reste secret jusqu’au moment de vérité.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(color: context.palette.secondaryText),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _VoteButton extends StatelessWidget {
  const _VoteButton({
    required this.label,
    required this.color,
    required this.textColor,
    required this.onPressed,
  });

  final String label;
  final Color color;
  final Color textColor;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: AreneTokens.buttonHeight,
    child: Semantics(
      button: true,
      enabled: onPressed != null,
      label: label,
      child: Material(
        color: color,
        borderRadius: BorderRadius.circular(AreneTokens.radiusPill),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(AreneTokens.radiusPill),
          child: Container(
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: AreneTokens.space8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AreneTokens.radiusPill),
              border: Border.all(
                color: onPressed == null
                    ? textColor.withValues(alpha: .45)
                    : Colors.transparent,
              ),
            ),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelLarge
                  ?.copyWith(color: textColor, fontWeight: FontWeight.w800),
            ),
          ),
        ),
      ),
    ),
  );
}

class _VoteChoiceButton extends StatelessWidget {
  const _VoteChoiceButton({
    required this.creatorName,
    required this.campName,
    required this.avatarUrl,
    required this.color,
    required this.selected,
    required this.onPressed,
  });

  final String creatorName;
  final String campName;
  final String? avatarUrl;
  final Color color;
  final bool selected;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 340,
    child: OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: color,
        disabledForegroundColor: color,
        backgroundColor: selected ? color.withValues(alpha: .12) : null,
        side: BorderSide(color: color, width: selected ? 2 : 1),
        padding: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AreneTokens.radiusCard),
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AreneTokens.radiusCard),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (avatarUrl == null)
              ColoredBox(
                color: context.palette.cardRelief,
                child: Center(
                  child: Text(
                    creatorName.characters.firstOrNull ?? '?',
                    style: Theme.of(context).textTheme.headlineSmall
                        ?.copyWith(color: color),
                  ),
                ),
              )
            else
              Image.network(
                avatarUrl!,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => ColoredBox(
                  color: context.palette.cardRelief,
                  child: Center(
                    child: Text(
                      creatorName.characters.firstOrNull ?? '?',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(color: color),
                    ),
                  ),
                ),
              ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.center,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Color(0xCC01070F)],
                ),
              ),
            ),
            Positioned(
              left: AreneTokens.space8,
              right: AreneTokens.space8,
              bottom: AreneTokens.space8,
              child: Column(
                children: [
                  Text(
                    creatorName,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: AreneColors.ivory,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    campName,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelMedium
                        ?.copyWith(color: color, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _GiftPanel extends StatelessWidget {
  const _GiftPanel({required this.gifts, required this.camp});

  final List<ShopGift> gifts;
  final DuelCamp camp;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Padding(
      padding: const EdgeInsets.all(AreneTokens.space16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Cadeaux', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AreneTokens.space4),
          Text(
            'Camp ${camp == DuelCamp.a ? 'A' : 'B'}',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: camp == DuelCamp.a ? AreneColors.campA : AreneColors.campB,
            ),
          ),
          const SizedBox(height: AreneTokens.space8),
          Text(
            'Vérification du cadeau dans ton inventaire en cours.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(color: context.palette.secondaryText),
          ),
          Flexible(
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: gifts.length,
              separatorBuilder: (context, index) =>
                  const SizedBox(height: AreneTokens.space6),
              itemBuilder: (context, index) {
                final gift = gifts[index];
                return AreneCard(
                  padding: const EdgeInsets.all(AreneTokens.space8),
                  child: Row(
                    children: [
                      Image.asset(
                        gift.image,
                        width: 56,
                        height: 56,
                        fit: BoxFit.contain,
                        cacheWidth:
                            (56 * MediaQuery.devicePixelRatioOf(context))
                                .round(),
                        cacheHeight:
                            (56 * MediaQuery.devicePixelRatioOf(context))
                                .round(),
                        semanticLabel: gift.name,
                      ),
                      const SizedBox(width: AreneTokens.space8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              gift.isSponsorGift
                                  ? '${gift.name} · offert par le sponsor'
                                  : gift.name,
                              style: Theme.of(context).textTheme.labelLarge,
                            ),
                            Text(
                              '+${gift.energyGain} % d’énergie pour ton camp',
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(
                                    color: context.palette.secondaryText,
                                  ),
                            ),
                            Text(
                              gift.priceFcfa == 0
                                  ? 'Gratuit'
                                  : '${gift.priceFcfa} FCFA',
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(color: AreneColors.gold),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Envoyer ${gift.name}',
                        onPressed: () => Navigator.pop(context, gift),
                        icon: const Icon(
                          Icons.card_giftcard,
                          color: AreneColors.action,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: AreneTokens.space8),
          Text(
            'Les cadeaux font vibrer l’arène, jamais gagner.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: AreneColors.ivory,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    ),
  );
}

class _GiftFlightOverlay extends StatelessWidget {
  const _GiftFlightOverlay({required this.confirmed});

  final LiveGiftConfirmed confirmed;

  @override
  Widget build(BuildContext context) => Positioned.fill(
    child: IgnorePointer(
      child: TweenAnimationBuilder<double>(
        key: ValueKey(confirmed.confirmation),
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 800),
        builder: (context, progress, child) => Align(
          alignment: Alignment(
            confirmed.camp == DuelCamp.a ? -.42 : .42,
            .72 - progress * 1.15,
          ),
          child: Opacity(
            opacity: (1 - (progress - .78).clamp(0, .22) / .22),
            child: switch (confirmed.gift.image) {
              final image? => GlowImage(
                image: image,
                size: 64,
                glowColor: AreneColors.gold,
                intensite: .8,
                semanticLabel: confirmed.gift.name,
              ),
              _ => const Icon(
                Icons.card_giftcard,
                color: AreneColors.gold,
                size: 64,
              ),
            },
          ),
        ),
      ),
    ),
  );
}

class _GiftAnnouncementBanner extends StatelessWidget {
  const _GiftAnnouncementBanner({
    required this.confirmation,
    required this.soundUnavailable,
  });

  final LiveGiftConfirmed confirmation;
  final bool soundUnavailable;

  @override
  Widget build(BuildContext context) => AreneCard(
    padding: const EdgeInsets.symmetric(
      horizontal: AreneTokens.space12,
      vertical: AreneTokens.space8,
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          confirmation.donorName.trim().isEmpty
              ? '${confirmation.gift.name} reçu'
              : '${confirmation.donorName} offre ${confirmation.gift.name} !',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleSmall
              ?.copyWith(color: AreneColors.ivory, fontWeight: FontWeight.w700),
        ),
        if (soundUnavailable)
          Text(
            'Son momentanément indisponible',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(color: context.palette.secondaryText),
          ),
      ],
    ),
  );
}

class _ReactionToast extends StatelessWidget {
  const _ReactionToast({required this.reaction});

  final LiveReaction reaction;

  @override
  Widget build(BuildContext context) {
    const icons = {
      LiveReaction.fire: Icons.local_fire_department,
      LiveReaction.heartEyes: Icons.favorite,
      LiveReaction.clap: Icons.waving_hand,
      LiveReaction.drum: Icons.music_note,
      LiveReaction.wow: Icons.celebration,
    };
    return Positioned(
      bottom: 150,
      right: AreneTokens.space24,
      child: IgnorePointer(
        child: Icon(
          icons[reaction],
          color: AreneColors.gold,
          size: 40,
          semanticLabel: reaction.name,
        ),
      ),
    );
  }
}
