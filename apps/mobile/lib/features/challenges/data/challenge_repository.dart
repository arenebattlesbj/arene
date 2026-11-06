import 'dart:math';

import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/network/api_failure.dart';
import '../../../core/network/arene_network_client.dart';
import '../domain/challenge.dart';

abstract interface class ChallengeRepository {
  Future<DailyChallenges> fetchDailyChallenges();

  Future<ChallengeWeeklyCamp?> fetchCurrentCamp();

  Future<ChallengeCamp?> fetchJoinedCamp();

  Future<void> joinCamp(ChallengeCamp camp);

  Future<String> createShareLink();

  Future<bool> openShareLink(String token);

  Future<String> uploadMedia(
    XFile file, {
    void Function(int sent, int total)? onProgress,
  });

  Future<void> submitChallenge(
    ActiveChallenge challenge, {
    required List<String> mediaIds,
    String? body,
  });

  Future<ChallengeEntries> fetchEntries(String challengeId);

  Future<bool> voteForEntry(String challengeId, String submissionId);

  Future<List<ChallengeWinner>> fetchWinners(String challengeId);
}

class ApiChallengeRepository implements ChallengeRepository {
  ApiChallengeRepository(this._clientFuture, {Dio? storageDio})
    : _storageDio = storageDio ?? Dio();

  final Future<AreneNetworkClient> _clientFuture;
  final Dio _storageDio;

  @override
  Future<DailyChallenges> fetchDailyChallenges() async {
    try {
      final client = await _clientFuture;
      final results = await Future.wait([
        client.dio.get<Map<String, dynamic>>('/challenges/daily'),
        client.dio.get<Object?>('/challenges/active'),
      ]);
      final data = _requiredMap(results[0].data, 'Les quêtes du jour');
      final questsValue = data['quests'];
      if (questsValue is! List<Object?>) {
        throw const FormatException('La liste des quêtes est invalide.');
      }
      final quests = questsValue
          .map((item) => _quest(_requiredMap(item, 'Une quête')))
          .toList(growable: false);
      final active = _activeChallenges(results[1].data);
      final flash = active.where((item) => item.kind == 'flash').firstOrNull;
      final sunday = active
          .where((item) => item.kind == 'sunday_photo')
          .firstOrNull;
      return DailyChallenges(
        flash: flash == null
            ? null
            : FlashChallenge(
                id: flash.id,
                title: flash.title,
                category: 'Défi flash',
                endsAt: flash.phase == 'submission'
                    ? flash.submissionEndsAt
                    : flash.endsAt,
                submissionEndsAt: flash.submissionEndsAt,
                votingStartsAt: flash.votingStartsAt,
                phase: flash.phase,
                mediaUrl: flash.mediaUrl,
              ),
        quests: List.unmodifiable(quests),
        activityDay: _optionalString(data['activityDay']),
        completedQuestCount: _optionalInt(data['completedCount']) ?? 0,
        freezeAvailableAfterAllQuests:
            data['freezeAvailableAfterAllQuests'] == true,
        streakDays: _optionalInt(data['streakDays']),
        streakHistory: _optionalBoolList(data['streakHistory']),
        freezeCount: _optionalInt(data['freezeCount']),
        sundayTheme: sunday?.theme,
        activeChallenges: List.unmodifiable(active),
        sundayChallenge: sunday,
        isServerData: true,
      );
    } on DioException catch (error) {
      throw ChallengeRepositoryException(ApiFailure.fromDio(error).message);
    } on ApiFailure catch (error) {
      throw ChallengeRepositoryException(error.message);
    } on FormatException catch (error) {
      throw ChallengeRepositoryException(error.message);
    }
  }

  @override
  Future<ChallengeWeeklyCamp?> fetchCurrentCamp() async {
    try {
      final client = await _clientFuture;
      final response = await client.dio.get<Map<String, dynamic>>(
        '/challenges/camps/current',
      );
      if (response.data == null) return null;
      final data = _requiredMap(response.data, 'Le camp hebdomadaire');
      final weekStart = data['weekStart'];
      if (weekStart is! String) {
        throw const FormatException('La semaine du camp est invalide.');
      }
      return _weeklyCamp(data, weekStart);
    } on DioException catch (error) {
      if (error.response?.statusCode == 404) return null;
      throw ChallengeRepositoryException(ApiFailure.fromDio(error).message);
    } on ApiFailure catch (error) {
      throw ChallengeRepositoryException(error.message);
    } on FormatException catch (error) {
      throw ChallengeRepositoryException(error.message);
    }
  }

