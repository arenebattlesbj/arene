import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/arene_colors.dart';
import '../../../core/design/tokens.dart';
import '../../../core/widgets/arene_card.dart';
import '../../../core/widgets/creator_emblem.dart';
import '../../../core/widgets/neon_button.dart';
import '../../duels/duels.dart';
import '../domain/profile.dart';
import 'profile_providers.dart';

enum _CreatorTab { publications, duels, about }

class CreatorProfilePage extends ConsumerStatefulWidget {
  const CreatorProfilePage({super.key, required this.creatorId});

  final String creatorId;

  @override
  ConsumerState<CreatorProfilePage> createState() => _CreatorProfilePageState();
}

class _CreatorProfilePageState extends ConsumerState<CreatorProfilePage> {
  _CreatorTab _selectedTab = _CreatorTab.publications;
  var _following = false;

  @override
  Widget build(BuildContext context) {
    final creator = ref.watch(creatorProfileProvider(widget.creatorId));
    return Scaffold(
      backgroundColor: AreneColors.night,
      appBar: AppBar(title: Text(creator.asData?.value?.name ?? 'Créateur')),
      body: SafeArea(
        top: false,
        child: creator.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) =>
              const Center(child: Text('Impossible de charger ce profil.')),
          data: (profile) => profile == null
              ? const Center(child: Text('Ce profil est introuvable.'))
              : _buildCreator(context, profile),
        ),
      ),
    );
  }

  Widget _buildCreator(BuildContext context, CreatorProfile profile) {
    return Column(
      children: [
        Expanded(
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.all(AreneTokens.space16),
                sliver: SliverList.list(
                  children: [
                    _CreatorHeader(profile: profile),
                    const SizedBox(height: AreneTokens.space12),
                    Row(
                      children: [
                        Expanded(
                          child: NeonButton(
                            label: _following ? 'Abonné' : 'S’abonner',
                            onPressed: () =>
                                setState(() => _following = !_following),
                          ),
                        ),
                        const SizedBox(width: AreneTokens.space8),
                        Expanded(
                          child: OutlineNeonButton(
                            label: 'Défier',
                            onPressed: () => context.go('/duels'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AreneTokens.space16),
                    AreneCard(
                      padding: const EdgeInsets.all(AreneTokens.space12),
                      child: Text(
                        profile.presentation,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                    const SizedBox(height: AreneTokens.space16),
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
        return SliverGrid(
          delegate: SliverChildBuilderDelegate(
            (context, index) => DuelMedia(
              initial: profile.publications[index],
              camp: index.isEven ? DuelCamp.a : DuelCamp.b,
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
}

class _CreatorHeader extends StatelessWidget {
  const _CreatorHeader({required this.profile});

  final CreatorProfile profile;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CircleAvatar(
          radius: 42,
          backgroundColor: AreneColors.raised,
          child: Text(
            profile.initial,
            style: Theme.of(context).textTheme.headlineLarge
                ?.copyWith(color: AreneColors.ivory),
          ),
        ),
        const SizedBox(height: AreneTokens.space8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(profile.name, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(width: AreneTokens.space6),
            const CreatorEmblem(rank: CreatorRank.creator),
          ],
        ),
        Text(
          'Créatrice de contenu · ${profile.category}',
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: AreneColors.muted),
        ),
        const SizedBox(height: AreneTokens.space12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _CreatorStat(value: profile.followers, label: 'Abonnés'),
            _CreatorStat(
              value: profile.publicationCount.toString(),
              label: 'Publications',
            ),
            _CreatorStat(value: profile.likes, label: 'J’aime'),
          ],
        ),
      ],
    );
  }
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
              ?.copyWith(color: AreneColors.muted),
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
                selectedColor: AreneColors.action,
                backgroundColor: AreneColors.surface,
                labelStyle: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: selected == tab
                      ? AreneColors.ivory
                      : AreneColors.muted,
                ),
                side: BorderSide(
                  color: selected == tab
                      ? AreneColors.action
                      : AreneColors.line,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
