import 'dart:math';

import 'package:arene_api_client/arene_api_client.dart';
import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/design/arene_images.dart';
import '../../../core/network/api_failure.dart';
import '../../../core/network/arene_network_client.dart';
import '../domain/profile.dart';

abstract interface class ProfileRepository {
  Future<UserProfile> fetchMyProfile();

  Future<CreatorProfile?> fetchCreator(String id);

  Future<CreatorProfile> setFollowing(String id, bool isFollowing);

  Future<void> chooseTitle(EarnedTitle title);

  Future<void> respondToJuryInvitation(
    String invitationId, {
    required bool accept,
  });

  Future<UserProfile> updateCampIdentity({
    required String campName,
    required String campColorId,
  });

  Future<ProfileMediaUpdate> updateProfileMedia({XFile? avatar, XFile? cover});
}

class ProfileMediaUpdate {
  const ProfileMediaUpdate({
    required this.profile,
    this.avatarMediaId,
    this.coverMediaId,
  });

  final UserProfile profile;
  final String? avatarMediaId;
  final String? coverMediaId;
}

class ProfileRepositoryException implements Exception {
  const ProfileRepositoryException(this.message);

  final String message;

  @override
  String toString() => message;
}

class ApiProfileRepository implements ProfileRepository {
  ApiProfileRepository(this._clientFuture);

  final Future<AreneNetworkClient> _clientFuture;

  @override
  Future<UserProfile> fetchMyProfile() async {
    try {
      final client = await _clientFuture;
      final response = await client.api.getProfilsApi().profilesControllerMe();
      final profile = response.data;
      if (profile == null) {
        throw const FormatException('Le serveur n’a pas renvoyé le profil.');
      }
      final glory = await client.api
          .getGloireEtFlairApi()
          .gloryControllerProfile();
      final gloryProfile = glory.data;
      if (gloryProfile == null) {
        throw const FormatException('Le serveur n’a pas renvoyé la gloire.');
      }
      return _userProfile(profile, gloryProfile);
    } on DioException catch (error) {
      throw ProfileRepositoryException(ApiFailure.fromDio(error).message);
    } on ApiFailure catch (error) {
      throw ProfileRepositoryException(error.message);
    } on FormatException catch (error) {
      throw ProfileRepositoryException(error.message);
    }
  }

  @override
  Future<CreatorProfile?> fetchCreator(String id) async {
    try {
      final client = await _clientFuture;
      final response = await client.api.getProfilsApi().profilesControllerById(
        id: id,
      );
      final profile = response.data;
      if (profile == null) {
        throw const FormatException('Le serveur n’a pas renvoyé le profil.');
      }
      return _creatorProfile(profile);
    } on DioException catch (error) {
      if (error.response?.statusCode == 404) return null;
      throw ProfileRepositoryException(ApiFailure.fromDio(error).message);
    } on ApiFailure catch (error) {
      throw ProfileRepositoryException(error.message);
    } on FormatException catch (error) {
      throw ProfileRepositoryException(error.message);
    }
  }

  @override
  Future<CreatorProfile> setFollowing(String id, bool isFollowing) async {
    try {
      final client = await _clientFuture;
      final response = isFollowing
          ? await client.api.getProfilsApi().profilesControllerFollow(id: id)
          : await client.api.getProfilsApi().profilesControllerUnfollow(id: id);
      final profile = response.data;
      if (profile == null ||
          profile.id != id ||
          profile.isFollowing != isFollowing) {
        throw const FormatException(
          'La confirmation d’abonnement ne correspond pas au profil.',
        );
      }
      return _creatorProfile(profile);
    } on DioException catch (error) {
      throw ProfileRepositoryException(ApiFailure.fromDio(error).message);
    } on ApiFailure catch (error) {
      throw ProfileRepositoryException(error.message);
    } on FormatException catch (error) {
      throw ProfileRepositoryException(error.message);
    }
  }

  @override
  Future<void> chooseTitle(EarnedTitle title) async {
    final code = title.code;
    if (code == null || code.isEmpty) {
      throw const ProfileRepositoryException(
        'Ce titre ne peut pas être sélectionné.',
      );
    }
    try {
      final client = await _clientFuture;
      await client.api.getGloireEtFlairApi().gloryControllerSelectTitle(
        selectTitleDto: SelectTitleDto(titleCode: code),
      );
    } on DioException catch (error) {
      throw ProfileRepositoryException(ApiFailure.fromDio(error).message);
    } on ApiFailure catch (error) {
      throw ProfileRepositoryException(error.message);
    }
  }

