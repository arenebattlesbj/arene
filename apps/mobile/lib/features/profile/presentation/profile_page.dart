import '../../../core/format/nombres.dart';
import '../../../core/design/arene_palette.dart';

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/design/arene_colors.dart';
import '../../../core/design/camp_palette.dart';
import '../../../core/design/arene_text.dart';
import '../../../core/design/tokens.dart';
import '../../../core/network/api_failure.dart';
import '../../../core/network/my_profile_avatar_provider.dart';
import '../../../core/state/home_refresh.dart';
import '../../../core/widgets/arene_card.dart';
import '../../../core/widgets/camp_identity_pill.dart';
import '../../../core/widgets/creator_emblem.dart';
import '../../../core/widgets/glow_image.dart';
import '../../duels/duels.dart';
import '../../posts/posts.dart';
import '../data/profile_repository.dart';
import '../domain/profile.dart';
import 'profile_image_crop_page.dart';
import 'profile_photo_caption_page.dart';
import 'profile_photo_viewer_page.dart';
import 'profile_providers.dart';

class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key, this.initialTab = ProfileTab.showcase});

  final ProfileTab initialTab;

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  late ProfileTab _selectedTab = widget.initialTab;

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(myProfileProvider);
    return Scaffold(
      backgroundColor: context.palette.background,
      appBar: AppBar(
        title: Text(
          _selectedTab == ProfileTab.badges ? 'Mes badges' : 'Mon profil',
          style: AreneText.titleLarge.copyWith(
            color: context.palette.text,
            fontFamily: AreneText.family,
          ),
        ),
        leading: _selectedTab == ProfileTab.badges
            ? IconButton(
                tooltip: 'Retour au profil',
                onPressed: () =>
                    setState(() => _selectedTab = ProfileTab.showcase),
                icon: const Icon(Icons.arrow_back),
              )
            : null,
        actions: _selectedTab == ProfileTab.badges
            ? null
            : [
                if (profile.asData?.value.verified == true)
                  IconButton(
                    tooltip: 'Personnaliser mon camp',
                    onPressed: () => _editCampIdentity(profile.asData!.value),
                    icon: const Icon(Icons.flag_outlined),
                  ),
                IconButton(
                  tooltip: 'Portefeuille',
                  onPressed: () => context.push('/portefeuille'),
                  icon: const Icon(Icons.account_balance_wallet_outlined),
                ),
                IconButton(
                  tooltip: 'Paramètres',
                  onPressed: () => context.push('/parametres'),
                  icon: const Icon(Icons.settings_outlined),
                ),
              ],
      ),
      body: SafeArea(
        top: false,
        child: profile.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) => Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Impossible de charger ton profil.',
                  style: Theme.of(context).textTheme.bodyLarge
                      ?.copyWith(color: AreneColors.error),
                ),
                TextButton(
                  onPressed: () => ref.invalidate(myProfileProvider),
                  child: const Text('Réessayer'),
                ),
              ],
            ),
          ),
          data: (value) => _buildProfile(context, value),
        ),
      ),
    );
  }

  Widget _buildProfile(BuildContext context, UserProfile profile) {
    if (_selectedTab == ProfileTab.badges) {
      return _BadgesTab(
        badges: profile.badges,
        onShowEarned: _showEarnedBadge,
        available: profile.badges.isNotEmpty,
      );
    }

    return Column(
      children: [
        _ProfileHeader(
          profile: profile,
          onChooseTitle: () => _chooseTitle(profile),
          onEditAvatar: () => _pickProfileMedia(profile, avatar: true),
          onEditCover: () => _pickProfileMedia(profile, cover: true),
          onViewAvatar: () =>
              _viewProfilePhoto(profile.avatarUrl, 'Photo de profil'),
          onViewCover: () =>
              _viewProfilePhoto(profile.coverUrl, 'Photo de couverture'),
        ),
        if (profile.juryInvitations.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AreneTokens.space16,
              AreneTokens.space8,
              AreneTokens.space16,
              AreneTokens.space4,
            ),
            child: _JuryInvitations(
              invitations: profile.juryInvitations,
              onRespond: _respondToJuryInvitation,
            ),
          ),
        if (!profile.verified)
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AreneTokens.space16,
              vertical: AreneTokens.space8,
            ),
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => context.push('/profil/devenir-createur'),
                icon: const Icon(Icons.stars_outlined),
                label: const Text('Devenir créateur'),
              ),
            ),
          ),
        _ProfileTabs(
          selected: _selectedTab,
          onSelected: (tab) => setState(() => _selectedTab = tab),
        ),
        Expanded(
          child: IndexedStack(
            index: _selectedTab.index,
            children: [
              _ShowcaseTab(
                trophies: profile.trophies,
                available: profile.trophies.isNotEmpty,
                onShowTrophy: _showTrophy,
              ),
              const SizedBox.shrink(),
              _VotesTab(profile: profile),
              const _PublicationsTab(),
              const _SavedPostsTab(),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _pickProfileMedia(
    UserProfile profile, {
    bool avatar = false,
    bool cover = false,
  }) async {
    var profileUpdated = false;
    try {
      final picker = ImagePicker();
      final selected = await picker.pickImage(source: ImageSource.gallery);
      if (selected == null || !mounted) return;
      final image = await Navigator.of(context).push<XFile>(
        MaterialPageRoute(
          fullscreenDialog: true,
          builder: (_) =>
              ProfileImageCropPage(source: selected, square: avatar),
        ),
      );
      if (image == null || !mounted) return;
      final share = await Navigator.of(context).push<ProfilePhotoShare>(
        MaterialPageRoute<ProfilePhotoShare>(
          fullscreenDialog: true,
          builder: (_) => const ProfilePhotoCaptionPage(),
        ),
      );
      if (share == null || !mounted) return;
      final feedPost = await updateProfileMediaAndRefresh(
        repository: ref.read(profileRepositoryProvider),
        postRepository: ref.read(postRepositoryProvider),
        avatar: avatar ? image : null,
        cover: cover ? image : null,
        caption: share.caption,
        shareInFeed: share.shareInFeed,
        onUpdated: () {
          profileUpdated = true;
          ref.invalidate(myProfileProvider);
          ref.invalidate(myProfileAvatarProvider);
          ref.read(homeRefreshRequestProvider.notifier).state++;
        },
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              !share.shareInFeed
                  ? 'Ta photo est à jour.'
                  : feedPost?.status == 'published'
                  ? 'Ta photo est à jour et ta publication est en ligne.'
                  : 'Ta photo est à jour. Le texte de la publication est en attente de vérification.',
            ),
          ),
        );
      }
    } catch (error, stackTrace) {
      debugPrint('Échec de la modification de la photo : $error\n$stackTrace');
      if (mounted) {
        final message = profileUpdated
            ? 'Photo mise à jour, mais publication non envoyée : ${areneErrorMessage(error)}'
            : areneErrorMessage(error);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(message)));
      }
    }
  }

  Future<void> _viewProfilePhoto(String? imageUrl, String title) async {
    if (imageUrl == null) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) =>
            ProfilePhotoViewerPage(imageUrl: imageUrl, title: title),
      ),
    );
  }

  Future<void> _chooseTitle(UserProfile profile) async {
    final chosen = await showModalBottomSheet<EarnedTitle>(
      context: context,
      backgroundColor: context.palette.card,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AreneTokens.space16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Choisis un titre gagné',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: AreneTokens.space8),
              for (final title in profile.earnedTitles)
                ListTile(
                  title: Text(title.name),
                  trailing: profile.title == title
                      ? const Icon(Icons.check, color: AreneColors.success)
                      : null,
                  onTap: () => Navigator.pop(context, title),
                ),
            ],
          ),
        ),
      ),
    );
    if (chosen == null) return;
    try {
      await ref.read(profileRepositoryProvider).chooseTitle(chosen);
      ref.invalidate(myProfileProvider);
    } on Exception catch (error, stackTrace) {
      debugPrint('Échec du choix de titre : $error\n$stackTrace');
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(areneErrorMessage(error))));
      }
    }
  }

  Future<void> _editCampIdentity(UserProfile profile) async {
    var campName = profile.campName ?? 'Camp ${profile.name}';
    var selectedColorId = profile.campColorId ?? CampPalette.options.first.id;
    final draft = await showModalBottomSheet<_CampIdentityDraft>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.palette.card,
      builder: (context) => StatefulBuilder(
        builder: (context, setSheetState) => SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              AreneTokens.space16,
              AreneTokens.space16,
              AreneTokens.space16,
              MediaQuery.viewInsetsOf(context).bottom + AreneTokens.space16,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'L’identité de ton camp',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: AreneTokens.space8),
                Text(
                  'Ton nom public et ta photo restent visibles avec ce nom et cette couleur.',
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: context.palette.secondaryText),
                ),
                const SizedBox(height: AreneTokens.space16),
                TextFormField(
                  initialValue: campName,
                  maxLength: 30,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Nom du camp',
                    hintText: 'Ex. Les Éclairs',
                  ),
                  onChanged: (value) => setSheetState(() => campName = value),
                ),
                const SizedBox(height: AreneTokens.space8),
                Text(
                  'Choisis une couleur',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: AreneTokens.space8),
                Wrap(
                  spacing: AreneTokens.space8,
                  runSpacing: AreneTokens.space8,
                  children: [
                    for (final option in CampPalette.options)
                      ChoiceChip(
                        avatar: CircleAvatar(
                          backgroundColor: option.color,
                          radius: AreneTokens.space8,
                        ),
                        label: Text(option.name),
                        selected: selectedColorId == option.id,
                        onSelected: (_) =>
                            setSheetState(() => selectedColorId = option.id),
                        selectedColor: context.palette.cardRelief,
                        backgroundColor: context.palette.cardRelief,
                      ),
                  ],
                ),
                const SizedBox(height: AreneTokens.space16),
                FilledButton(
                  onPressed: campName.trim().isEmpty
                      ? null
                      : () => Navigator.pop(
                          context,
                          _CampIdentityDraft(
                            name: campName.trim(),
                            colorId: selectedColorId,
                          ),
                        ),
                  style: FilledButton.styleFrom(
                    backgroundColor: AreneColors.action,
                    foregroundColor: context.palette.followButtonForeground,
                  ),
                  child: const Text('Enregistrer mon camp'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (draft == null) return;
    try {
      await ref
          .read(profileRepositoryProvider)
          .updateCampIdentity(campName: draft.name, campColorId: draft.colorId);
      ref.invalidate(myProfileProvider);
    } on ProfileRepositoryException catch (error, stackTrace) {
      debugPrint('Échec de la modification du camp : $error\n$stackTrace');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(areneErrorMessage(error.message))),
        );
      }
    }
  }

  void _showEarnedBadge(ProfileBadge badge) {
    unawaited(
      showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: context.palette.card,
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              GlowImage(
                image: badge.image,
                size: 150,
                intensite: .8,
                semanticLabel: badge.name,
              ),
              const SizedBox(height: AreneTokens.space12),
              Text(badge.name, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: AreneTokens.space8),
              Text(badge.condition, textAlign: TextAlign.center),
              const SizedBox(height: AreneTokens.space8),
              Text(
                badge.awardedAt == null
                    ? badge.rarity
                    : 'Gagné le ${_dateLabel(badge.awardedAt!)} · ${badge.rarity}',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: context.palette.secondaryText),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Fermer'),
            ),
          ],
        ),
      ),
    );
  }

  void _showTrophy(ProfileTrophy trophy) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: context.palette.card,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            GlowImage(
              image: trophy.image,
              size: 180,
              intensite: .85,
              verrouille: !trophy.earned,
              semanticLabel: trophy.name,
            ),
            const SizedBox(height: AreneTokens.space12),
            Text(trophy.name, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: AreneTokens.space8),
            Text(trophy.condition, textAlign: TextAlign.center),
            const SizedBox(height: AreneTokens.space8),
            Text(
              trophy.earned && trophy.awardedAt != null
                  ? 'Gagnée le ${_dateLabel(trophy.awardedAt!)}'
                  : 'À gagner',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: context.palette.secondaryText),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  Future<void> _respondToJuryInvitation(
    JuryInvitation invitation,
    bool accept,
  ) async {
    try {
      await ref
          .read(profileRepositoryProvider)
          .respondToJuryInvitation(invitation.id, accept: accept);
      ref.invalidate(myProfileProvider);
    } on Exception catch (error, stackTrace) {
      debugPrint('Échec de la réponse au Jury du Peuple : $error\n$stackTrace');
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(areneErrorMessage(error))));
      }
    }
  }
}

