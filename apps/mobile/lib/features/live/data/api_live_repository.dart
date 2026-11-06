import 'dart:async';

import 'package:arene_api_client/arene_api_client.dart'
    show GiftSendDto, GiftSendDtoSideEnum;
import 'package:socket_io_client/socket_io_client.dart' as io;

import '../../../contracts/events.g.dart' as contracts;
import '../../../core/network/arene_network_client.dart';
import '../../../core/network/token_store.dart';
import '../../duels/duels.dart' show DuelCamp;
import '../domain/live_battle.dart';
import 'live_repository.dart';
import 'live_video_session.dart';

export 'live_repository.dart' show LiveRepositoryException;

class ApiLiveRepository implements LiveRepository {
  ApiLiveRepository({
    required this.client,
    required this.tokenStore,
    required Map<String, LiveGift> giftCatalog,
  }) : giftCatalog = Map.unmodifiable(giftCatalog);

  final Future<AreneNetworkClient> client;
  final TokenStore tokenStore;
  final Map<String, LiveGift> giftCatalog;
  final Map<String, _LiveConnection> _connections = {};
  var _disposed = false;

  @override
  Stream<LiveEvent> watchEvents(String battleId) {
    if (_disposed) {
      return Stream.error(
        const LiveRepositoryException('Le dépôt du direct est fermé.'),
      );
    }
    return _connections
        .putIfAbsent(
          battleId,
          () => _LiveConnection(
            battleId: battleId,
            client: client,
            tokenStore: tokenStore,
            giftCatalog: giftCatalog,
          ),
        )
        .events;
  }

  @override
  Future<void> leaveBattle(String battleId) async {
    final connection = _connections.remove(battleId);
    if (connection != null) await connection.leave();
  }

  @override
  Future<LiveVideoAccess> requestVideoAccess(String battleId) async {
    final apiClient = await client;
    try {
      final response = await apiClient.api
          .getBataillesApi()
          .battlesControllerIssueVideoToken(id: battleId);
      final token = response.data;
      if (token == null) {
        throw const LiveRepositoryException(
          'Le serveur n’a pas fourni de jeton vidéo.',
        );
      }
      return LiveVideoAccess(
        appId: token.appId,
        channelName: token.channelName,
        userAccount: token.userAccount,
        token: token.token,
        isPublisher: token.role.value == 'publisher',
      );
    } on LiveRepositoryException {
      rethrow;
    } on Exception catch (error) {
      throw LiveRepositoryException(
        'Le serveur a refusé l’accès vidéo : $error',
      );
    }
  }

  @override
  Future<LiveBattleParticipants?> liveParticipants(String battleId) async {
    final apiClient = await client;
    try {
      final response = await apiClient.api
          .getBataillesApi()
          .battlesControllerListLive();
      final battle = response.data
          ?.where((item) => item.id == battleId)
          .firstOrNull;
      if (battle == null) return null;
      return LiveBattleParticipants(
        creatorAId: battle.campA.creatorId,
        creatorBId: battle.campB.creatorId,
        creatorAAvatarUrl: battle.campA.avatarUrl,
        creatorBAvatarUrl: battle.campB.avatarUrl,
      );
    } on Exception catch (error) {
      throw LiveRepositoryException(
        'Impossible de charger les créateurs du direct : $error',
      );
    }
  }

  @override
  Future<bool> remindMe(String battleId) async {
    final apiClient = await client;
    try {
      final response = await apiClient.api
          .getBataillesApi()
          .battlesControllerAddReminder(id: battleId);
      final reminded = response.data?.reminded;
      if (reminded == null) {
        throw const LiveRepositoryException(
          'Le serveur n’a pas confirmé le rappel.',
        );
      }
      return reminded;
    } on LiveRepositoryException {
      rethrow;
    } on Exception catch (error) {
      throw LiveRepositoryException('Le serveur a refusé le rappel : $error');
    }
  }

  @override
  Future<void> sendDrum(String battleId, DuelCamp camp) =>
      _connectionFor(battleId).sendDrum(camp);

  @override
  Future<void> sendGift(
    String battleId,
    LiveGift gift,
    DuelCamp camp, {
    required String idempotencyKey,
  }) => _sendGift(battleId, gift, camp, idempotencyKey);

