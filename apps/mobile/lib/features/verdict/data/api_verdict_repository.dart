import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;

import '../../../contracts/events.g.dart' as contracts;
import '../../../core/network/api_failure.dart';
import '../../../core/network/arene_network_client.dart';
import '../../../core/network/token_store.dart';
import '../../duels/domain/duel.dart';
import '../domain/official_verdict.dart';
import '../domain/verdict.dart';
import 'verdict_repository.dart';

class ApiVerdictRepository implements VerdictRepository {
  ApiVerdictRepository(this._clientFuture, {this._tokenStore});

  final Future<AreneNetworkClient> _clientFuture;
  final TokenStore? _tokenStore;

  @override
  Future<VerdictDay> fetchDayVerdicts() async {
    try {
      final client = await _clientFuture;
      final items = <VerdictDayDuel>[];
      String? cursor;
      VerdictDaySummary? summary;
      final seenCursors = <String>{};
      do {
        final queryParameters = <String, Object>{'limit': 50};
        if (cursor != null) queryParameters['cursor'] = cursor;
        final response = await client.dio.get<Map<String, dynamic>>(
          '/verdicts/today',
          queryParameters: queryParameters,
        );
        final data = _requiredMap(
          response.data,
          'La liste des verdicts du jour',
        );
        final rawItems = data['items'];
        if (rawItems is! List) {
          throw const FormatException(
            'La liste des verdicts du jour est invalide.',
          );
        }
        items.addAll(
          rawItems.map(
            (item) => _parseDayDuel(_requiredMap(item, 'Un duel du jour')),
          ),
        );
        summary ??= _parseSummary(
          _requiredMap(data['summary'], 'Le résumé des pronostics'),
        );
        final nextCursor = data['nextCursor'];
        if (nextCursor != null && nextCursor is! String) {
          throw const FormatException(
            'Le curseur des verdicts du jour est invalide.',
          );
        }
        cursor = nextCursor as String?;
        if (cursor != null && !seenCursors.add(cursor)) {
          throw const FormatException(
            'La pagination des verdicts du jour est bloquée.',
          );
        }
      } while (cursor != null);

      return VerdictDay(items: items, summary: summary);
    } on DioException catch (error) {
      throw VerdictRepositoryException(ApiFailure.fromDio(error).message);
    } on ApiFailure catch (error) {
      throw VerdictRepositoryException(error.message);
    } on FormatException catch (error) {
      throw VerdictRepositoryException(error.message);
    }
  }

  @override
  Future<OfficialVerdict> fetchDuelVerdict(String duelId) async {
    try {
      final client = await _clientFuture;
      final response = await client.dio.get<Map<String, dynamic>>(
        '/verdicts/source/duel/${Uri.encodeComponent(duelId)}',
      );
      return _parseVerdict(
        _requiredMap(response.data, 'La réponse du verdict'),
        duelId,
      );
    } on DioException catch (error) {
      throw VerdictRepositoryException(ApiFailure.fromDio(error).message);
    } on ApiFailure catch (error) {
      throw VerdictRepositoryException(error.message);
    } on FormatException catch (error) {
      throw VerdictRepositoryException(error.message);
    }
  }