String _dateLabel(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';

Future<Post?> updateProfileMediaAndRefresh({
  required ProfileRepository repository,
  required VoidCallback onUpdated,
  PostRepository? postRepository,
  XFile? avatar,
  XFile? cover,
  String caption = '',
  bool shareInFeed = false,
}) async {
  final update = await repository.updateProfileMedia(
    avatar: avatar,
    cover: cover,
  );
  Post? feedPost;
  try {
    if (shareInFeed) {
      final posts = postRepository;
      if (posts == null) {
        throw const ProfileRepositoryException(
          'Le partage dans le fil est indisponible.',
        );
      }
      final mediaId = avatar != null
          ? update.avatarMediaId
          : update.coverMediaId;
      if (mediaId == null) {
        throw const ProfileRepositoryException(
          'Le média de profil téléversé est introuvable.',
        );
      }
      await _waitForProfileMedia(posts, mediaId);
      feedPost = await posts.publish(
        description: caption,
        visibility: PostVisibility.everyone,
        mediaIds: [mediaId],
        kind: avatar != null ? PostKind.avatarUpdate : PostKind.coverUpdate,
      );
    }
  } finally {
    onUpdated();
  }
  return feedPost;
}

Future<void> _waitForProfileMedia(
  PostRepository repository,
  String mediaId,
) async {
  final timeout = Stopwatch()..start();
  while (true) {
    final media = await repository.refreshMedia(mediaId);
    if (media.status == 'ready') {
      return;
    }
    if (const {'rejected', 'failed', 'expired'}.contains(media.status)) {
      final reason = media.rejectionReason;
      throw PostRepositoryException(
        'La photo n’a pas pu être préparée${reason == null ? '.' : ' : $reason'}',
      );
    }
    if (!const {'uploading', 'queued', 'processing'}.contains(media.status)) {
      throw const PostRepositoryException(
        'Le serveur a renvoyé un état de photo inconnu.',
      );
    }
    if (timeout.elapsed >= const Duration(seconds: 30)) {
      throw const PostRepositoryException(
        'La préparation de la photo prend trop de temps. La photo est enregistrée, mais la publication n’a pas été envoyée.',
      );
    }
    await Future<void>.delayed(const Duration(seconds: 1));
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({
    required this.profile,
    required this.onChooseTitle,
    required this.onEditAvatar,
    required this.onEditCover,
    required this.onViewAvatar,
    required this.onViewCover,
  });

  final UserProfile profile;
  final VoidCallback onChooseTitle;
  final VoidCallback onEditAvatar;
  final VoidCallback onEditCover;
  final VoidCallback onViewAvatar;
  final VoidCallback onViewCover;

  Future<void> _showPhotoMenu(
    BuildContext context, {
    required String title,
    required bool hasPhoto,
    required VoidCallback onView,
    required VoidCallback onEdit,
  }) async {
    final action = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: context.palette.card,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (hasPhoto)
              ListTile(
                title: Text('Voir $title'),
                onTap: () => Navigator.pop(context, 'view'),
              ),
            ListTile(
              title: Text(hasPhoto ? 'Changer $title' : 'Ajouter $title'),
              onTap: () => Navigator.pop(context, 'edit'),
            ),
          ],
        ),
      ),
    );
    if (action == 'view') onView();
    if (action == 'edit') onEdit();
  }

  @override
  Widget build(BuildContext context) {
    final titleColor = profile.title.isSeasonChampion
        ? context.palette.goldText
        : context.palette.secondaryText;
    return Padding(
      padding: const EdgeInsets.only(bottom: AreneTokens.space8),
      child: Column(
        children: [
          SizedBox(
            height: 224,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: 160,
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      bottom: Radius.circular(AreneTokens.radiusCard),
                    ),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        GestureDetector(
                          key: const ValueKey('profile-cover'),
                          onTap: profile.coverUrl == null
                              ? () => _showPhotoMenu(
                                  context,
                                  title: 'la couverture',
                                  hasPhoto: false,
                                  onView: onViewCover,
                                  onEdit: onEditCover,
                                )
                              : onViewCover,
                          child: profile.coverUrl == null
                              ? DuelMedia(
                                  initial: '',
                                  camp: DuelCamp.a,
                                  height: 160,
                                )
                              : Image.network(
                                  profile.coverUrl!,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stack) =>
                                      DuelMedia(
                                        initial: '',
                                        camp: DuelCamp.a,
                                        height: 160,
                                      ),
                                ),
                        ),
                        const IgnorePointer(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.center,
                                end: Alignment.bottomCenter,
                                colors: [Colors.transparent, AreneColors.abyss],
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          right: AreneTokens.space8,
                          top: AreneTokens.space8,
                          child: TextButton.icon(
                            onPressed: onEditCover,
                            icon: const Icon(Icons.edit_outlined),
                            label: const Text('Modifier'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: AreneTokens.space16,
                  top: 108,
                  child: GestureDetector(
                    key: const ValueKey('profile-avatar'),
                    onTap: () => _showPhotoMenu(
                      context,
                      title: 'la photo de profil',
                      hasPhoto: profile.avatarUrl != null,
                      onView: onViewAvatar,
                      onEdit: onEditAvatar,
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [AreneColors.gold, AreneColors.action],
                        ),
                      ),
                      child: CircleAvatar(
                        radius: 48,
                        backgroundColor: context.palette.cardRelief,
                        backgroundImage: profile.avatarUrl == null
                            ? null
                            : NetworkImage(profile.avatarUrl!),
                        child: profile.avatarUrl == null
                            ? Text(
                                profile.initial,
                                style: Theme.of(context).textTheme.headlineSmall
                                    ?.copyWith(color: context.palette.text),
                              )
                            : null,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 128,
                  right: AreneTokens.space16,
                  top: 172,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              profile.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                          ),
                          if (profile.verified) ...[
                            const SizedBox(width: AreneTokens.space6),
                            const CreatorEmblem(rank: CreatorRank.creator),
                          ],
                        ],
                      ),
                      if (profile.isServerData)
                        Text(
                          profile.title.name,
                          style: Theme.of(context).textTheme.labelMedium
                              ?.copyWith(color: titleColor),
                        )
                      else
                        TextButton(
                          onPressed: onChooseTitle,
                          style: TextButton.styleFrom(
                            foregroundColor: titleColor,
                            padding: EdgeInsets.zero,
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: Text(profile.title.name),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (profile.tribeName != null)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AreneTokens.space16,
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  profile.tribeSupporters == null
                      ? profile.tribeName!
                      : '${profile.tribeName} · ${_grouped(profile.tribeSupporters!)} supporters',
                  style: Theme.of(context).textTheme.labelMedium
                      ?.copyWith(color: context.palette.secondaryText),
                ),
              ),
            ),
          if (profile.verified)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AreneTokens.space16,
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: CampIdentityPill(
                  name: profile.campName ?? 'Camp ${profile.name}',
                  color:
                      CampPalette.optionFor(
                        profile.campColorId ?? CampPalette.options.first.id,
                      )?.color ??
                      CampPalette.options.first.color,
                ),
              ),
            ),
          const SizedBox(height: AreneTokens.space8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _ProfileStat(
                value: _compact(profile.followers),
                label: 'Abonnés',
              ),
              _ProfileStat(
                value: _compact(profile.following),
                label: 'Abonnements',
              ),
              _ProfileStat(
                value: profile.flair == null
                    ? 'Indisponible'
                    : _compact(profile.flair!),
                label: 'Flair',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CampIdentityDraft {
  const _CampIdentityDraft({required this.name, required this.colorId});

  final String name;
  final String colorId;
}

class _ProfileStat extends StatelessWidget {
  const _ProfileStat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: Theme.of(context).textTheme.titleSmall),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall
              ?.copyWith(color: context.palette.secondaryText),
        ),
      ],
    );
  }
}