  Future<void> _sendGift(
    String battleId,
    LiveGift gift,
    DuelCamp camp,
    String idempotencyKey,
  ) async {
    _connectionFor(battleId);
    final apiClient = await client;
    try {
      final response = await apiClient.api
          .getBataillesApi()
          .battlesControllerSendGiftFromInventory(
            id: battleId,
            giftSendDto: GiftSendDto(
              giftId: gift.id,
              side: camp == DuelCamp.a
                  ? GiftSendDtoSideEnum.A
                  : GiftSendDtoSideEnum.B,
              idempotencyKey: idempotencyKey,
            ),
          );
      if (response.data == null) {
        throw const LiveRepositoryException(
          'Le serveur n’a pas confirmé le cadeau.',
        );
      }
    } on LiveRepositoryException {
      rethrow;
    } on Exception catch (error) {
      throw LiveRepositoryException('Le serveur a refusé le cadeau : $error');
    }
  }

  @override
  Future<void> sendReaction(String battleId, LiveReaction reaction) =>
      _connectionFor(battleId).sendReaction(reaction);

  @override
  Future<void> castVote(String battleId, DuelCamp camp) =>
      _connectionFor(battleId).castVote(camp);

  @override
  Future<void> markWatching(String battleId, DuelCamp camp) =>
      _connectionFor(battleId).markWatching(camp);

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    for (final connection in _connections.values) {
      unawaited(connection.leave());
    }
    _connections.clear();
  }

  _LiveConnection _connectionFor(String battleId) {
    if (_disposed) {
      throw const LiveRepositoryException('Le dépôt du direct est fermé.');
    }
    final connection = _connections[battleId];
    if (connection == null || !connection.joined) {
      throw const LiveRepositoryException(
        'Le direct n’est pas encore connecté au serveur.',
      );
    }
    return connection;
  }
}

void requireLiveActionAccepted(
  Object? raw, {
  required String resultKey,
  required String action,
}) {
  final response = _asJsonObject(raw);
  if (response[resultKey] != true) {
    throw LiveRepositoryException(
      '$action refusé par le serveur (${response['reason'] ?? 'réponse invalide'}).',
    );
  }
}

class LiveEventSequencer {
  LiveEventSequencer({
    required this.battleId,
    required this.onEvent,
    required this.onGap,
    int initialSeq = 0,
  }) : _lastSeq = initialSeq;

  final String battleId;
  final void Function(contracts.ArenaEvent event, {required bool replay})
  onEvent;
  final void Function() onGap;
  final Map<int, _SequencedOfficialEvent> _pending = {};
  var _gapRequested = false;
  int _lastSeq;

  int get lastSeq => _lastSeq;

  void add(contracts.ArenaEvent event, {bool replay = false}) {
    if (event case contracts.OfficialEvent()) {
      if (event.battleId != battleId) {
        throw FormatException(
          'Événement reçu pour une autre bataille : ${event.battleId}',
        );
      }
      if (event.seq <= _lastSeq) return;
      if (event.seq > _lastSeq + 1) {
        _pending.putIfAbsent(
          event.seq,
          () => _SequencedOfficialEvent(event, isReplay: replay),
        );
        _requestGapRecovery();
        return;
      }
      _applyOfficial(event, isReplay: replay);
      _drainPending();
      return;
    }

    if (event case contracts.EphemeralEvent()) {
      if (event.battleId != battleId) {
        throw FormatException(
          'Événement reçu pour une autre bataille : ${event.battleId}',
        );
      }
      onEvent(event, replay: false);
      return;
    }

    throw FormatException(
      'Événement incompatible avec un direct : ${event.type}',
    );
  }

  void addReplay(Iterable<contracts.OfficialEvent> events) {
    for (final event in events) {
      add(event, replay: true);
    }
  }

  void _applyOfficial(contracts.OfficialEvent event, {required bool isReplay}) {
    onEvent(event, replay: isReplay);
    _lastSeq = event.seq;
  }

  void _drainPending() {
    while (true) {
      final next = _pending.remove(_lastSeq + 1);
      if (next == null) break;
      _applyOfficial(next.event, isReplay: next.isReplay);
    }
    if (_pending.isEmpty) _gapRequested = false;
  }

  void _requestGapRecovery() {
    if (_gapRequested) return;
    _gapRequested = true;
    onGap();
  }
}

class _SequencedOfficialEvent {
  const _SequencedOfficialEvent(this.event, {required this.isReplay});

  final contracts.OfficialEvent event;
  final bool isReplay;
}