  @override
  Stream<OfficialVerdict> watchDuelReveal(String duelId) {
    io.Socket? socket;
    late final StreamController<OfficialVerdict> controller;

    Future<void> connect() async {
      try {
        final client = await _clientFuture;
        if (controller.isClosed) return;
        final uri = Uri.parse(client.dio.options.baseUrl);
        final socketUri = Uri(
          scheme: uri.scheme,
          host: uri.host,
          port: uri.hasPort ? uri.port : null,
        );
        final connection = io.io(
          socketUri.toString(),
          io.OptionBuilder()
              .setTransports(['websocket'])
              .enableForceNew()
              .disableAutoConnect()
              .setAuthFn((callback) => _provideSocketAuth(callback, controller))
              .build(),
        );
        socket = connection;
        connection
          ..on('VERDICT_REVEALED', (raw) {
            try {
              final event = contracts.ArenaEvent.fromJson(_jsonObject(raw));
              if (event is! contracts.VerdictRevealed ||
                  event.sourceType != contracts.VerdictSource.duel ||
                  event.sourceId != duelId) {
                return;
              }
              controller.add(_parseRealtimeReveal(event, duelId));
            } on FormatException catch (error) {
              controller.addError(
                VerdictRepositoryException(
                  'L’événement de révélation du verdict est invalide : $error',
                ),
              );
            }
          })
          ..on('connect_error', (error) {
            if (!controller.isClosed) {
              controller.addError(
                VerdictRepositoryException(
                  'Connexion au verdict en temps réel impossible : $error',
                ),
              );
            }
          })
          ..on('disconnect', (reason) {
            if (!controller.isClosed) {
              controller.addError(
                VerdictRepositoryException(
                  'Connexion au verdict interrompue'
                  '${reason == null ? '.' : ' : $reason.'}',
                ),
              );
            }
          })
          ..connect();
      } on Exception catch (error) {
        if (!controller.isClosed) {
          controller.addError(
            VerdictRepositoryException(
              'Connexion au verdict en temps réel impossible : $error',
            ),
          );
        }
      }
    }

    controller = StreamController<OfficialVerdict>(
      onListen: () => unawaited(connect()),
      onCancel: () => socket?.dispose(),
    );
    return controller.stream;
  }

  void _provideSocketAuth(
    void Function(Map auth) callback,
    StreamController<OfficialVerdict> controller,
  ) {
    unawaited(_readSocketAuth(callback, controller));
  }

  Future<void> _readSocketAuth(
    void Function(Map auth) callback,
    StreamController<OfficialVerdict> controller,
  ) async {
    try {
      final token = await _tokenStore?.readAccessToken();
      if (token == null || token.isEmpty) {
        callback({});
        if (!controller.isClosed) {
          controller.addError(
            const VerdictRepositoryException(
              'Connecte-toi pour recevoir le verdict en temps réel.',
            ),
          );
        }
        return;
      }
      callback({'token': token});
    } on Exception catch (error) {
      callback({});
      if (!controller.isClosed) {
        controller.addError(
          VerdictRepositoryException(
            'Lecture de la session impossible : $error',
          ),
        );
      }
    }
  }

  @override
  Future<int> fetchCurrentFlair() async {
    try {
      final client = await _clientFuture;
      final response = await client.dio.get<Map<String, dynamic>>(
        '/glory/profile',
      );
      final data = _requiredMap(response.data, 'Le profil de flair');
      return _integer(data['flair'], 'Le score de flair');
    } on DioException catch (error) {
      throw VerdictRepositoryException(ApiFailure.fromDio(error).message);
    } on ApiFailure catch (error) {
      throw VerdictRepositoryException(error.message);
    } on FormatException catch (error) {
      throw VerdictRepositoryException(error.message);
    }
  }