  @override
  Future<ChallengeCamp?> fetchJoinedCamp() async {
    final camp = await fetchCurrentCamp();
    return switch (camp?.selectedSide) {
      'A' => ChallengeCamp.afrobeats,
      'B' => ChallengeCamp.zinli,
      _ => null,
    };
  }

  @override
  Future<void> joinCamp(ChallengeCamp camp) async {
    final currentCamp = await fetchCurrentCamp();
    if (currentCamp == null) {
      throw const ChallengeRepositoryException(
        'Aucun camp n’est disponible cette semaine.',
      );
    }
    final weekStart = currentCamp.weekStart;
    final side = camp == ChallengeCamp.afrobeats ? 'A' : 'B';
    try {
      final client = await _clientFuture;
      final response = await client.dio.post<Map<String, dynamic>>(
        '/challenges/camps/$weekStart/join',
        data: {'side': side},
        options: Options(headers: {'idempotency-key': _newKey()}),
      );
      final data = _requiredMap(response.data, 'La confirmation du camp');
      if (data['selectedSide'] != side) {
        throw const FormatException(
          'La confirmation ne correspond pas au camp choisi.',
        );
      }
    } on DioException catch (error) {
      throw ChallengeRepositoryException(ApiFailure.fromDio(error).message);
    } on ApiFailure catch (error) {
      throw ChallengeRepositoryException(error.message);
    } on FormatException catch (error) {
      throw ChallengeRepositoryException(error.message);
    }
  }

  @override
  Future<String> createShareLink() async {
    try {
      final client = await _clientFuture;
      final response = await client.dio.post<Map<String, dynamic>>(
        '/challenges/shares',
        options: Options(headers: {'idempotency-key': _newKey()}),
      );
      final data = _requiredMap(response.data, 'Le lien de partage');
      final token = data['token'];
      if (token is! String || token.length < 32) {
        throw const FormatException('Le lien de partage est invalide.');
      }
      final serverAddress = Uri.tryParse(client.dio.options.baseUrl);
      if (serverAddress == null ||
          !serverAddress.hasAuthority ||
          !const {'http', 'https'}.contains(serverAddress.scheme)) {
        throw const FormatException(
          'L’adresse publique du serveur est invalide.',
        );
      }
      return serverAddress
          .replace(path: '/defis', queryParameters: {'partage': token})
          .toString();
    } on DioException catch (error) {
      throw ChallengeRepositoryException(ApiFailure.fromDio(error).message);
    } on ApiFailure catch (error) {
      throw ChallengeRepositoryException(error.message);
    } on FormatException catch (error) {
      throw ChallengeRepositoryException(error.message);
    }
  }

  @override
  Future<bool> openShareLink(String token) async {
    try {
      final client = await _clientFuture;
      final response = await client.dio.post<Map<String, dynamic>>(
        '/challenges/shares/open',
        data: {'token': token},
        options: Options(headers: {'idempotency-key': _newKey()}),
      );
      final recorded = response.data?['recorded'];
      if (recorded is! bool) {
        throw const FormatException('La confirmation du partage est invalide.');
      }
      return recorded;
    } on DioException catch (error) {
      throw ChallengeRepositoryException(ApiFailure.fromDio(error).message);
    } on ApiFailure catch (error) {
      throw ChallengeRepositoryException(error.message);
    } on FormatException catch (error) {
      throw ChallengeRepositoryException(error.message);
    }
  }