class _LiveConnection {
  _LiveConnection({
    required this.battleId,
    required this.client,
    required this.tokenStore,
    required this.giftCatalog,
  }) {
    _sequencer = LiveEventSequencer(
      battleId: battleId,
      onEvent: _handleArenaEvent,
      onGap: _requestJoin,
    );
    _events = StreamController<LiveEvent>(
      onListen: _connect,
      onCancel: () => unawaited(leave()),
    );
  }

  static const _ackTimeout = Duration(seconds: 8);

  final String battleId;
  final Future<AreneNetworkClient> client;
  final TokenStore tokenStore;
  final Map<String, LiveGift> giftCatalog;
  late final LiveEventSequencer _sequencer;
  late final StreamController<LiveEvent> _events;
  io.Socket? _socket;
  var joined = false;
  var _disposed = false;
  var _joining = false;
  var _joinAgain = false;
  Future<void>? _leaveFuture;

  Stream<LiveEvent> get events => _events.stream;

  void _connect() {
    unawaited(_openSocket());
  }

  Future<void> _openSocket() async {
    try {
      final apiClient = await client;
      if (_disposed) return;
      final uri = Uri.parse(apiClient.dio.options.baseUrl);
      final socketUri = Uri(
        scheme: uri.scheme,
        host: uri.host,
        port: uri.hasPort ? uri.port : null,
      );
      final socket = io.io(
        socketUri.toString(),
        io.OptionBuilder()
            .setTransports(['websocket'])
            .enableForceNew()
            .disableAutoConnect()
            .setAuthFn(_provideSocketAuth)
            .build(),
      );
      _socket = socket;
      socket
        ..on('connect', (_) {
          if (_disposed) return;
          _requestJoin();
        })
        ..on('disconnect', (reason) {
          joined = false;
          if (!_disposed) {
            _addEvent(const LiveConnectionChanged(false));
            _addError(
              LiveRepositoryException(
                'Connexion au direct interrompue${reason == null ? '' : ' : $reason'}.',
              ),
            );
          }
        })
        ..on('connect_error', (error) {
          if (!_disposed) {
            _addEvent(const LiveConnectionChanged(false));
            _addError(
              LiveRepositoryException(
                'Connexion au serveur du direct impossible : $error',
              ),
            );
          }
        })
        ..on('event', _receiveServerEvent)
        ..connect();
    } on Exception catch (error, stackTrace) {
      _addError(
        LiveRepositoryException('Connexion au direct impossible : $error'),
        stackTrace,
      );
    }
  }

  void _provideSocketAuth(void Function(Map auth) callback) {
    unawaited(_readSocketAuth(callback));
  }

  Future<void> _readSocketAuth(void Function(Map auth) callback) async {
    try {
      final token = await tokenStore.readAccessToken();
      if (token == null || token.isEmpty) {
        callback({});
        _addError(
          const LiveRepositoryException(
            'Connecte-toi pour voter et soutenir un camp.',
          ),
        );
        return;
      }
      callback({'token': token});
    } on Exception catch (error, stackTrace) {
      callback({});
      _addError(
        LiveRepositoryException('Lecture de la session impossible : $error'),
        stackTrace,
      );
    }
  }

  void _receiveServerEvent(dynamic raw) {
    try {
      final event = contracts.ArenaEvent.fromJson(_asJsonObject(raw));
      _sequencer.add(event);
    } on Exception catch (error, stackTrace) {
      _addError(
        LiveRepositoryException('Événement du direct invalide : $error'),
        stackTrace,
      );
    }
  }

  void _requestJoin() {
    if (_disposed || _socket?.connected != true) return;
    if (_joining) {
      _joinAgain = true;
      return;
    }
    unawaited(_joinAndResynchronize());
  }

  Future<void> _joinAndResynchronize() async {
    _joining = true;
    try {
      do {
        _joinAgain = false;
        try {
          final response = _asJsonObject(
            await _emitWithAck('battle:join', {
              'battleId': battleId,
              'lastSeq': _sequencer.lastSeq,
            }),
          );
          if (response['ok'] != true) {
            throw LiveRepositoryException(
              'Impossible de rejoindre le direct (${response['reason'] ?? 'réponse invalide'}).',
            );
          }
          final events = response['events'];
          if (events is! List) {
            throw const LiveRepositoryException(
              'Le serveur a renvoyé un historique de direct invalide.',
            );
          }
          final replayedEvents = <contracts.OfficialEvent>[];
          for (final value in events) {
            final event = contracts.ArenaEvent.fromJson(_asJsonObject(value));
            if (event is! contracts.OfficialEvent) {
              throw const LiveRepositoryException(
                'L’historique contient un événement non numéroté.',
              );
            }
            replayedEvents.add(event);
          }
          _sequencer.addReplay(replayedEvents);
          joined = true;
          _addEvent(const LiveConnectionChanged(true));
        } on Exception catch (error, stackTrace) {
          joined = false;
          _addEvent(const LiveConnectionChanged(false));
          _addError(
            error is LiveRepositoryException
                ? error
                : LiveRepositoryException(
                    'Synchronisation du direct échouée : $error',
                  ),
            stackTrace,
          );
        }
      } while (_joinAgain && !_disposed && _socket?.connected == true);
    } finally {
      _joining = false;
    }
  }