  static OfficialVerdict _parseVerdict(
    Map<String, Object?> data,
    String duelId,
  ) {
    if (data['sourceType'] != 'duel' || data['sourceId'] != duelId) {
      throw const FormatException(
        'Le verdict reçu ne correspond pas au duel demandé.',
      );
    }
    final revealAt = _dateTime(data['revealAt'], 'L’heure du verdict');
    final duel = data['duel'] == null
        ? null
        : _parseVerdictDuel(
            _requiredMap(data['duel'], 'Le duel de la cérémonie'),
            duelId,
          );
    final myVoteCandidateId = data['myVoteCandidateId'];
    if (myVoteCandidateId != null &&
        (myVoteCandidateId is! String ||
            duel?.candidate(myVoteCandidateId) == null)) {
      throw const FormatException(
        'Le vote personnel ne correspond pas au duel.',
      );
    }
    final decisive = data['isDecisiveVoter'];
    if (decisive != null && decisive is! bool) {
      throw const FormatException('Le statut de voix décisive est invalide.');
    }
    final predictionCorrect = data['predictionCorrect'];
    if (predictionCorrect != null && predictionCorrect is! bool) {
      throw const FormatException('Le statut du pronostic est invalide.');
    }
    final flairEarned = data['flairEarned'];
    if (flairEarned != null && (flairEarned is! int || flairEarned < 0)) {
      throw const FormatException('Le flair gagné est invalide.');
    }
    final badgesEarned = _parseEarnedBadges(data['badgesEarned']);
    switch (data['status']) {
      case 'sealed':
        final sealed = _requiredMap(data['sealed'], 'Le paquet scellé');
        final nonce = _requiredString(sealed['nonce'], 'Le nonce scellé');
        final ciphertext = _requiredString(
          sealed['ciphertext'],
          'Le contenu scellé',
        );
        final authTag = _requiredString(
          sealed['authTag'],
          'La signature scellée',
        );
        return OfficialVerdict(
          status: OfficialVerdictStatus.sealed,
          sourceId: duelId,
          revealAt: revealAt,
          duel: duel,
          sealedNonce: nonce,
          sealedCiphertext: ciphertext,
          sealedAuthTag: authTag,
          myVoteCandidateId: myVoteCandidateId as String?,
          isDecisiveVoter: decisive as bool?,
          predictionCorrect: predictionCorrect as bool?,
          flairEarned: flairEarned as int?,
          badgesEarned: badgesEarned,
        );
      case 'revealed':
        final result = _requiredMap(data['result'], 'Le résultat révélé');
        if (result['sourceType'] != 'duel' || result['sourceId'] != duelId) {
          throw const FormatException(
            'Le résultat reçu ne correspond pas au duel demandé.',
          );
        }
        final candidateAId = _requiredString(
          result['candidateAId'],
          'L’identifiant du camp A',
        );
        final candidateBId = _requiredString(
          result['candidateBId'],
          'L’identifiant du camp B',
        );
        if (candidateAId == candidateBId) {
          throw const FormatException(
            'Les identifiants des candidats du verdict sont identiques.',
          );
        }
        final winnerId = result['winnerId'];
        if (winnerId != null &&
            winnerId != candidateAId &&
            winnerId != candidateBId) {
          throw const FormatException(
            'Le vainqueur reçu ne correspond à aucun candidat.',
          );
        }
        return OfficialVerdict(
          status: OfficialVerdictStatus.revealed,
          sourceId: duelId,
          revealAt: revealAt,
          revealedAt: _dateTime(data['revealedAt'], 'La date de révélation'),
          duel: duel,
          key: _optionalString(data['key'], 'La clé du verdict'),
          candidateAId: candidateAId,
          candidateBId: candidateBId,
          winnerId: winnerId as String?,
          votesA: _integer(result['votesA'], 'Les voix du camp A'),
          votesB: _integer(result['votesB'], 'Les voix du camp B'),
          myVoteCandidateId: myVoteCandidateId as String?,
          isDecisiveVoter: decisive as bool?,
          predictionCorrect: predictionCorrect as bool?,
          flairEarned: flairEarned as int?,
          badgesEarned: badgesEarned,
        );
      default:
        throw const FormatException('Le statut du verdict est invalide.');
    }
  }

  static List<VerdictEarnedBadge> _parseEarnedBadges(Object? value) {
    if (value == null) return const [];
    if (value is! List) {
      throw const FormatException('Les badges gagnés sont invalides.');
    }
    return value
        .map((item) {
          final badge = _requiredMap(item, 'Un badge gagné');
          return VerdictEarnedBadge(
            code: _requiredString(badge['code'], 'Le code du badge'),
            family: _requiredString(badge['family'], 'La famille du badge'),
            name: _requiredString(badge['name'], 'Le nom du badge'),
          );
        })
        .toList(growable: false);
  }