  @override
  Future<void> respondToJuryInvitation(
    String invitationId, {
    required bool accept,
  }) async {
    try {
      final client = await _clientFuture;
      await client.api
          .getGloireEtFlairApi()
          .gloryControllerRespondToJuryInvitation(
            invitationId: invitationId,
            juryResponseDto: JuryResponseDto(
              response: accept
                  ? JuryResponseDtoResponseEnum.accept
                  : JuryResponseDtoResponseEnum.decline,
            ),
          );
    } on DioException catch (error) {
      throw ProfileRepositoryException(ApiFailure.fromDio(error).message);
    } on ApiFailure catch (error) {
      throw ProfileRepositoryException(error.message);
    }
  }

  @override
  Future<ProfileMediaUpdate> updateProfileMedia({
    XFile? avatar,
    XFile? cover,
  }) async {
    if (avatar == null && cover == null) {
      throw const ProfileRepositoryException('Aucune image sélectionnée.');
    }
    final client = await _clientFuture;
    String? avatarMediaId;
    String? coverMediaId;
    try {
      for (final entry in <({XFile file, bool avatar})>[
        if (avatar != null) (file: avatar, avatar: true),
        if (cover != null) (file: cover, avatar: false),
      ]) {
        final size = await entry.file.length();
        if (size == 0 || size > 10 * 1024 * 1024) {
          throw const ProfileRepositoryException(
            'Une photo doit peser au maximum 10 Mo.',
          );
        }
        final opened = await client.dio.post<Map<String, dynamic>>(
          '/media/uploads',
          data: {
            'mediaType': 'image',
            'contentType': entry.file.mimeType ?? 'image/jpeg',
            'sizeBytes': size,
          },
          // Le serveur exige une clé unique par envoi (pas de double envoi).
          options: Options(headers: {'idempotency-key': _cleEnvoi()}),
        );
        final data = opened.data;
        final mediaId = data?['mediaId'];
        final uploadUrl = data?['uploadUrl'];
        if (mediaId is! String || uploadUrl is! String) {
          throw const FormatException('Le lien de téléversement est invalide.');
        }
        await Dio().put<void>(
          uploadUrl,
          data: entry.file.openRead(),
          options: Options(
            headers: {Headers.contentLengthHeader: size},
            contentType: entry.file.mimeType ?? 'image/jpeg',
          ),
        );
        await client.dio.post<Map<String, dynamic>>('/media/$mediaId/complete');
        await _waitForProfileMediaReady(client, mediaId);
        if (entry.avatar) {
          avatarMediaId = mediaId;
        } else {
          coverMediaId = mediaId;
        }
      }
      final response = await client.api
          .getProfilsApi()
          .profilesControllerUpdate(
            updateProfileDto: UpdateProfileDto(
              avatarMediaId: avatarMediaId,
              coverMediaId: coverMediaId,
            ),
          );
      final profile = response.data;
      if (profile == null) {
        throw const FormatException(
          'Le serveur n’a pas confirmé la modification des médias.',
        );
      }
      return ProfileMediaUpdate(
        profile: _userProfile(profile),
        avatarMediaId: avatarMediaId,
        coverMediaId: coverMediaId,
      );
    } on DioException catch (error) {
      throw ProfileRepositoryException(ApiFailure.fromDio(error).message);
    } on ApiFailure catch (error) {
      throw ProfileRepositoryException(error.message);
    } on FormatException catch (error) {
      throw ProfileRepositoryException(error.message);
    }
  }