  Future<void> sendDrum(DuelCamp camp) async {
    _ensureJoined();
    _socket!.emit('battle:drum', {
      'battleId': battleId,
      'side': _sideValue(camp),
    });
  }

  Future<void> markWatching(DuelCamp camp) async {
    _ensureJoined();
    final response = _asJsonObject(
      await _emitWithAck('battle:watching', {
        'battleId': battleId,
        'side': _sideValue(camp),
      }),
    );
    requireLiveActionAccepted(
      response,
      resultKey: 'ok',
      action: 'Présence au passage',
    );
  }

  Future<void> sendReaction(LiveReaction reaction) async {
    _ensureJoined();
    final response = _asJsonObject(
      await _emitWithAck('battle:reaction', {
        'battleId': battleId,
        'reaction': _reactionValue(reaction),
      }),
    );
    requireLiveActionAccepted(response, resultKey: 'ok', action: 'Réaction');
  }

  Future<void> castVote(DuelCamp camp) async {
    _ensureJoined();
    final response = _asJsonObject(
      await _emitWithAck('battle:vote', {
        'battleId': battleId,
        'side': _sideValue(camp),
      }),
    );
    requireLiveActionAccepted(response, resultKey: 'accepted', action: 'Vote');
    _addEvent(LiveVoteRegistered(camp: camp, voterCount: 0));
  }

  Future<void> leave() => _leaveFuture ??= _leaveImpl();

  Future<void> _leaveImpl() async {
    if (_disposed) return;
    try {
      if (joined && _socket?.connected == true) {
        final response = await _emitWithAck('battle:leave', {
          'battleId': battleId,
        });
        requireLiveActionAccepted(
          response,
          resultKey: 'ok',
          action: 'Déconnexion',
        );
      }
    } on Exception catch (error, stackTrace) {
      _addError(
        LiveRepositoryException('Déconnexion du direct incomplète : $error'),
        stackTrace,
      );
    } finally {
      _disposed = true;
      joined = false;
      final socket = _socket;
      _socket = null;
      socket?.dispose();
      if (!_events.isClosed) await _events.close();
    }
  }

  void _ensureJoined() {
    if (_disposed || !joined || _socket?.connected != true) {
      throw const LiveRepositoryException(
        'Le direct n’est pas connecté au serveur.',
      );
    }
  }

  Future<Object?> _emitWithAck(String event, Map<String, Object?> data) {
    final socket = _socket;
    if (_disposed || socket?.connected != true) {
      return Future.error(
        const LiveRepositoryException('Connexion au serveur indisponible.'),
      );
    }
    final completer = Completer<Object?>();
    final timer = Timer(_ackTimeout, () {
      if (!completer.isCompleted) {
        completer.completeError(
          LiveRepositoryException('Le serveur n’a pas répondu à $event.'),
        );
      }
    });
    socket!.emitWithAck(
      event,
      data,
      ack: (dynamic response) {
        if (completer.isCompleted) return;
        timer.cancel();
        completer.complete(response);
      },
    );
    return completer.future;
  }