  static VerdictDayDuel _parseDayDuel(Map<String, Object?> data) {
    final sourceId = _requiredString(data['sourceId'], 'L’identifiant du duel');
    if (data['sourceType'] != 'duel') {
      throw const FormatException('Le type du verdict du jour est invalide.');
    }
    final duelData = _requiredMap(data['duel'], 'Le duel du jour');
    if (duelData['id'] != sourceId) {
      throw const FormatException(
        'Le verdict reçu ne correspond pas au duel du jour.',
      );
    }
    final candidates = duelData['candidates'];
    if (candidates is! List || candidates.length != 2) {
      throw const FormatException(
        'Les candidats du duel du jour sont invalides.',
      );
    }
    final candidateA = _parseCandidate(
      _requiredMap(candidates[0], 'Le premier candidat'),
      DuelCamp.a,
    );
    final candidateB = _parseCandidate(
      _requiredMap(candidates[1], 'Le second candidat'),
      DuelCamp.b,
    );
    final status = switch (data['status']) {
      'pending' => VerdictDayStatus.pending,
      'sealed' => VerdictDayStatus.sealed,
      'revealed' => VerdictDayStatus.revealed,
      _ => throw const FormatException(
        'Le statut du verdict du jour est invalide.',
      ),
    };
    final result = data['result'] == null
        ? null
        : _requiredMap(data['result'], 'Le résultat du duel');
    final winnerId = result?['winnerId'];
    if (winnerId != null &&
        winnerId != candidateA.id &&
        winnerId != candidateB.id) {
      throw const FormatException(
        'Le vainqueur ne correspond pas au duel du jour.',
      );
    }
    final myVoteCandidateId = data['myVoteCandidateId'];
    if (myVoteCandidateId != null &&
        myVoteCandidateId != candidateA.id &&
        myVoteCandidateId != candidateB.id) {
      throw const FormatException(
        'Le vote personnel ne correspond pas au duel du jour.',
      );
    }
    return VerdictDayDuel(
      duel: Duel(
        id: sourceId,
        question: _requiredString(duelData['question'], 'La question du duel'),
        category: _requiredString(duelData['category'], 'La catégorie du duel'),
        campA: candidateA,
        campB: candidateB,
        voterCount: 0,
      ),
      votingClosesAt: _dateTime(
        duelData['votingClosesAt'],
        'La fermeture du vote',
      ),
      verdictAt: _dateTime(duelData['verdictAt'], 'L’heure du verdict'),
      status: status,
      winnerId: winnerId as String?,
      myVoteCandidateId: myVoteCandidateId as String?,
    );
  }

  static DuelCandidate _parseCandidate(
    Map<String, Object?> data,
    DuelCamp camp,
  ) {
    if (data['camp'] != (camp == DuelCamp.a ? 'A' : 'B')) {
      throw const FormatException('Le camp du candidat est invalide.');
    }
    final name = _requiredString(data['name'], 'Le nom du candidat');
    final campName = _requiredString(data['campName'], 'Le nom du camp');
    final campColorId = _requiredString(
      data['campColorId'],
      'La couleur du camp',
    );
    if (!const {
      'lagoon',
      'electric_blue',
      'jade',
      'violet',
      'rose',
      'coral',
      'turquoise',
      'citron',
    }.contains(campColorId)) {
      throw const FormatException('La couleur du camp est invalide.');
    }
    final profilePictureUrl = data['profilePictureUrl'];
    final safeProfilePictureUrl = profilePictureUrl == null
        ? null
        : _httpsUrl(profilePictureUrl, 'La photo du candidat');
    final media = data['media'];
    DuelMediaType? mediaType;
    String? imageUrl;
    String? videoUrl;
    if (media != null) {
      final mediaData = _requiredMap(media, 'Le média du candidat');
      mediaType = switch (mediaData['mediaType']) {
        'image' => DuelMediaType.image,
        'video' => DuelMediaType.video,
        _ => throw const FormatException('Le type de média est invalide.'),
      };
      final variants = _requiredMap(
        mediaData['variants'],
        'Les variantes du média',
      );
      final safeVariants = <String, String>{
        for (final entry in variants.entries)
          entry.key: _httpsUrl(entry.value, 'L’adresse du média'),
      };
      if (mediaType == DuelMediaType.image) {
        imageUrl = safeVariants['image'];
        if (imageUrl == null) {
          throw const FormatException('L’adresse de l’image est invalide.');
        }
      } else {
        imageUrl = safeVariants['poster'];
        videoUrl = _preferredVideoUrl(safeVariants);
      }
    }
    return DuelCandidate(
      id: _requiredString(data['id'], 'L’identifiant du candidat'),
      name: name,
      camp: camp,
      campName: campName,
      campColorId: campColorId,
      initial: String.fromCharCode(name.runes.first).toUpperCase(),
      mediaType: mediaType,
      imageUrl: imageUrl,
      posterUrl: imageUrl,
      videoUrl: videoUrl,
      profilePictureUrl: safeProfilePictureUrl,
    );
  }