  Future<void> _waitForProfileMediaReady(
    AreneNetworkClient client,
    String mediaId,
  ) async {
    for (var attempt = 0; attempt < 30; attempt += 1) {
      final response = await client.dio.get<Map<String, dynamic>>(
        '/media/$mediaId',
      );
      final status = response.data?['status'];
      if (response.data?['mediaId'] != mediaId || status is! String) {
        throw const FormatException('L’état de la photo est invalide.');
      }
      switch (status) {
        case 'ready':
          return;
        case 'queued':
        case 'processing':
        case 'pending_moderation':
          if (attempt < 29) {
            await Future<void>.delayed(const Duration(seconds: 1));
            break;
          }
          throw const ProfileRepositoryException(
            'La photo est encore en préparation. Réessaie dans un instant.',
          );
        case 'rejected':
          throw const ProfileRepositoryException(
            'Cette photo ne peut pas être publiée. Choisis-en une autre.',
          );
        default:
          throw const ProfileRepositoryException(
            'La photo n’a pas pu être préparée. Réessaie avec un autre fichier.',
          );
      }
    }
  }

  @override
  Future<UserProfile> updateCampIdentity({
    required String campName,
    required String campColorId,
  }) async {
    try {
      final client = await _clientFuture;
      final response = await client.api
          .getProfilsApi()
          .profilesControllerUpdate(
            updateProfileDto: UpdateProfileDto(
              campName: campName,
              campColorId: _campColorEnum(campColorId),
            ),
          );
      final profile = response.data;
      if (profile == null ||
          profile.campName != campName ||
          profile.campColorId?.value != campColorId) {
        throw const FormatException(
          'La confirmation du camp ne correspond pas au choix.',
        );
      }
      return _userProfile(profile);
    } on DioException catch (error) {
      throw ProfileRepositoryException(ApiFailure.fromDio(error).message);
    } on ApiFailure catch (error) {
      throw ProfileRepositoryException(error.message);
    } on FormatException catch (error) {
      throw ProfileRepositoryException(error.message);
    }
  }
}

UserProfile _userProfile(
  ProfileResponse profile, [
  GloryProfileResponse? glory,
]) {
  final awards = glory?.awards ?? const [];
  final titles = awards
      .where((award) => award.kind == GloryAwardResponseKindEnum.title)
      .map(
        (award) => EarnedTitle(
          code: award.code,
          name: award.name,
          isSeasonChampion: award.code == 'season-champion-title',
        ),
      )
      .toList(growable: false);
  final selectedTitle = titles.where(
    (title) => title.code == glory?.selectedTitle,
  );
  final trophies = [
    _profileTrophy(
      awards,
      'battle-winner',
      'Vainqueur de bataille',
      AreneImages.coupes.vainqueurBataille,
      'Remporte une grande bataille.',
    ),
    _profileTrophy(
      awards,
      'supporters-cup',
      'Coupe des supporters',
      AreneImages.coupes.coupeSupporters,
      'Fais gagner ta tribu à l’énergie.',
    ),
    _profileTrophy(
      awards,
      'season-champion',
      'Champion de saison',
      AreneImages.coupes.championSaison,
      'Remporte la finale de la saison.',
    ),
  ];
  return UserProfile(
    id: profile.id,
    name: profile.name,
    initial: _initial(profile.name),
    title: selectedTitle.isEmpty
        ? const EarnedTitle(name: 'Aucun titre choisi', isSeasonChampion: false)
        : selectedTitle.first,
    earnedTitles: titles,
    followers: profile.followers,
    following: profile.following,
    flair: glory?.flair.toInt(),
    decidingVotes: glory?.decisiveVotes.toInt(),
    trophies: trophies,
    badges: [
      for (final badge in glory?.badges ?? const <GloryBadgeResponse>[])
        ProfileBadge(
          name: badge.name,
          image: _badgeImage(badge.code),
          family: switch (badge.family) {
            GloryBadgeResponseFamilyEnum.creator => BadgeFamily.creator,
            GloryBadgeResponseFamilyEnum.voter => BadgeFamily.voter,
            GloryBadgeResponseFamilyEnum.tribe => BadgeFamily.tribe,
          },
          rarity: _badgeRarity(badge.rarityPercent, badge.family),
          condition: badge.condition,
          earned: badge.earned,
          awardedAt: _awardFor(awards, badge.code)?.awardedAt,
        ),
    ],
    votes: const [],
    verified: profile.verified,
    tribeName: profile.tribe?.name,
    tribeMemberCount: profile.tribe?.memberCount,
    isTribeMember: profile.tribe?.isMember ?? false,
    campName: profile.campName,
    campColorId: profile.campColorId?.value,
    avatarUrl: profile.avatarUrl,
    coverUrl: profile.coverUrl,
    isServerData: true,
    juryInvitations: [
      for (final invitation in glory?.pendingJuryInvitations ?? const [])
        JuryInvitation(
          id: invitation.invitationId,
          battleId: invitation.battleId,
          invitedAt: invitation.invitedAt,
        ),
    ],
  );
}