  void _handleArenaEvent(contracts.ArenaEvent event, {required bool replay}) {
    switch (event) {
      case contracts.BattleConfigured():
        _addEvent(
          LiveCampIdentitiesConfigured(
            creatorAName: event.creatorAName,
            campAName: event.creatorACampName,
            campAColorId: event.creatorACampColorId.value,
            creatorBName: event.creatorBName,
            campBName: event.creatorBCampName,
            campBColorId: event.creatorBCampColorId.value,
          ),
        );
      case contracts.BattleStatusChanged():
        _addEvent(
          LiveBattleStatusChanged(
            isLive: event.status == contracts.BattleStatus.live,
          ),
        );
      case contracts.RoundStarted():
        _addEvent(LiveRoundStarted(event.round));
      case contracts.PerformanceStarted():
        _addEvent(
          LivePassageStarted(
            round: event.round,
            activeCamp: event.side == contracts.Side.a
                ? DuelCamp.a
                : DuelCamp.b,
            remainingSeconds: 0,
            spectatorCount: 0,
            scoreA: 0,
            scoreB: 0,
            hasAudienceCount: false,
            revealScores: false,
          ),
        );
      case contracts.VoteOpened():
        _addEvent(const LiveVoteOpened(voterCount: 0, secondsLeft: 0));
      case contracts.VoteClosed():
        _addEvent(const LiveVoteClosed());
      case contracts.RoundRevealed():
        _addEvent(
          LiveScoresRevealed(scoreA: event.scoreA, scoreB: event.scoreB),
        );
      case contracts.MomentTriggered():
        if (event.moment == contracts.Moment.truth) {
          _addEvent(const LiveTruthMomentReached());
        }
      case contracts.BattleEnded():
        _addEvent(
          LiveScoresRevealed(scoreA: event.pointsA, scoreB: event.pointsB),
        );
        _addEvent(const LiveBattleStatusChanged(isLive: false));
      case contracts.GiftConfirmed():
        final gift = _giftForEvent(event);
        _addEvent(
          LiveGiftConfirmed(
            gift: gift,
            camp: event.side == contracts.Side.a ? DuelCamp.a : DuelCamp.b,
            confirmation: event.seq,
            donorName: event.donorName,
            isHistorical: replay,
          ),
        );
      case contracts.EnergyTick():
        _addEvent(
          LiveEnergyTick(
            camp: DuelCamp.a,
            percentage: (event.energyA / 100).round(),
          ),
        );
        _addEvent(
          LiveEnergyTick(
            camp: DuelCamp.b,
            percentage: (event.energyB / 100).round(),
          ),
        );
      case contracts.AudienceCount():
        _addEvent(LiveAudienceChanged(event.viewers));
      case contracts.Reaction():
        _addEvent(
          LiveReactionSent(
            reaction: _liveReaction(event.reaction),
            confirmation: event.at.microsecondsSinceEpoch,
          ),
        );
      default:
        break;
    }
  }

  LiveGift _giftForEvent(contracts.GiftConfirmed event) {
    final catalogGift =
        giftCatalog[event.itemCode] ?? giftCatalog[event.giftId];
    return LiveGift(
      id: event.giftId,
      name: catalogGift?.name ?? event.itemCode,
      image: catalogGift?.image,
      priceFcfa: catalogGift?.priceFcfa ?? 0,
      energyGain: event.energyGain,
      isSponsorGift: catalogGift?.isSponsorGift ?? false,
      lightsUpArena: catalogGift?.lightsUpArena ?? false,
    );
  }

  void _addEvent(LiveEvent event) {
    if (!_disposed && !_events.isClosed) _events.add(event);
  }

  void _addError(Object error, [StackTrace? stackTrace]) {
    if (!_disposed && !_events.isClosed) {
      _events.addError(error, stackTrace);
    }
  }
}

Map<String, dynamic> _asJsonObject(Object? value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) {
    final result = <String, dynamic>{};
    for (final entry in value.entries) {
      if (entry.key is! String) {
        throw const FormatException('Clé de réponse serveur invalide.');
      }
      result[entry.key as String] = entry.value;
    }
    return result;
  }
  throw const FormatException('Réponse serveur invalide.');
}

String _sideValue(DuelCamp camp) => camp == DuelCamp.a ? 'A' : 'B';

String _reactionValue(LiveReaction reaction) => switch (reaction) {
  LiveReaction.fire => 'FIRE',
  LiveReaction.heartEyes => 'HEART_EYES',
  LiveReaction.clap => 'CLAP',
  LiveReaction.drum => 'DRUM',
  LiveReaction.wow => 'WOW',
};

LiveReaction _liveReaction(contracts.BattleReaction reaction) =>
    switch (reaction) {
      contracts.BattleReaction.fire => LiveReaction.fire,
      contracts.BattleReaction.heartEyes => LiveReaction.heartEyes,
      contracts.BattleReaction.clap => LiveReaction.clap,
      contracts.BattleReaction.drum => LiveReaction.drum,
      contracts.BattleReaction.wow => LiveReaction.wow,
    };
