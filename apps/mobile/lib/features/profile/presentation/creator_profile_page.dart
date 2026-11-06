import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/format/nombres.dart';
import '../../../core/design/arene_palette.dart';
import '../../../core/design/arene_colors.dart';
import '../../../core/design/camp_palette.dart';
import '../../../core/design/tokens.dart';
import '../../../core/network/api_failure.dart';
import '../../../core/widgets/arene_card.dart';
import '../../../core/widgets/camp_identity_pill.dart';
import '../../../core/widgets/creator_emblem.dart';
import '../../../core/widgets/glow_image.dart';
import '../../../core/widgets/moderation_actions_menu.dart';
import '../../../core/widgets/neon_button.dart';
import '../../duels/duels.dart';
import '../data/profile_repository.dart';
import '../data/creator_features_repository.dart';
import '../domain/profile.dart';
import 'profile_photo_viewer_page.dart';
import 'profile_providers.dart';

enum _CreatorTab { publications, duels, badges, showcase, about }

class CreatorProfilePage extends ConsumerStatefulWidget {
  const CreatorProfilePage({super.key, required this.creatorId});

  final String creatorId;

  @override
  ConsumerState<CreatorProfilePage> createState() => _CreatorProfilePageState();
}

class _CreatorProfilePageState extends ConsumerState<CreatorProfilePage> {
  _CreatorTab _selectedTab = _CreatorTab.publications;
  var _followBusy = false;
  var _tribeBusy = false;

