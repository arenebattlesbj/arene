import '../../../core/design/arene_images.dart';
import '../domain/profile.dart';

import 'package:image_picker/image_picker.dart';

import 'profile_repository.dart';

class FakeProfileRepository implements ProfileRepository {
  FakeProfileRepository() : _profile = _sampleProfile;

  UserProfile _profile;

  static final _sampleProfile = UserProfile(
    name: 'MayaStyle',
    initial: 'M',
    title: EarnedTitle(name: 'Oracle des batailles', isSeasonChampion: false),
    earnedTitles: [
      EarnedTitle(name: 'Oracle des batailles', isSeasonChampion: false),
      EarnedTitle(name: 'Voix du peuple', isSeasonChampion: false),
    ],
    followers: 2400,
    following: 128,
    flair: 3400,
    decidingVotes: 4,
    streakDays: 12,
    trophies: [
      ProfileTrophy(
        name: 'Vainqueur de bataille',
        image: AreneImages.coupes.vainqueurBataille,
        seasonDate: 'Saison 1 · mars 2027',
        earned: true,
      ),
      ProfileTrophy(
        name: 'Coupe des supporters',
        image: AreneImages.coupes.coupeSupporters,
        seasonDate: 'Saison 1 · mars 2027',
        earned: true,
      ),
      ProfileTrophy(
        name: 'Champion de saison',
        image: AreneImages.coupes.championSaison,
        seasonDate: 'Saison 1 · mars 2027',
        earned: false,
      ),
    ],
    badges: [
      ProfileBadge(
        name: 'Première victoire',
        image: AreneImages.badges.createurPremiereVictoire,
        family: BadgeFamily.creator,
        rarity: '8 % des créateurs',
        condition: 'Remporte ton premier duel.',
        earned: true,
      ),
      ProfileBadge(
        name: 'Remontée',
        image: AreneImages.badges.createurRemontee,
        family: BadgeFamily.creator,
        rarity: '3,4 % des créateurs',
        condition: 'Remporte un duel après avoir été mené.',
        earned: true,
      ),
      ProfileBadge(
        name: 'Invaincu',
        image: AreneImages.badges.createurInvaincu,
        family: BadgeFamily.creator,
        rarity: '1,2 % des créateurs',
        condition: 'Gagne cinq duels consécutifs.',
        earned: false,
      ),
      ProfileBadge(
        name: 'Voix décisive',
        image: AreneImages.badges.votantVoixDecisive,
        family: BadgeFamily.voter,
        rarity: '12 % des votants',
        condition: 'Ta voix est décisive dans un duel.',
        earned: true,
      ),
      ProfileBadge(
        name: 'Série',
        image: AreneImages.badges.votantSerie,
        family: BadgeFamily.voter,
        rarity: '8 % des votants',
        condition: 'Vote pendant 7 jours de suite.',
        earned: true,
      ),
      ProfileBadge(
        name: 'Oracle',
        image: AreneImages.badges.votantOracle,
        family: BadgeFamily.voter,
        rarity: '1,2 % des votants',
        condition: 'Réussis 10 pronostics consécutifs.',
        earned: false,
      ),
      ProfileBadge(
        name: 'Plus grand cri',
        image: AreneImages.badges.tribuPlusGrandCri,
        family: BadgeFamily.tribe,
        rarity: '5 % des tribus',
        condition: 'Fais partie de la tribu au plus grand cri.',
        earned: true,
      ),
      ProfileBadge(
        name: 'Tribu championne',
        image: AreneImages.badges.tribuChampionne,
        family: BadgeFamily.tribe,
        rarity: '2 % des tribus',
        condition: 'Fais partie de la tribu championne de saison.',
        earned: false,
      ),
      ProfileBadge(
        name: 'Fidèle',
        image: AreneImages.badges.tribuFidele,
        family: BadgeFamily.tribe,
        rarity: '18 % des tribus',
        condition: 'Soutiens ta tribu pendant une saison entière.',
        earned: true,
      ),
    ],
    votes: [
      ProfileVote(
        category: 'Danse',
        candidateA: 'Zenith',
        candidateB: 'Nova',
        result: 'Gagné · Nova',
      ),
      ProfileVote(
        category: 'Mode',
        candidateA: 'Style vs Style',
        candidateB: 'Mika vs Sena',
        result: 'Perdu · Zenith',
      ),
      ProfileVote(
        category: 'Chant',
        candidateA: 'Zenith',
        candidateB: 'Nova',
        result: 'En attente · verdict à 21 h',
        isPending: true,
      ),
    ],
    verified: true,
    tribeName: 'Tribu Zenith',
    tribeSupporters: 12418,
    campName: 'Les Éclairs',
    campColorId: 'violet',
    avatarUrl: null,
    coverUrl: null,
  );