class _ProfileTabs extends StatelessWidget {
  const _ProfileTabs({required this.selected, required this.onSelected});

  final ProfileTab selected;
  final ValueChanged<ProfileTab> onSelected;

  static const _labels = {
    ProfileTab.showcase: 'Ma vitrine',
    ProfileTab.badges: 'Mes badges',
    ProfileTab.votes: 'Mes votes',
    ProfileTab.publications: 'Publications',
    ProfileTab.savedPosts: 'Enregistrements',
  };

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: AreneTokens.space12),
      child: Row(
        children: [
          for (final tab in ProfileTab.values)
            Padding(
              padding: const EdgeInsets.only(right: AreneTokens.space6),
              child: ChoiceChip(
                label: Text(_labels[tab]!),
                selected: tab == selected,
                onSelected: (_) => onSelected(tab),
                selectedColor: context.palette.activeTabBackground,
                backgroundColor: context.palette.card,
                labelStyle: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: tab == selected
                      ? context.palette.activeTabForeground
                      : context.palette.secondaryText,
                ),
                side: BorderSide(
                  color: tab == selected
                      ? context.palette.activeTabBackground
                      : context.palette.line,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ShowcaseTab extends StatelessWidget {
  const _ShowcaseTab({
    required this.trophies,
    required this.available,
    required this.onShowTrophy,
  });

  final List<ProfileTrophy> trophies;
  final bool available;
  final ValueChanged<ProfileTrophy> onShowTrophy;

  @override
  Widget build(BuildContext context) {
    if (!available) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(AreneTokens.space24),
          child: Text('Tes coupes apparaîtront ici dès ta première victoire.'),
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.all(AreneTokens.space12),
      children: [
        AreneCard(
          padding: const EdgeInsets.all(AreneTokens.space12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Ma vitrine',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: AreneTokens.space8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AreneTokens.space8,
                  vertical: AreneTokens.space24,
                ),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      context.palette.cardRelief,
                      context.palette.background,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(AreneTokens.radiusSmall),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (final trophy in trophies)
                      Expanded(
                        child: _TrophyItem(
                          trophy: trophy,
                          onTap: () => onShowTrophy(trophy),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TrophyItem extends StatelessWidget {
  const _TrophyItem({required this.trophy, required this.onTap});

  final ProfileTrophy trophy;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(AreneTokens.radiusSmall),
    child: Column(
      children: [
        GlowImage(
          image: trophy.image,
          size: 132,
          intensite: .72,
          verrouille: !trophy.earned,
          semanticLabel: trophy.name,
          animations: trophy.earned
              ? const {GlowImageAnimation.respire, GlowImageAnimation.reflet}
              : const {},
        ),
        Text(
          trophy.name,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: trophy.earned
                ? context.palette.text
                : context.palette.secondaryText,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AreneTokens.space4),
        if (trophy.earned)
          Text(
            trophy.seasonDate,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(color: context.palette.secondaryText),
          )
        else
          Text(
            'À gagner',
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(color: context.palette.secondaryText),
          ),
      ],
    ),
  );
}

class _JuryInvitations extends StatelessWidget {
  const _JuryInvitations({required this.invitations, required this.onRespond});

  final List<JuryInvitation> invitations;
  final Future<void> Function(JuryInvitation invitation, bool accept) onRespond;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final invitation in invitations)
        Padding(
          padding: const EdgeInsets.only(bottom: AreneTokens.space8),
          child: AreneCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Tu es invité au Jury du Peuple',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: AreneTokens.space4),
                Text(
                  'Accepte ou refuse cette invitation pour le direct.',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: context.palette.secondaryText),
                ),
                const SizedBox(height: AreneTokens.space8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => onRespond(invitation, false),
                        child: const Text('Refuser'),
                      ),
                    ),
                    const SizedBox(width: AreneTokens.space8),
                    Expanded(
                      child: FilledButton(
                        onPressed: () => onRespond(invitation, true),
                        style: FilledButton.styleFrom(
                          backgroundColor: AreneColors.action,
                          foregroundColor:
                              context.palette.followButtonForeground,
                        ),
                        child: const Text('Accepter'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
    ],
  );
}

class _BadgesTab extends StatelessWidget {
  const _BadgesTab({
    required this.badges,
    required this.onShowEarned,
    required this.available,
  });

  final List<ProfileBadge> badges;
  final ValueChanged<ProfileBadge> onShowEarned;
  final bool available;

  @override
  Widget build(BuildContext context) {
    if (!available) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(AreneTokens.space24),
          child: Text('Tes badges apparaîtront ici.'),
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.all(AreneTokens.space12),
      children: [
        GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: AreneTokens.space8,
          crossAxisSpacing: AreneTokens.space8,
          childAspectRatio: .83,
          children: [
            for (final badge in badges)
              _BadgeTile(badge: badge, onShowEarned: onShowEarned),
          ],
        ),
      ],
    );
  }
}

class _BadgeTile extends StatelessWidget {
  const _BadgeTile({required this.badge, required this.onShowEarned});

  final ProfileBadge badge;
  final ValueChanged<ProfileBadge> onShowEarned;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      key: ValueKey('badge-${badge.name}'),
      button: true,
      label: badge.earned
          ? '${badge.name}, ${badge.rarity}'
          : '${badge.name}, verrouillé. Comment le gagner.',
      child: GestureDetector(
        onTap: badge.earned
            ? () => onShowEarned(badge)
            : () => _showCondition(context),
        child: Container(
          padding: const EdgeInsets.all(AreneTokens.space8),
          decoration: BoxDecoration(
            color: context.palette.card,
            border: Border.all(color: context.palette.line),
            borderRadius: BorderRadius.circular(AreneTokens.radiusCard),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  GlowImage(
                    image: badge.image,
                    size: 70,
                    intensite: .7,
                    glowColor: switch (badge.family) {
                      BadgeFamily.creator => AreneColors.action,
                      BadgeFamily.voter => AreneColors.campB,
                      BadgeFamily.tribe => AreneColors.gold,
                    },
                    verrouille: !badge.earned,
                    semanticLabel: badge.name,
                  ),
                  if (!badge.earned)
                    Container(
                      padding: const EdgeInsets.all(AreneTokens.space4),
                      decoration: BoxDecoration(
                        color: context.palette.cardRelief,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.lock_outline,
                        color: context.palette.secondaryText,
                        size: 16,
                      ),
                    ),
                ],
              ),
              Text(
                badge.rarity.split(' ').take(2).join(' '),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(color: context.palette.secondaryText),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showCondition(BuildContext context) => showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: context.palette.card,
      title: Text('Comment gagner « ${badge.name} »'),
      content: Text(badge.condition),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Compris'),
        ),
      ],
    ),
  );
}

class _VotesTab extends StatelessWidget {
  const _VotesTab({required this.profile});

  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    if (profile.isServerData) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(AreneTokens.space24),
          child: Text('Ton historique de votes apparaîtra ici.'),
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.all(AreneTokens.space12),
      children: [
        Row(
          children: [
            Expanded(
              child: _VoteSummary(
                value: '${profile.decidingVotes} voix décisives',
                color: context.palette.goldText,
              ),
            ),
            const SizedBox(width: AreneTokens.space8),
            Expanded(
              child: _VoteSummary(
                value: 'Série de ${profile.streakDays} jours',
                color: context.palette.actionText,
              ),
            ),
          ],
        ),
        const SizedBox(height: AreneTokens.space12),
        Text(
          'Historique de mes votes',
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: AreneTokens.space8),
        for (final vote in profile.votes) ...[
          _VoteHistoryTile(vote: vote),
          const SizedBox(height: AreneTokens.space8),
        ],
      ],
    );
  }
}

class _VoteSummary extends StatelessWidget {
  const _VoteSummary({required this.value, required this.color});

  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return AreneCard(
      padding: const EdgeInsets.all(AreneTokens.space8),
      child: Text(
        value,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(color: color),
      ),
    );
  }
}

class _VoteHistoryTile extends StatelessWidget {
  const _VoteHistoryTile({required this.vote});

  final ProfileVote vote;

  @override
  Widget build(BuildContext context) {
    final isWon = vote.result.startsWith('Gagné');
    final color = vote.isPending
        ? context.palette.secondaryText
        : isWon
        ? AreneColors.success
        : context.palette.secondaryText;
    return AreneCard(
      padding: const EdgeInsets.all(AreneTokens.space12),
      child: Row(
        children: [
          Container(
            width: AreneTokens.space4,
            height: 48,
            decoration: BoxDecoration(
              color: vote.isPending ? context.palette.line : color,
              borderRadius: BorderRadius.circular(AreneTokens.radiusPill),
            ),
          ),
          const SizedBox(width: AreneTokens.space8),
          ClipRRect(
            borderRadius: BorderRadius.circular(AreneTokens.radiusSmall),
            child: SizedBox(
              width: 76,
              height: 72,
              child: DuelMedia(
                initial: vote.candidateA.isEmpty
                    ? '?'
                    : vote.candidateA.substring(0, 1),
                camp: DuelCamp.a,
                height: 72,
              ),
            ),
          ),
          const SizedBox(width: AreneTokens.space8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  vote.category,
                  style: Theme.of(context).textTheme.labelMedium,
                ),
                Text(
                  '${vote.candidateA} vs ${vote.candidateB}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                Text(
                  vote.result,
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(color: color),
                ),
              ],
            ),
          ),
          if (isWon)
            const Icon(Icons.check_circle, color: AreneColors.success)
          else if (vote.isPending)
            Icon(Icons.schedule, color: context.palette.secondaryText),
        ],
      ),
    );
  }
}

