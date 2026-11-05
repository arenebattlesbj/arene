import 'dart:math';

import 'package:arene_api_client/arene_api_client.dart';
import 'package:dio/dio.dart';

import '../../../core/network/api_failure.dart';
import '../../../core/network/arene_network_client.dart';
import '../domain/duel.dart';
import '../domain/vote_state.dart';
import 'duel_repository.dart';
import 'feed_repository.dart';

class ApiDuelRepository
    implements
        PaginatedDuelRepository,
        FeedRepository,
        FeedViewRepository,
        DuelPredictionRepository {
  ApiDuelRepository(this._clientFuture);

  final Future<AreneNetworkClient> _clientFuture;
  final Map<String, ({String candidateId, String key})> _voteKeys = {};
  final Set<String> _acceptedVotes = {};

  @override
  Future<List<Duel>> fetchDuels() async {
    final page = await fetchDuelsPage(null);
    return page.items;
  }

  @override
  Future<DuelPage> fetchDuelsPage(String? cursor) async {
    try {
      final client = await _clientFuture;
      final queryParameters = <String, Object?>{'limit': 10};
      if (cursor != null) queryParameters['cursor'] = cursor;
      final response = await client.dio.get<Map<String, dynamic>>(
        '/duels',
        queryParameters: queryParameters,
      );
      final data = _requiredMap(response.data, 'La réponse des duels');
      final items = data['items'];
      if (items is! List<Object?>) {
        throw const FormatException('La liste des duels est invalide.');
      }
      final nextCursor = data['nextCursor'];
      if (nextCursor != null && nextCursor is! String) {
        throw const FormatException('Le curseur des duels est invalide.');
      }
      return DuelPage(
        items: List.unmodifiable(
          items.map((item) => _duel(_requiredMap(item, 'Un duel'))),
        ),
        nextCursor: nextCursor as String?,
      );
    } on DioException catch (error) {
      throw DuelRepositoryException(ApiFailure.fromDio(error).message);
    } on ApiFailure catch (error) {
      throw DuelRepositoryException(error.message);
    } on FormatException catch (error) {
      throw DuelRepositoryException(error.message);
    }
  }

  @override
  Future<VoteReceipt> submitVote(String duelId, String candidateId) async {
    if (_acceptedVotes.contains(duelId)) {
      throw const DuelRepositoryException('Tu as déjà voté pour ce duel.');
    }
    final previous = _voteKeys[duelId];
    final key = previous != null && previous.candidateId == candidateId
        ? previous.key
        : _newIdempotencyKey();
    _voteKeys[duelId] = (candidateId: candidateId, key: key);

    try {
      final client = await _clientFuture;
      final response = await client.api
          .getDuelsQuotidiensApi()
          .duelsControllerVote(
            id: duelId,
            idempotencyKey: key,
            voteDto: VoteDto(candidateId: candidateId),
          );
      final data = response.data;
      if (data == null ||
          data.duelId != duelId ||
          data.selectedCandidateId != candidateId) {
        throw const FormatException(
          'La confirmation du vote ne correspond pas au duel choisi.',
        );
      }
      final number = _integer(data.receipt['number'], 'Le numéro du reçu');
      final time = _dateTime(data.receipt['time'], 'L’heure du reçu');
      final trend = _requiredMap(data.trend, 'La tendance du vote');
      final campA = _percentage(trend['campAPercentage']);
      final campB = _percentage(trend['campBPercentage']);
      if ((campA + campB - 100).abs() > 1) {
        throw const FormatException(
          'Les pourcentages de tendance sont incohérents.',
        );
      }
      _voteKeys.remove(duelId);
      _acceptedVotes.add(duelId);
      return VoteReceipt(
        time: _beninTime(time),
        number: number,
        campAPercentage: campA,
        campBPercentage: campB,
      );
    } on DioException catch (error) {
      throw DuelRepositoryException(ApiFailure.fromDio(error).message);
    } on ApiFailure catch (error) {
      throw DuelRepositoryException(error.message);
    } on FormatException catch (error) {
      throw DuelRepositoryException(error.message);
    }
  }

  @override
  Future<void> submitPrediction(String duelId, String candidateId) async {
    try {
      final client = await _clientFuture;
      final response = await client.dio.post<Map<String, dynamic>>(
        '/duels/${Uri.encodeComponent(duelId)}/pronostics',
        data: {'candidateId': candidateId},
      );
      final data = _requiredMap(response.data, 'La confirmation du pronostic');
      if (data['duelId'] != duelId ||
          data['candidateId'] != candidateId ||
          data['recorded'] != true) {
        throw const FormatException(
          'La confirmation du pronostic ne correspond pas au choix envoyé.',
        );
      }
    } on DioException catch (error) {
      throw DuelRepositoryException(ApiFailure.fromDio(error).message);
    } on ApiFailure catch (error) {
      throw DuelRepositoryException(error.message);
    } on FormatException catch (error) {
      throw DuelRepositoryException(error.message);
    }
  }

  @override
  Future<int> countNewPosts(DateTime after) async {
    try {
      final client = await _clientFuture;
      final response = await client.dio.get<Map<String, dynamic>>(
        '/posts/nouveautes',
        queryParameters: {'apres': after.toUtc().toIso8601String()},
      );
      final data = _requiredMap(
        response.data,
        'La réponse du compteur de nouveautés',
      );
      final count = data['count'];
      if (count is! int || count < 0 || count > 99) {
        throw const FormatException('Le nombre de nouveautés est invalide.');
      }
      return count;
    } on DioException catch (error) {
      throw FeedRepositoryException(ApiFailure.fromDio(error).message);
    } on ApiFailure catch (error) {
      throw FeedRepositoryException(error.message);
    } on FormatException catch (error) {
      throw FeedRepositoryException(error.message);
    }
  }

  @override
  Future<FeedPage> page(
    String? cursor, {
    FeedMode mode = FeedMode.forYou,
  }) async {
    try {
      final client = await _clientFuture;
      final queryParameters = <String, Object?>{'limit': 10};
      if (cursor != null) queryParameters['cursor'] = cursor;
      queryParameters['mode'] = mode.queryValue;
      final response = await client.dio.get<Map<String, dynamic>>(
        '/feed',
        queryParameters: queryParameters,
      );
      final data = _requiredMap(response.data, 'La réponse du fil');
      final rawItems = data['items'];
      if (rawItems is! List<Object?>) {
        throw const FormatException('La liste du fil est invalide.');
      }
      final nextCursor = data['nextCursor'];
      if (nextCursor != null && nextCursor is! String) {
        throw const FormatException('Le curseur du fil est invalide.');
      }
      final items = <FeedEntry>[];
      for (final item in rawItems) {
        final entry = _requiredMap(item, 'Un élément du fil');
        final id = _requiredString(entry['id'], 'L’identifiant du fil');
        final createdAt = _dateTime(
          entry['createdAt'],
          'La date de l’élément du fil',
        );
        final type = _requiredString(entry['type'], 'Le type du fil');
        final content = _requiredMap(entry['content'], 'Le contenu du fil');
        final sponsored = entry['sponsored'];
        if (sponsored is! bool) {
          throw const FormatException('Le statut sponsorisé est invalide.');
        }
        final sponsorBrandName = entry['sponsorBrandName'];
        if (sponsorBrandName != null && sponsorBrandName is! String) {
          throw const FormatException('La marque sponsorisée est invalide.');
        }
        if (sponsored &&
            (sponsorBrandName is! String || sponsorBrandName.trim().isEmpty)) {
          throw const FormatException(
            'La marque du contenu sponsorisé est invalide.',
          );
        }
        if (type == 'live' || type == 'ceremony') {
          if (sponsored) {
            throw const FormatException(
              'Un direct ou une cérémonie ne peut pas être sponsorisé ici.',
            );
          }
          items.add(
            FeedEntry(
              id: id,
              type: type == 'live' ? FeedItemType.live : FeedItemType.ceremony,
              serverContent: content,
              createdAt: createdAt,
            ),
          );
          continue;
        }
        if (type == 'duel') {
          final duel = _duel(content);
          if (duel.id != id) {
            throw const FormatException(
              'Le duel ne correspond pas à son élément de fil.',
            );
          }
          items.add(
            FeedEntry(
              id: id,
              type: sponsored ? FeedItemType.sponsorise : FeedItemType.duel,
              duel: duel,
              serverContent: content,
              sponsorBrandName: sponsorBrandName as String?,
              createdAt: createdAt,
            ),
          );
          continue;
        }
        if (type == 'publication') {
          _validatePublication(id, content);
          if (sponsored) {
            throw const FormatException(
              'Une publication ne peut pas être sponsorisée ici.',
            );
          }
          items.add(
            FeedEntry(
              id: id,
              type: FeedItemType.publication,
              serverContent: content,
              createdAt: createdAt,
            ),
          );
          continue;
        }
        throw FormatException(
          'Type de contenu du fil non pris en charge : $type.',
        );
      }
      final trendingCreators = _feedCreators(data['trendingCreators']);
      final trendingHashtags = _feedHashtags(data['trendingHashtags']);
      final suggestedCreators = _feedCreators(data['suggestedCreators']);
      final remainingDuelsToVote = data['remainingDuelsToVote'] ?? 0;
      final verdictsAvailable = data['verdictsAvailable'] ?? false;
      if (remainingDuelsToVote is! int || remainingDuelsToVote < 0) {
        throw const FormatException(
          'Le nombre de duels restant à voter est invalide.',
        );
      }
      if (verdictsAvailable is! bool) {
        throw const FormatException(
          'La disponibilité des verdicts est invalide.',
        );
      }
      return FeedPage(
        items: List.unmodifiable(items),
        nextCursor: nextCursor as String?,
        trendingCreators: trendingCreators,
        trendingHashtags: trendingHashtags,
        suggestedCreators: suggestedCreators,
        remainingDuelsToVote: remainingDuelsToVote,
        verdictsAvailable: verdictsAvailable,
      );
    } on DioException catch (error) {
      throw FeedRepositoryException(ApiFailure.fromDio(error).message);
    } on ApiFailure catch (error) {
      throw FeedRepositoryException(error.message);
    } on FormatException catch (error) {
      throw FeedRepositoryException(error.message);
    }
  }

  static List<FeedCreator> _feedCreators(Object? raw) {
    if (raw == null) return const [];
    if (raw is! List<Object?>) {
      throw const FormatException(
        'La liste des créateurs du fil est invalide.',
      );
    }
    return List.unmodifiable(
      raw.map((item) {
        final creator = _requiredMap(item, 'Un créateur du fil');
        final avatarUrl = creator['avatarUrl'];
        final campName = creator['campName'];
        final campColorId = creator['campColorId'];
        if (avatarUrl != null && avatarUrl is! String) {
          throw const FormatException('La photo du créateur est invalide.');
        }
        if ((campName != null && campName is! String) ||
            (campColorId != null && campColorId is! String)) {
          throw const FormatException('Le camp du créateur est invalide.');
        }
        return FeedCreator(
          id: _requiredString(creator['id'], 'L’identifiant du créateur'),
          name: _requiredString(creator['name'], 'Le nom du créateur'),
          followers: _integer(creator['followers'], 'Le nombre d’abonnés'),
          avatarUrl: avatarUrl as String?,
          campName: campName as String?,
          campColorId: campColorId as String?,
        );
      }),
    );
  }

  static List<FeedHashtag> _feedHashtags(Object? raw) {
    if (raw == null) return const [];
    if (raw is! List<Object?>) {
      throw const FormatException('La liste des hashtags est invalide.');
    }
    return List.unmodifiable(
      raw.map((item) {
        final hashtag = _requiredMap(item, 'Un hashtag du fil');
        return FeedHashtag(
          tag: _requiredString(hashtag['tag'], 'Le hashtag'),
          uses: _integer(hashtag['uses'], 'Le nombre d’utilisations'),
        );
      }),
    );
  }

  @override
  Future<void> recordViewed(List<String> postIds) async {
    if (postIds.isEmpty) return;
    try {
      final client = await _clientFuture;
      await client.dio.post<Map<String, dynamic>>(
        '/feed/views',
        data: {'postIds': postIds},
        options: Options(headers: {'idempotency-key': _newIdempotencyKey()}),
      );
    } on DioException catch (error) {
      throw FeedRepositoryException(ApiFailure.fromDio(error).message);
    } on ApiFailure catch (error) {
      throw FeedRepositoryException(error.message);
    }
  }

  static Duel _duel(Map<String, Object?> data) {
    final id = _requiredString(data['id'], 'L’identifiant du duel');
    final question = _requiredString(data['question'], 'La question du duel');
    final category = _requiredString(data['category'], 'La catégorie du duel');
    final voterCount = _integer(data['voterCount'], 'Le nombre de votants');
    final state = _requiredString(data['state'], 'L’état du duel');
    if (!const {'scheduled', 'open', 'closed'}.contains(state)) {
      throw const FormatException('L’état du duel est invalide.');
    }
    final candidates = data['candidates'];
    if (candidates is! List<Object?> || candidates.length != 2) {
      throw const FormatException('Les deux candidats du duel sont requis.');
    }
    final first = _candidate(
      _requiredMap(candidates[0], 'Le premier candidat'),
    );
    final second = _candidate(
      _requiredMap(candidates[1], 'Le second candidat'),
    );
    if (first.camp != DuelCamp.a ||
        second.camp != DuelCamp.b ||
        first.id == second.id) {
      throw const FormatException(
        'Les camps ou les identifiants des candidats sont invalides.',
      );
    }

    _dateTime(data['verdictAt'], 'L’heure du verdict');
    final votingClosesData = data['votingClosesAt'];
    final votingClosesAt = votingClosesData == null
        ? null
        : _dateTime(votingClosesData, 'L’heure de fermeture du vote');
    DuelLaunchedBy? launchedBy;
    if (data['launchedBy'] != null) {
      final launchedByData = _requiredMap(
        data['launchedBy'],
        'Le lanceur du duel',
      );
      final isArene = launchedByData['isArene'];
      if (isArene is! bool) {
        throw const FormatException('Le type du lanceur du duel est invalide.');
      }
      launchedBy = DuelLaunchedBy(
        name: _requiredString(launchedByData['name'], 'Le nom du lanceur'),
        isArene: isArene,
      );
    }
    final selected = data['selectedCandidateId'];
    if (selected != null && selected is! String) {
      throw const FormatException('Le vote enregistré est invalide.');
    }
    if (selected != null && first.id != selected && second.id != selected) {
      throw const FormatException(
        'Le vote enregistré ne correspond à aucun candidat.',
      );
    }
    final pronosticCandidateId = data['pronosticCandidateId'];
    if (pronosticCandidateId != null && pronosticCandidateId is! String) {
      throw const FormatException('Le pronostic enregistré est invalide.');
    }
    if (pronosticCandidateId != null &&
        first.id != pronosticCandidateId &&
        second.id != pronosticCandidateId) {
      throw const FormatException(
        'Le pronostic enregistré ne correspond à aucun candidat.',
      );
    }
    final trend = data['trend'];
    if (trend != null && selected == null) {
      throw const FormatException(
        'Une tendance ne peut être fournie avant le vote personnel.',
      );
    }
    final parsedTrend = trend == null
        ? null
        : _trend(_requiredMap(trend, 'La tendance'));

    return Duel(
      id: id,
      question: question,
      category: category,
      campA: first,
      campB: second,
      voterCount: voterCount,
      verdictTime: '21 h',
      votingClosesAt: votingClosesAt,
      launchedBy: launchedBy,
      selectedCandidateId: selected as String?,
      pronosticCandidateId: pronosticCandidateId as String?,
      predictionAvailable: state == 'open',
      trend: parsedTrend,
    );
  }

  static DuelCandidate _candidate(Map<String, Object?> data) {
    final id = _requiredString(data['id'], 'L’identifiant du candidat');
    final name = _requiredString(data['name'], 'Le nom du candidat');
    final campName = _requiredString(data['campName'], 'Le nom du camp');
    final campColorId = _requiredString(
      data['campColorId'],
      'La couleur du camp',
    );
    final profilePictureUrl = data['profilePictureUrl'];
    final profilePictureUri = profilePictureUrl is String
        ? Uri.tryParse(profilePictureUrl)
        : null;
    if (profilePictureUrl != null &&
        (profilePictureUrl is! String ||
            profilePictureUrl.isEmpty ||
            profilePictureUri == null ||
            profilePictureUri.scheme != 'https' ||
            !profilePictureUri.hasAuthority)) {
      throw const FormatException('La photo du profil est invalide.');
    }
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
    final camp = switch (data['camp']) {
      'A' => DuelCamp.a,
      'B' => DuelCamp.b,
      _ => throw const FormatException('Le camp du candidat est invalide.'),
    };
    final media = data['media'];
    DuelMediaType? duelMediaType;
    String? imageUrl;
    String? videoUrl;
    if (media != null) {
      final mediaData = _requiredMap(media, 'Le média du candidat');
      final mediaType = _requiredString(
        mediaData['mediaType'],
        'Le type de média',
      );
      duelMediaType = switch (mediaType) {
        'image' => DuelMediaType.image,
        'video' => DuelMediaType.video,
        _ => throw const FormatException('Le type de média est invalide.'),
      };
      final variants = _requiredMap(
        mediaData['variants'],
        'Les variantes du média',
      );
      final signedVariants = <String, String>{};
      for (final entry in variants.entries) {
        final url = entry.value;
        if (url is! String) {
          throw const FormatException('L’adresse du média est invalide.');
        }
        final uri = Uri.tryParse(url);
        if (uri == null || uri.scheme != 'https' || !uri.hasAuthority) {
          throw const FormatException(
            'L’adresse du média n’est pas sécurisée.',
          );
        }
        signedVariants[entry.key] = url;
      }
      if (duelMediaType == DuelMediaType.image) {
        imageUrl = signedVariants['image'];
        if (imageUrl == null) {
          throw const FormatException('L’adresse de l’image est invalide.');
        }
      } else {
        videoUrl = _preferredVideoUrl(signedVariants);
        final poster = signedVariants['poster'];
        if (poster != null) imageUrl = poster;
      }
    }
    final firstRune = name.runes.first;
    return DuelCandidate(
      id: id,
      name: name,
      camp: camp,
      campName: campName,
      campColorId: campColorId,
      initial: String.fromCharCode(firstRune).toUpperCase(),
      mediaType: duelMediaType,
      imageUrl: imageUrl,
      posterUrl: imageUrl,
      videoUrl: videoUrl,
      profilePictureUrl: profilePictureUrl as String?,
    );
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

  static DuelTrend _trend(Map<String, Object?> data) {
    final campA = _percentage(data['campAPercentage']);
    final campB = _percentage(data['campBPercentage']);
    if ((campA + campB - 100).abs() > 1) {
      throw const FormatException(
        'Les pourcentages de tendance sont incohérents.',
      );
    }
    return DuelTrend(campAPercentage: campA, campBPercentage: campB);
  }

  static void _validatePublication(String id, Map<String, Object?> data) {
    if (_requiredString(data['id'], 'L’identifiant de la publication') != id) {
      throw const FormatException(
        'La publication ne correspond pas à son élément de fil.',
      );
    }
    _requiredString(data['ownerId'], 'Le propriétaire de la publication');
    _requiredString(data['ownerName'], 'Le nom de l’auteur de la publication');
    if (data['ownerFollowed'] is! bool ||
        data['ownerVerified'] is! bool ||
        data['isMine'] is! bool) {
      throw const FormatException(
        'Les informations sur l’auteur de la publication sont invalides.',
      );
    }
    _dateTime(data['createdAt'], 'La date de publication');
    if (data['status'] != 'published' ||
        !const {'public', 'followers'}.contains(data['visibility'])) {
      throw const FormatException('L’état de publication est invalide.');
    }
    final body = data['body'];
    if (body != null && body is! String) {
      throw const FormatException('Le texte de la publication est invalide.');
    }
    final media = data['media'];
    if (media is! List<Object?>) {
      throw const FormatException(
        'Les médias de la publication sont invalides.',
      );
    }
    if ((body as String?)?.trim().isEmpty != false && media.isEmpty) {
      throw const FormatException('La publication ne contient aucun contenu.');
    }
  }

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
    if (value is num &&
        value.isFinite &&
        value >= 0 &&
        value == value.roundToDouble()) {
      return value.toInt();
    }
    if (value is String) {
      final parsed = int.tryParse(value);
      if (parsed != null && parsed >= 0) return parsed;
    }
    throw FormatException('$label est invalide.');
  }

  static int _percentage(Object? value) {
    final parsed = _integer(value, 'Un pourcentage');
    if (parsed > 100) {
      throw const FormatException('Un pourcentage est hors limites.');
    }
    return parsed;
  }

  static DateTime _dateTime(Object? value, String label) {
    final date = value is DateTime
        ? value
        : value is String
        ? DateTime.tryParse(value)
        : null;
    if (date == null) throw FormatException('$label est invalide.');
    return date.toLocal();
  }

  static String _beninTime(DateTime value) {
    final benin = value.toUtc().add(const Duration(hours: 1));
    return '${benin.hour.toString().padLeft(2, '0')} h ${benin.minute.toString().padLeft(2, '0')}';
  }

  static String _newIdempotencyKey() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final hex = bytes
        .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
        .join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
  }
}