  static final _creators = <String, CreatorProfile>{
    'maya': CreatorProfile(
      id: 'maya',
      name: 'MayaStyle',
      initial: 'M',
      category: 'Mode',
      followers: '2,4 K',
      publicationCount: 128,
      likes: '3,4 K',
      presentation: 'La mode est une expression de soi. Rejoins l’aventure !',
      publications: ['M', 'A', 'S', 'Z', 'N', 'M'],
      badges: _sampleProfile.badges,
      trophies: [
        ProfileTrophy(
          name: 'Vainqueur de bataille',
          image: AreneImages.coupes.vainqueurBataille,
          seasonDate: 'Saison 1 · mars 2027',
          earned: true,
        ),
        ProfileTrophy(
          name: 'Coupe des supporters',
          image: AreneImages.coupes.coupeSupporters,
          seasonDate: 'Saison 1 · mars 2027',
          earned: true,
        ),
      ],
      verified: true,
      tribeName: 'Tribu Zenith',
      tribeSupporters: 12418,
      campName: 'Les Éclairs',
      campColorId: 'violet',
      duelCount: 142,
      seasons: 8,
    ),
    'nova': CreatorProfile(
      id: 'nova',
      name: 'Nova',
      initial: 'N',
      category: 'Danse',
      followers: '8,2 K',
      publicationCount: 96,
      likes: '12 K',
      presentation: 'Chaque mouvement raconte une histoire.',
      publications: ['N', 'D', 'A', 'Z', 'N', 'G'],
      verified: false,
      tribeName: 'Tribu Nova',
      tribeSupporters: 8200,
      campName: 'Les Étoiles',
      campColorId: 'lagoon',
      duelCount: 96,
      seasons: 2,
    ),
  };

  @override
  Future<UserProfile> fetchMyProfile() async => _profile;

  @override
  Future<CreatorProfile?> fetchCreator(String id) async => _creators[id];

  @override
  Future<CreatorProfile> setFollowing(String id, bool isFollowing) async {
    final profile = _creators[id];
    if (profile == null) {
      throw ArgumentError.value(id, 'id', 'Ce profil est introuvable.');
    }
    final updated = CreatorProfile(
      id: profile.id,
      name: profile.name,
      initial: profile.initial,
      category: profile.category,
      followers: profile.followers,
      publicationCount: profile.publicationCount,
      likes: profile.likes,
      presentation: profile.presentation,
      publications: profile.publications,
      badges: profile.badges,
      trophies: profile.trophies,
      verified: profile.verified,
      tribeName: profile.tribeName,
      tribeSupporters: profile.tribeSupporters,
      campName: profile.campName,
      campColorId: profile.campColorId,
      duelCount: profile.duelCount,
      seasons: profile.seasons,
      isFollowing: isFollowing,
    );
    _creators[id] = updated;
    return updated;
  }

  @override
  Future<void> chooseTitle(EarnedTitle title) async {
    if (!_profile.earnedTitles.contains(title)) {
      throw ArgumentError.value(title, 'title', 'Ce titre n’a pas été gagné.');
    }
    _profile = UserProfile(
      name: _profile.name,
      initial: _profile.initial,
      title: title,
      earnedTitles: _profile.earnedTitles,
      followers: _profile.followers,
      following: _profile.following,
      flair: _profile.flair,
      decidingVotes: _profile.decidingVotes,
      streakDays: _profile.streakDays,
      trophies: _profile.trophies,
      badges: _profile.badges,
      votes: _profile.votes,
      verified: _profile.verified,
      tribeName: _profile.tribeName,
      tribeSupporters: _profile.tribeSupporters,
      campName: _profile.campName,
      campColorId: _profile.campColorId,
    );
  }

  @override
  Future<void> respondToJuryInvitation(
    String invitationId, {
    required bool accept,
  }) async {}

  @override
  Future<ProfileMediaUpdate> updateProfileMedia({
    XFile? avatar,
    XFile? cover,
  }) async {
    if (avatar == null && cover == null) {
      throw StateError('Aucune image sélectionnée.');
    }
    return ProfileMediaUpdate(
      profile: _profile,
      avatarMediaId: avatar == null ? null : 'avatar-media',
      coverMediaId: cover == null ? null : 'cover-media',
    );
  }

  @override
  Future<UserProfile> updateCampIdentity({
    required String campName,
    required String campColorId,
  }) async {
    if (!_profile.verified) {
      throw StateError(
        'Seuls les créateurs vérifiés peuvent personnaliser leur camp.',
      );
    }
    _profile = UserProfile(
      id: _profile.id,
      name: _profile.name,
      initial: _profile.initial,
      title: _profile.title,
      earnedTitles: _profile.earnedTitles,
      followers: _profile.followers,
      following: _profile.following,
      flair: _profile.flair,
      decidingVotes: _profile.decidingVotes,
      streakDays: _profile.streakDays,
      trophies: _profile.trophies,
      badges: _profile.badges,
      votes: _profile.votes,
      verified: _profile.verified,
      tribeName: _profile.tribeName,
      tribeSupporters: _profile.tribeSupporters,
      campName: campName,
      campColorId: campColorId,
    );
    return _profile;
  }
}