class _PublicationsTab extends ConsumerWidget {
  const _PublicationsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // The repository caches every post seen (feed, other profiles): keep only mine.
    final posts = ref
        .watch(postRepositoryProvider)
        .posts
        .where((post) => post.isMine)
        .toList(growable: false);
    return GridView.count(
      padding: const EdgeInsets.all(AreneTokens.space12),
      crossAxisCount: 3,
      crossAxisSpacing: AreneTokens.space6,
      mainAxisSpacing: AreneTokens.space6,
      children: [
        for (final post in posts)
          InkWell(
            onTap: () => context.push('/publication/${post.id}', extra: post),
            child: DuelMedia(
              initial: post.initial,
              camp: DuelCamp.a,
              height: 112,
            ),
          ),
      ],
    );
  }
}

class _SavedPostsTab extends ConsumerWidget {
  const _SavedPostsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final posts = ref.watch(postRepositoryProvider).savedPosts;
    if (posts.isEmpty) {
      return const Center(
        child: Text('Tes publications enregistrées apparaîtront ici.'),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(AreneTokens.space12),
      itemCount: posts.length,
      separatorBuilder: (_, _) => const SizedBox(height: AreneTokens.space12),
      itemBuilder: (context, index) => PublicationCard(post: posts[index]),
    );
  }
}

// Nombres abrégés à la française (« 2,4 k ») : une seule règle pour toute l'application.
String _compact(int value) => formatCompact(value);

String _grouped(int value) => value.toString().replaceAllMapped(
  RegExp(r'\B(?=(\d{3})+(?!\d))'),
  (_) => ' ',
);