  @override
  Widget build(BuildContext context) {
    final creator = ref.watch(creatorProfileProvider(widget.creatorId));
    return Scaffold(
      backgroundColor: context.palette.background,
      appBar: AppBar(
        title: const Text('Profil créateur'),
        actions: [
          ModerationActionsMenu(
            targetType: 'account',
            targetId: widget.creatorId,
            blockedUserId: widget.creatorId,
            blockedUserName: creator.asData?.value?.name,
          ),
        ],
        leading: IconButton(
          tooltip: 'Retour',
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: SafeArea(
        top: false,
        child: creator.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) => Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Impossible de charger ce profil.'),
                TextButton(
                  onPressed: () =>
                      ref.invalidate(creatorProfileProvider(widget.creatorId)),
                  child: const Text('Réessayer'),
                ),
              ],
            ),
          ),
          data: (profile) => profile == null
              ? const Center(child: Text('Ce profil est introuvable.'))
              : _buildCreator(context, profile),
        ),
      ),
    );
  }

  Widget _buildCreator(BuildContext context, CreatorProfile profile) {
    final isVerifiedCreator = ref.watch(myProfileProvider).asData?.value.verified ?? false;
    return Column(
      children: [
        Expanded(
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: EdgeInsets.zero,
                sliver: SliverToBoxAdapter(
                  child: _CreatorHeader(profile: profile),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.all(AreneTokens.space16),
                sliver: SliverList.list(
                  children: [
                    const SizedBox(height: AreneTokens.space12),
                    Row(
                      children: [
                        Expanded(
                          child: NeonButton(
                            label: profile.isFollowing ? 'Abonné' : 'S’abonner',
                            onPressed: _followBusy
                                ? null
                                : () => _toggleFollowing(profile),
                          ),
                        ),
                        const SizedBox(width: AreneTokens.space8),
                        if (isVerifiedCreator) ...[
                          const SizedBox(width: AreneTokens.space8),
                          Expanded(
                            child: OutlineNeonButton(
                              label: 'Défier',
                              onPressed: () => context.push(
                                '/creator-challenges/${profile.id}',
                                extra: profile.name,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: AreneTokens.space16),
                    if (profile.tribeName != null) ...[
                      AreneCard(
                        child: Row(
                          children: [
                            Expanded(
                              child: InkWell(
                                onTap: () => context.push('/tribu/${profile.id}'),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(profile.tribeName!, style: Theme.of(context).textTheme.titleSmall),
                                    Text(
                                      '${profile.tribeMemberCount ?? 0} membres',
                                      style: Theme.of(context).textTheme.bodySmall
                                          ?.copyWith(color: context.palette.secondaryText),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            OutlinedButton(
                              onPressed: _tribeBusy ? null : () => _toggleTribe(profile),
                              child: Text(
                                profile.isTribeMember ? 'Quitter' : 'Rejoindre sa tribu',
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AreneTokens.space12),
                    ],
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AreneTokens.space12,
                      ),
                      child: Text(
                        profile.presentation,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                    const SizedBox(height: AreneTokens.space12),
                    const Divider(height: 1),
                    const SizedBox(height: AreneTokens.space8),
                    _CreatorTabs(
                      selected: _selectedTab,
                      onSelected: (tab) => setState(() => _selectedTab = tab),
                    ),
                  ],
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  AreneTokens.space16,
                  AreneTokens.space8,
                  AreneTokens.space16,
                  AreneTokens.space24,
                ),
                sliver: _creatorContent(profile),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _creatorContent(CreatorProfile profile) {
    switch (_selectedTab) {
      case _CreatorTab.publications:
      case _CreatorTab.duels:
        if (profile.isServerData) {
          return const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(AreneTokens.space24),
              child: Text(
                'Les publications de ce profil ne sont pas disponibles ici.',
                textAlign: TextAlign.center,
              ),
            ),
          );
        }
        return SliverGrid(
          delegate: SliverChildBuilderDelegate(
            (context, index) => Stack(
              fit: StackFit.expand,
              children: [
                DuelMedia(
                  initial: profile.publications[index],
                  camp: index.isEven ? DuelCamp.a : DuelCamp.b,
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Container(
                    padding: const EdgeInsets.all(AreneTokens.space4),
                    color: AreneColors.abyss.withValues(alpha: .75),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.play_arrow,
                          size: 14,
                          color: AreneColors.ivory,
                        ),
                        Text(
                          '${index.isEven ? 124 : 86} k',
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            childCount: profile.publications.length,
          ),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: AreneTokens.space6,
            crossAxisSpacing: AreneTokens.space6,
            childAspectRatio: .8,
          ),
        );
      case _CreatorTab.badges:
        if (profile.isServerData) {
          return const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(AreneTokens.space24),
              child: Text(
                'Tes badges apparaîtront ici.',
                textAlign: TextAlign.center,
              ),
            ),
          );
        }
        final badges = profile.badges
            .where((badge) => badge.earned)
            .toList(growable: false);
        if (badges.isEmpty) {
          return const SliverToBoxAdapter(
            child: Center(child: Text('Les badges se gagnent dans l’arène.')),
          );
        }
        return SliverGrid(
          delegate: SliverChildBuilderDelegate((context, index) {
            final badge = badges[index];
            return AreneCard(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  GlowImage(
                    image: badge.image,
                    size: 68,
                    glowColor: AreneColors.gold,
                    semanticLabel: badge.name,
                  ),
                  const SizedBox(height: AreneTokens.space8),
                  Text(
                    badge.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }, childCount: badges.length),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: AreneTokens.space6,
            crossAxisSpacing: AreneTokens.space6,
            childAspectRatio: .62,
          ),
        );
      case _CreatorTab.showcase:
        if (profile.isServerData) {
          return const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(AreneTokens.space24),
              child: Text(
                'Ses coupes apparaîtront ici dès sa première victoire.',
                textAlign: TextAlign.center,
              ),
            ),
          );
        }
        return SliverToBoxAdapter(child: _CreatorGlory(profile: profile));
      case _CreatorTab.about:
        return SliverToBoxAdapter(
          child: AreneCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('À propos', style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: AreneTokens.space8),
                Text('Créatrice de contenu · ${profile.category}'),
                const SizedBox(height: AreneTokens.space8),
                Text(profile.presentation),
              ],
            ),
          ),
        );
    }
  }

  Future<void> _toggleFollowing(CreatorProfile profile) async {
    setState(() => _followBusy = true);
    try {
      await ref
          .read(profileRepositoryProvider)
          .setFollowing(profile.id, !profile.isFollowing);
      ref.invalidate(creatorProfileProvider(widget.creatorId));
      ref.invalidate(myProfileProvider);
    } on ProfileRepositoryException catch (error, stackTrace) {
      debugPrint(
        'Échec de la modification de l’abonnement : $error\n$stackTrace',
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(areneErrorMessage(error.message))),
        );
      }
    } finally {
      if (mounted) setState(() => _followBusy = false);
    }
  }

  Future<void> _toggleTribe(CreatorProfile profile) async {
    setState(() => _tribeBusy = true);
    try {
      await ref.read(creatorFeaturesRepositoryProvider).setTribeMembership(
        profile.id,
        join: !profile.isTribeMember,
      );
      ref.invalidate(creatorProfileProvider(widget.creatorId));
      ref.invalidate(creatorCommunitiesProvider);
    } catch (error, stackTrace) {
      debugPrint('Échec de l’adhésion à la tribu : $error\n$stackTrace');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(areneErrorMessage(error))),
        );
      }
    } finally {
      if (mounted) setState(() => _tribeBusy = false);
    }
  }
}

class _CreatorHeader extends StatelessWidget {
  const _CreatorHeader({required this.profile});

  final CreatorProfile profile;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 224,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              SizedBox(
                height: 160,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    GestureDetector(
                      key: const ValueKey('creator-profile-cover'),
                      onTap: profile.coverUrl == null
                          ? null
                          : () => Navigator.of(context).push<void>(
                              MaterialPageRoute<void>(
                                fullscreenDialog: true,
                                builder: (_) => ProfilePhotoViewerPage(
                                  imageUrl: profile.coverUrl!,
                                  title: 'Photo de couverture',
                                ),
                              ),
                            ),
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
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.center,
                          end: Alignment.bottomCenter,
                          colors: [Colors.transparent, AreneColors.abyss],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                left: AreneTokens.space16,
                top: 108,
                child: GestureDetector(
                  key: const ValueKey('creator-profile-avatar'),
                  onTap: profile.avatarUrl == null
                      ? null
                      : () => Navigator.of(context).push<void>(
                          MaterialPageRoute<void>(
                            fullscreenDialog: true,
                            builder: (_) => ProfilePhotoViewerPage(
                              imageUrl: profile.avatarUrl!,
                              title: 'Photo de profil',
                            ),
                          ),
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
                              style: Theme.of(context).textTheme.headlineLarge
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
                top: 170,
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
                    Text(
                      profile.isServerData
                          ? profile.category
                          : 'Créatrice de contenu · ${profile.category}',
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(color: context.palette.secondaryText),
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
                profile.isServerData || profile.tribeSupporters == null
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
                color: CampPalette.colorFor(
                  profile.campColorId,
                  fallback: AreneColors.campA,
                ),
              ),
            ),
          ),
        const SizedBox(height: AreneTokens.space12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AreneTokens.space8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _CreatorStat(value: profile.followers, label: 'Abonnés'),
              _CreatorStat(
                value: _compact(profile.publicationCount),
                label: 'Publications',
              ),
              _CreatorStat(value: _compact(profile.duelCount), label: 'Duels'),
            ],
          ),
        ),
        const SizedBox(height: AreneTokens.space12),
        _CreatorGlory(profile: profile),
      ],
    );
  }
}

class _CreatorGlory extends StatelessWidget {
  const _CreatorGlory({required this.profile});

  final CreatorProfile profile;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Vitrine de ${profile.name}',
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: AreneTokens.space16),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: AreneTokens.space12,
        children: [
          if (profile.isServerData)
            const Text(
              'Tes badges apparaîtront ici.',
              textAlign: TextAlign.center,
            ),
          for (final trophy
              in profile.trophies.where((item) => item.earned).take(3))
            SizedBox(
              width: 96,
              child: Column(
                children: [
                  GlowImage(
                    image: trophy.image,
                    size: 68,
                    intensite: .6,
                    glowColor: AreneColors.gold,
                    semanticLabel: trophy.name,
                  ),
                  Text(
                    trophy.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.labelSmall
                        ?.copyWith(color: context.palette.goldText),
                  ),
                ],
              ),
            ),
          if (!profile.isServerData &&
              profile.trophies.every((item) => !item.earned))
            Text(
              'Les coupes se gagnent au fil des saisons.',
              style: Theme.of(context).textTheme.labelSmall
                  ?.copyWith(color: context.palette.secondaryText),
            ),
        ],
      ),
    ),
  );
}