  static Duel _parseVerdictDuel(Map<String, Object?> data, String duelId) {
    if (data['id'] != duelId) {
      throw const FormatException(
        'Le duel reçu ne correspond pas à la cérémonie demandée.',
      );
    }
    final rawCandidates = data['candidates'];
    if (rawCandidates is! List || rawCandidates.length != 2) {
      throw const FormatException('Les candidats du duel sont invalides.');
    }
    final campA = _parseCandidate(
      _requiredMap(rawCandidates[0], 'Le candidat du camp A'),
      DuelCamp.a,
    );
    final campB = _parseCandidate(
      _requiredMap(rawCandidates[1], 'Le candidat du camp B'),
      DuelCamp.b,
    );
    return Duel(
      id: duelId,
      question: _requiredString(data['question'], 'La question du duel'),
      category: _requiredString(data['category'], 'La catégorie du duel'),
      campA: campA,
      campB: campB,
      voterCount: 0,
      votingClosesAt: _dateTime(data['votingClosesAt'], 'La fermeture du vote'),
    );
  }

  static OfficialVerdict _parseRealtimeReveal(
    contracts.VerdictRevealed event,
    String duelId,
  ) {
    final result = _requiredMap(
      jsonDecode(event.resultJson),
      'Le résultat de l’événement temps réel',
    );
    return _parseVerdict({
      'sourceType': 'duel',
      'sourceId': event.sourceId,
      'status': 'revealed',
      'revealAt': event.revealedAt.toIso8601String(),
      'revealedAt': event.revealedAt.toIso8601String(),
      'key': event.key,
      'result': result,
    }, duelId);
  }

  static Map<String, dynamic> _jsonObject(Object? value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) {
      return value.map<String, dynamic>((key, value) {
        if (key is! String) {
          throw const FormatException('L’événement temps réel est invalide.');
        }
        return MapEntry(key, value);
      });
    }
    throw const FormatException('L’événement temps réel est invalide.');
  }

  static String? _optionalString(Object? value, String label) {
    if (value == null) return null;
    return _requiredString(value, label);
  }

  static String _httpsUrl(Object? value, String label) {
    final url = _requiredString(value, label);
    final uri = Uri.tryParse(url);
    if (uri == null || uri.scheme != 'https' || !uri.hasAuthority) {
      throw FormatException('$label n’est pas sécurisée.');
    }
    return url;
  }

  static String? _preferredVideoUrl(Map<String, String> variants) {
    final videoVariants =
        variants.entries
            .where((entry) => RegExp(r'^\d+p$').hasMatch(entry.key))
            .toList()
          ..sort((left, right) {
            final leftResolution = int.parse(
              left.key.substring(0, left.key.length - 1),
            );
            final rightResolution = int.parse(
              right.key.substring(0, right.key.length - 1),
            );
            return leftResolution.compareTo(rightResolution);
          });
    return videoVariants.isEmpty ? null : videoVariants.first.value;
  }

  static VerdictDaySummary _parseSummary(Map<String, Object?> data) =>
      VerdictDaySummary(
        correctPredictions: _integer(
          data['correctPredictions'],
          'Les pronostics justes',
        ),
        totalPredictions: _integer(
          data['totalPredictions'],
          'Le nombre de pronostics',
        ),
        flairEarned: _integer(data['flairEarned'], 'Le flair gagné'),
        text: _requiredString(data['text'], 'Le résumé des pronostics'),
      );

  static Map<String, Object?> _requiredMap(Object? value, String label) {
    if (value is! Map) throw FormatException('$label est invalide.');
    return value.map<String, Object?>((key, value) {
      if (key is! String) throw FormatException('$label est invalide.');
      return MapEntry(key, value);
    });
  }

  static String _requiredString(Object? value, String label) {
    if (value is! String || value.trim().isEmpty) {
      throw FormatException('$label est invalide.');
    }
    return value;
  }

  static int _integer(Object? value, String label) {
    if (value is int && value >= 0) return value;
    throw FormatException('$label est invalide.');
  }

  static DateTime _dateTime(Object? value, String label) {
    final date = value is String ? DateTime.tryParse(value) : null;
    if (date == null) throw FormatException('$label est invalide.');
    return date.toLocal();
  }
}