  @override
  Future<String> uploadMedia(
    XFile file, {
    void Function(int sent, int total)? onProgress,
  }) async {
    final details = _mediaDetails(file.name);
    final size = await file.length();
    final maxSize = details.mediaType == 'image'
        ? 10 * 1024 * 1024
        : 100 * 1024 * 1024;
    if (size == 0 || size > maxSize) {
      throw ChallengeRepositoryException(
        details.mediaType == 'image'
            ? 'La photo doit peser au maximum 10 Mo.'
            : 'La vidéo doit peser au maximum 100 Mo.',
      );
    }
    try {
      final client = await _clientFuture;
      final response = await client.dio.post<Map<String, dynamic>>(
        '/media/uploads',
        data: {
          'mediaType': details.mediaType,
          'contentType': details.contentType,
          'sizeBytes': size,
        },
        options: Options(headers: {'idempotency-key': _newKey()}),
      );
      final data = _requiredMap(response.data, 'Le téléversement');
      final mediaId = _string(data['mediaId'], 'Le média');
      final uploadUrl = _secureUrl(data['uploadUrl'], 'Le média');
      final headers = _stringMap(data['headers'], 'Les en-têtes du média');
      if (data['status'] != 'uploading') {
        throw const FormatException('Le téléversement n’a pas pu commencer.');
      }
      await _storageDio.put<void>(
        uploadUrl.toString(),
        data: file.openRead(),
        options: Options(
          headers: {...headers, Headers.contentLengthHeader: size},
          contentType: details.contentType,
        ),
        onSendProgress: onProgress,
      );
      final completed = await client.dio.post<Map<String, dynamic>>(
        '/media/$mediaId/complete',
        options: Options(headers: {'idempotency-key': _newKey()}),
      );
      if (completed.data?['mediaId'] != mediaId ||
          completed.data?['status'] is! String) {
        throw const FormatException('Le téléversement n’a pas été confirmé.');
      }
      return mediaId;
    } on DioException catch (error) {
      throw ChallengeRepositoryException(ApiFailure.fromDio(error).message);
    } on ApiFailure catch (error) {
      throw ChallengeRepositoryException(error.message);
    } on FormatException catch (error) {
      throw ChallengeRepositoryException(error.message);
    }
  }

  @override
  Future<void> submitChallenge(
    ActiveChallenge challenge, {
    required List<String> mediaIds,
    String? body,
  }) async {
    try {
      final client = await _clientFuture;
      for (final mediaId in mediaIds) {
        await _waitUntilReady(client, mediaId);
      }
      await client.dio.post<Map<String, dynamic>>(
        '/challenges/${challenge.id}/submissions',
        data: {'mediaIds': mediaIds, 'body': ?body},
        options: Options(headers: {'idempotency-key': _newKey()}),
      );
    } on DioException catch (error) {
      final failure = ApiFailure.fromDio(error);
      throw ChallengeRepositoryException(
        failure.statusCode == 409
            ? 'Les réponses sont fermées.'
            : failure.message,
        submissionClosed: failure.statusCode == 409,
      );
    } on ApiFailure catch (error) {
      throw ChallengeRepositoryException(error.message);
    }
  }

  @override
  Future<ChallengeEntries> fetchEntries(String challengeId) async {
    try {
      final client = await _clientFuture;
      final response = await client.dio.get<Object?>(
        '/challenges/$challengeId/entries',
      );
      if (response.data is! Map) {
        throw const FormatException('Les réponses au défi sont invalides.');
      }
      final data = _requiredMap(response.data, 'Les réponses au défi');
      final items = data['items'];
      final votedSubmissionId = data['votedSubmissionId'];
      if (items is! List<Object?> ||
          (votedSubmissionId != null && votedSubmissionId is! String)) {
        throw const FormatException('Les réponses au défi sont invalides.');
      }
      return ChallengeEntries(
        items: List.unmodifiable(items.map(_entry)),
        votedSubmissionId: votedSubmissionId as String?,
      );
    } on DioException catch (error) {
      throw ChallengeRepositoryException(ApiFailure.fromDio(error).message);
    } on ApiFailure catch (error) {
      throw ChallengeRepositoryException(error.message);
    } on FormatException catch (error) {
      throw ChallengeRepositoryException(error.message);
    }
  }