class _CreatorStat extends StatelessWidget {
  const _CreatorStat({required this.value, required this.label});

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

class _CreatorTabs extends StatelessWidget {
  const _CreatorTabs({required this.selected, required this.onSelected});

  final _CreatorTab selected;
  final ValueChanged<_CreatorTab> onSelected;

  static const _labels = {
    _CreatorTab.publications: 'Publications',
    _CreatorTab.duels: 'Duels',
    _CreatorTab.badges: 'Badges',
    _CreatorTab.showcase: 'Vitrine',
    _CreatorTab.about: 'À propos',
  };

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final tab in _CreatorTab.values)
            Padding(
              padding: const EdgeInsets.only(right: AreneTokens.space6),
              child: ChoiceChip(
                label: Text(_labels[tab]!),
                selected: selected == tab,
                onSelected: (_) => onSelected(tab),
                selectedColor: context.palette.activeTabBackground,
                backgroundColor: context.palette.card,
                labelStyle: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: selected == tab
                      ? context.palette.activeTabForeground
                      : context.palette.secondaryText,
                ),
                side: BorderSide(
                  color: selected == tab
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

// Nombres abrégés à la française (« 2,4 k ») : une seule règle pour toute l'application.
String _compact(int value) => formatCompact(value);

String _grouped(int value) => value.toString().replaceAllMapped(
  RegExp(r'\B(?=(\d{3})+(?!\d))'),
  (_) => ' ',
);