ProfileTrophy _profileTrophy(
  List<GloryAwardResponse> awards,
  String code,
  String name,
  String image,
  String condition,
) {
  final award = _awardFor(awards, code);
  return ProfileTrophy(
    name: name,
    image: image,
    seasonDate: award == null ? 'À gagner' : _awardDate(award.awardedAt),
    earned: award != null,
    condition: condition,
    awardedAt: award?.awardedAt,
  );
}

GloryAwardResponse? _awardFor(List<GloryAwardResponse> awards, String code) {
  for (final award in awards) {
    if (award.code == code) return award;
  }
  return null;
}

String _awardDate(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';

String _badgeImage(String code) => switch (code) {
  'creator-first-victory' => AreneImages.badges.createurPremiereVictoire,
  'creator-comeback' => AreneImages.badges.createurRemontee,
  'creator-unbeaten' => AreneImages.badges.createurInvaincu,
  'voter-decisive-voice' => AreneImages.badges.votantVoixDecisive,
  'voter-people-jury' => AreneImages.badges.votantSerie,
  'voter-streak' => AreneImages.badges.votantSerie,
  'voter-oracle' => AreneImages.badges.votantOracle,
  'tribe-loudest-cry' => AreneImages.badges.tribuPlusGrandCri,
  'tribe-champion' => AreneImages.badges.tribuChampionne,
  'tribe-loyal' => AreneImages.badges.tribuFidele,
  _ => throw FormatException('Le badge « $code » n’est pas reconnu.'),
};

String _badgeRarity(num? rarityPercent, GloryBadgeResponseFamilyEnum family) {
  if (rarityPercent == null) return 'Rareté indisponible';
  final rarity = rarityPercent.toString().replaceAll('.', ',');
  final familyName = switch (family) {
    GloryBadgeResponseFamilyEnum.creator => 'créateurs',
    GloryBadgeResponseFamilyEnum.voter => 'votants',
    GloryBadgeResponseFamilyEnum.tribe => 'tribus',
  };
  return '$rarity % des $familyName';
}

CreatorProfile _creatorProfile(ProfileResponse profile) => CreatorProfile(
  id: profile.id,
  name: profile.name,
  initial: _initial(profile.name),
  category: profile.category ?? 'Catégorie non renseignée',
  followers: _count(profile.followers),
  publicationCount: profile.publicationCount,
  likes: '',
  presentation: profile.presentation ?? 'Aucune présentation renseignée.',
  publications: const [],
  verified: profile.verified,
  tribeName: profile.tribe?.name,
  tribeMemberCount: profile.tribe?.memberCount,
  isTribeMember: profile.tribe?.isMember ?? false,
  tribeSupporters: null,
  campName: profile.campName,
  campColorId: profile.campColorId?.value,
  avatarUrl: profile.avatarUrl,
  coverUrl: profile.coverUrl,
  duelCount: profile.duelCount,
  isFollowing: profile.isFollowing,
  isServerData: true,
);

String _initial(String name) => name.isEmpty ? '?' : name[0].toUpperCase();

UpdateProfileDtoCampColorIdEnum _campColorEnum(String id) => switch (id) {
  'lagoon' => UpdateProfileDtoCampColorIdEnum.lagoon,
  'electric_blue' => UpdateProfileDtoCampColorIdEnum.electricBlue,
  'violet' => UpdateProfileDtoCampColorIdEnum.violet,
  'rose' => UpdateProfileDtoCampColorIdEnum.rose,
  'turquoise' => UpdateProfileDtoCampColorIdEnum.turquoise,
  'citron' => UpdateProfileDtoCampColorIdEnum.citron,
  _ => throw FormatException('La couleur de camp "$id" est inconnue.'),
};

String _count(int value) => value >= 1000
    ? '${(value / 1000).toStringAsFixed(value % 1000 == 0 ? 0 : 1)} k'
    : value.toString();

/// Clé unique d'un envoi de média, exigée par `POST /media/uploads`.
String _cleEnvoi() {
  final random = Random.secure();
  return List.generate(
    16,
    (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ).join();
}