  @override
  Future<bool> voteForEntry(String challengeId, String submissionId) async {
    try {
      final client = await _clientFuture;
      final response = await client.dio.post<Map<String, dynamic>>(
        '/challenges/$challengeId/votes',
        data: {'submissionId': submissionId},
        options: Options(headers: {'idempotency-key': _newKey()}),
      );
      final recorded = response.data?['recorded'];
      if (recorded is! bool) {
        throw const FormatException('La confirmation du vote est invalide.');
      }
      return recorded;
    } on DioException catch (error) {
      throw ChallengeRepositoryException(ApiFailure.fromDio(error).message);
    } on ApiFailure catch (error) {
      throw ChallengeRepositoryException(error.message);
    } on FormatException catch (error) {
      throw ChallengeRepositoryException(error.message);
    }
  }

  @override
  Future<List<ChallengeWinner>> fetchWinners(String challengeId) async {
    try {
      final client = await _clientFuture;
      final response = await client.dio.get<Object?>(
        '/challenges/$challengeId/winners',
      );
      if (response.data is! List<Object?>) {
        throw const FormatException('Les résultats du défi sont invalides.');
      }
      return List.unmodifiable(
        (response.data! as List<Object?>).map((value) {
          final data = _requiredMap(value, 'Un résultat');
          if (data['submissionId'] is! String ||
              data['postId'] is! String ||
              data['votes'] is! int) {
            throw const FormatException('Un résultat du défi est invalide.');
          }
          return ChallengeWinner(
            submissionId: data['submissionId'] as String,
            postId: data['postId'] as String,
            votes: data['votes'] as int,
            entry: _entry({
              'submissionId': data['submissionId'],
              'post': data['post'],
            }),
          );
        }),
      );
    } on DioException catch (error) {
      throw ChallengeRepositoryException(ApiFailure.fromDio(error).message);
    } on ApiFailure catch (error) {
      throw ChallengeRepositoryException(error.message);
    } on FormatException catch (error) {
      throw ChallengeRepositoryException(error.message);
    }
  }

  Future<void> _waitUntilReady(
    AreneNetworkClient client,
    String mediaId,
  ) async {
    for (var attempt = 0; attempt < 3; attempt += 1) {
      final response = await client.dio.get<Map<String, dynamic>>(
        '/media/$mediaId',
      );
      final data = _requiredMap(response.data, 'L’état du média');
      if (data['mediaId'] != mediaId) {
        throw const FormatException('L’état du média est invalide.');
      }
      switch (data['status']) {
        case 'ready':
          return;
        case 'queued':
        case 'processing':
          if (attempt < 2) {
            await Future<void>.delayed(const Duration(seconds: 1));
            break;
          }
          throw const ChallengeRepositoryException(
            'Ta réponse est en préparation. Tu pourras reprendre l’envoi dans un instant.',
            canResume: true,
          );
        case 'pending_moderation':
          throw const ChallengeRepositoryException(
            'Ta réponse est encore en préparation. Réessaie dans un instant.',
            canResume: true,
          );
        case 'rejected':
          throw const ChallengeRepositoryException(
            'Cette photo ou vidéo ne peut pas être publiée.',
          );
        default:
          throw const ChallengeRepositoryException(
            'Le média n’a pas pu être préparé. Réessaie avec un autre fichier.',
          );
      }
    }
  }
}

class ChallengeRepositoryException implements Exception {
  const ChallengeRepositoryException(
    this.message, {
    this.canResume = false,
    this.submissionClosed = false,
  });

  final String message;
  final bool canResume;
  final bool submissionClosed;

  @override
  String toString() => message;
}

DailyQuest _quest(Map<String, Object?> data) {
  const labels = {
    'vote': ('Voter', 'assets/images/icones/vote.webp'),
    'prediction': ('Pronostiquer', 'assets/images/icones/flair.webp'),
    'share_open': ('Partager', 'assets/images/icones/defi-flash.webp'),
  };
  final kind = data['kind'];
  final progress = data['progress'];
  final goal = data['goal'];
  if (kind is! String ||
      !labels.containsKey(kind) ||
      progress is! int ||
      goal is! int ||
      progress < 0 ||
      goal < 1 ||
      progress > goal ||
      data['completed'] is! bool ||
      data['completed'] != (progress >= goal)) {
    throw const FormatException('Les données d’une quête sont invalides.');
  }
  final (label, icon) = labels[kind]!;
  return DailyQuest(label: label, completed: progress, total: goal, icon: icon);
}

ChallengeWeeklyCamp _weeklyCamp(Map<String, dynamic> data, String weekStart) {
  if (data['weekStart'] != weekStart ||
      data['nameA'] is! String ||
      data['nameB'] is! String ||
      data['membersA'] is! int ||
      data['membersB'] is! int ||
      (data['selectedSide'] != null &&
          data['selectedSide'] != 'A' &&
          data['selectedSide'] != 'B') ||
      (data['winnerSide'] != null &&
          data['winnerSide'] != 'A' &&
          data['winnerSide'] != 'B') ||
      data['votesA'] is! int ||
      data['votesB'] is! int ||
      data['startsAt'] is! String ||
      data['endsAt'] is! String) {
    throw const FormatException(
      'Les données du camp hebdomadaire sont invalides.',
    );
  }
  final startsAt = DateTime.tryParse(data['startsAt'] as String);
  final endsAt = DateTime.tryParse(data['endsAt'] as String);
  if (startsAt == null || endsAt == null || startsAt.compareTo(endsAt) >= 0) {
    throw const FormatException(
      'Les dates du camp hebdomadaire sont invalides.',
    );
  }
  return ChallengeWeeklyCamp(
    weekStart: weekStart,
    nameA: data['nameA'] as String,
    nameB: data['nameB'] as String,
    membersA: data['membersA'] as int,
    membersB: data['membersB'] as int,
    votesA: data['votesA'] as int,
    votesB: data['votesB'] as int,
    selectedSide: data['selectedSide'] as String?,
    winnerSide: data['winnerSide'] as String?,
    startsAt: startsAt,
    endsAt: endsAt,
  );
}

List<ActiveChallenge> _activeChallenges(Object? value) {
  if (value is! List<Object?>) {
    throw const FormatException('La liste des défis est invalide.');
  }
  return value
      .map((item) {
        final data = _requiredMap(item, 'Un défi');
        final id = data['id'];
        final kind = data['kind'];
        final title = data['title'];
        final theme = data['theme'];
        final startsAt = data['startsAt'];
        final endsAt = data['endsAt'];
        final submissionEndsAt = data['submissionEndsAt'];
        final votingStartsAt = data['votingStartsAt'];
        final phase = data['phase'];
        final mediaUrl = data['mediaUrl'];
        if (id is! String ||
            kind is! String ||
            !const {'flash', 'sunday_photo'}.contains(kind) ||
            title is! String ||
            theme is! String ||
            startsAt is! String ||
            endsAt is! String ||
            submissionEndsAt is! String ||
            votingStartsAt is! String ||
            (mediaUrl != null && mediaUrl is! String) ||
            !const {'submission', 'voting', 'results'}.contains(phase)) {
          throw const FormatException('Les données d’un défi sont invalides.');
        }
        if (mediaUrl != null) _secureUrl(mediaUrl, 'Le média du défi');
        final parsedStart = DateTime.tryParse(startsAt);
        final parsedEnd = DateTime.tryParse(endsAt);
        final parsedSubmissionEnd = DateTime.tryParse(submissionEndsAt);
        final parsedVoteStart = DateTime.tryParse(votingStartsAt);
        if (parsedStart == null ||
            parsedEnd == null ||
            parsedSubmissionEnd == null ||
            parsedVoteStart == null ||
            parsedStart.compareTo(parsedEnd) >= 0 ||
            parsedSubmissionEnd.isBefore(parsedStart) ||
            parsedSubmissionEnd.isAfter(parsedEnd) ||
            parsedVoteStart.compareTo(parsedSubmissionEnd) != 0) {
          throw const FormatException('La période d’un défi est invalide.');
        }
        return ActiveChallenge(
          id: id,
          kind: kind,
          title: title,
          theme: theme,
          startsAt: parsedStart,
          endsAt: parsedEnd,
          submissionEndsAt: parsedSubmissionEnd,
          votingStartsAt: parsedVoteStart,
          phase: phase as String,
          mediaUrl: mediaUrl as String?,
        );
      })
      .toList(growable: false);
}

Map<String, Object?> _requiredMap(Object? value, String label) {
  if (value is! Map) throw FormatException('$label est invalide.');
  return value.map<String, Object?>((key, item) {
    if (key is! String) throw FormatException('$label est invalide.');
    return MapEntry(key, item);
  });
}

ChallengeEntry _entry(Object? value) {
  final data = _requiredMap(value, 'Une réponse au défi');
  final post = _requiredMap(data['post'], 'La publication de la réponse');
  final mediaValue = post['media'];
  if (data['submissionId'] is! String ||
      post['ownerName'] is! String ||
      (post['body'] != null && post['body'] is! String) ||
      mediaValue is! List<Object?> ||
      mediaValue.isEmpty) {
    throw const FormatException('Une réponse au défi est incomplète.');
  }
  final media = _requiredMap(mediaValue.first, 'Le média de la réponse');
  final variants = _stringMap(media['variants'], 'Les variantes du média');
  final url =
      variants['image'] ??
      variants['thumbnail'] ??
      variants['preview'] ??
      variants.values.firstOrNull;
  if (media['mediaType'] is! String || url == null) {
    throw const FormatException('Le média de la réponse est invalide.');
  }
  _secureUrl(url, 'Le média de la réponse');
  return ChallengeEntry(
    id: data['submissionId'] as String,
    ownerName: post['ownerName'] as String,
    mediaUrl: url,
    mediaType: media['mediaType'] as String,
    body: post['body'] as String? ?? '',
    canVote: data['canVote'] is bool ? data['canVote'] as bool : true,
  );
}

Map<String, String> _stringMap(Object? value, String label) {
  if (value is! Map) throw FormatException('$label est invalide.');
  final result = <String, String>{};
  for (final entry in value.entries) {
    if (entry.key is! String || entry.value is! String) {
      throw FormatException('$label est invalide.');
    }
    result[entry.key as String] = entry.value as String;
  }
  return result;
}

Uri _secureUrl(Object? value, String label) {
  if (value is! String) throw FormatException('$label est invalide.');
  final uri = Uri.tryParse(value);
  if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
    throw FormatException('$label est invalide.');
  }
  return uri;
}

String _string(Object? value, String label) {
  if (value is! String || value.isEmpty) {
    throw FormatException('$label est invalide.');
  }
  return value;
}

int? _optionalInt(Object? value) {
  if (value == null) return null;
  if (value is! int || value < 0) {
    throw const FormatException('Un compteur de défi est invalide.');
  }
  return value;
}

List<bool>? _optionalBoolList(Object? value) {
  if (value == null) return null;
  if (value is! List<Object?> ||
      value.length != 7 ||
      value.any((item) => item is! bool)) {
    throw const FormatException('L’historique de série est invalide.');
  }
  return value.cast<bool>();
}

String? _optionalString(Object? value) {
  if (value == null) return null;
  if (value is! String) {
    throw const FormatException('Une date de défi est invalide.');
  }
  return value;
}

({String mediaType, String contentType}) _mediaDetails(String name) {
  return switch (name.split('.').last.toLowerCase()) {
    'jpg' || 'jpeg' => (mediaType: 'image', contentType: 'image/jpeg'),
    'png' => (mediaType: 'image', contentType: 'image/png'),
    'webp' => (mediaType: 'image', contentType: 'image/webp'),
    'mp4' => (mediaType: 'video', contentType: 'video/mp4'),
    'mov' => (mediaType: 'video', contentType: 'video/quicktime'),
    _ => throw const ChallengeRepositoryException(
      'Choisis une photo JPG, PNG ou WebP, ou une vidéo MP4 ou MOV.',
    ),
  };
}

String _newKey() {
  final random = Random.secure();
  final bytes = List<int>.generate(16, (_) => random.nextInt(256));
  bytes[6] = (bytes[6] & 0x0f) | 0x40;
  bytes[8] = (bytes[8] & 0x3f) | 0x80;
  final hex = bytes.map((byte) => byte.toRadixString(16).padLeft(2, '0'));
  final value = hex.join();
  return '${value.substring(0, 8)}-${value.substring(8, 12)}-'
      '${value.substring(12, 16)}-${value.substring(16, 20)}-'
      '${value.substring(20)}';
}
