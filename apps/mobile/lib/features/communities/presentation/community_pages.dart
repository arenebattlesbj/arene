import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/format/nombres.dart';
import '../../../core/design/arene_palette.dart';
import '../../../core/design/arene_colors.dart';
import '../../../core/design/tokens.dart';
import '../../../core/network/api_failure.dart';
import '../../../core/widgets/arene_card.dart';
import '../../../core/widgets/creator_emblem.dart';
import '../data/community_repository.dart';

class CommunitiesPage extends ConsumerStatefulWidget {
  const CommunitiesPage({super.key});

  @override
  ConsumerState<CommunitiesPage> createState() => _CommunitiesPageState();
}

class _CommunitiesPageState extends ConsumerState<CommunitiesPage> {
  var _selectedTab = 0;
  String? _joiningSide;
  String? _errorMessage;

  @override
  Widget build(BuildContext context) {
    final camp = ref.watch(weeklyCampProvider);
    return Scaffold(
      backgroundColor: context.palette.background,
      appBar: AppBar(
        leading: const BackButton(),
        title: const Text('Communautés'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AreneTokens.space16),
        children: [
          _CommunityTabs(
            selectedIndex: _selectedTab,
            onSelected: (index) => setState(() => _selectedTab = index),
          ),
          const SizedBox(height: AreneTokens.space16),
          Text('Les camps de la semaine', style: _sectionStyle(context)),
          const SizedBox(height: AreneTokens.space8),
          camp.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stackTrace) => Column(
              children: [
                const Text('Impossible de charger le camp de la semaine.'),
                TextButton(
                  onPressed: () => ref.invalidate(weeklyCampProvider),
                  child: const Text('Réessayer'),
                ),
              ],
            ),
            data: (value) => value == null
                ? const Text('Aucun camp n’est disponible cette semaine.')
                : _WeeklyCampCard(
                    camp: value,
                    joiningSide: _joiningSide,
                    errorMessage: _errorMessage,
                    onJoin: _joinCamp,
                  ),
          ),
          const SizedBox(height: AreneTokens.space12),
          Text(
            _selectedTab == 0 ? 'Mes communautés' : 'Découvrir',
            style: _sectionStyle(context),
          ),
          const SizedBox(height: AreneTokens.space8),
          const Text('Les communautés arrivent bientôt.'),
        ],
      ),
    );
  }

  Future<void> _joinCamp(String side) async {
    setState(() {
      _joiningSide = side;
      _errorMessage = null;
    });
    try {
      await ref.read(communityRepositoryProvider).joinCamp(side);
      ref.invalidate(weeklyCampProvider);
    } on CommunityRepositoryException catch (error, stackTrace) {
      debugPrint('Échec du choix de camp : $error\n$stackTrace');
      if (mounted) {
        setState(() => _errorMessage = 'Une erreur est survenue. Réessaie.');
      }
    } finally {
      if (mounted) setState(() => _joiningSide = null);
    }
  }
}

class _WeeklyCampCard extends StatelessWidget {
  const _WeeklyCampCard({
    required this.camp,
    required this.joiningSide,
    required this.errorMessage,
    required this.onJoin,
  });

  final WeeklyCamp camp;
  final String? joiningSide;
  final String? errorMessage;
  final ValueChanged<String> onJoin;

  @override
  Widget build(BuildContext context) => AreneCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _CampSide(
          name: camp.nameA,
          members: camp.membersA,
          selected: camp.selectedSide == 'A',
          color: AreneColors.campA,
          enabled: camp.selectedSide == null && joiningSide == null,
          loading: joiningSide == 'A',
          onJoin: () => onJoin('A'),
        ),
        const SizedBox(height: AreneTokens.space8),
        _CampSide(
          name: camp.nameB,
          members: camp.membersB,
          selected: camp.selectedSide == 'B',
          color: AreneColors.campB,
          enabled: camp.selectedSide == null && joiningSide == null,
          loading: joiningSide == 'B',
          onJoin: () => onJoin('B'),
        ),
        if (camp.selectedSide != null)
          Padding(
            padding: const EdgeInsets.only(top: AreneTokens.space8),
            child: Text(
              'Ton choix est enregistré.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: AreneColors.success),
            ),
          ),
        if (errorMessage != null)
          Padding(
            padding: const EdgeInsets.only(top: AreneTokens.space8),
            child: Text(
              errorMessage!,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: AreneColors.error),
            ),
          ),
      ],
    ),
  );
}

class _CampSide extends StatelessWidget {
  const _CampSide({
    required this.name,
    required this.members,
    required this.selected,
    required this.color,
    required this.enabled,
    required this.loading,
    required this.onJoin,
  });

  final String name;
  final int members;
  final bool selected;
  final Color color;
  final bool enabled;
  final bool loading;
  final VoidCallback onJoin;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(name, style: Theme.of(context).textTheme.titleSmall),
            Text(
              '$members membres',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: context.palette.secondaryText),
            ),
          ],
        ),
      ),
      if (selected)
        const Text('Ton camp', style: TextStyle(color: AreneColors.success))
      else
        OutlinedButton(
          onPressed: enabled ? onJoin : null,
          style: OutlinedButton.styleFrom(
            foregroundColor: color,
            side: BorderSide(color: color),
          ),
          child: Text(loading ? 'Enregistrement…' : 'Choisir'),
        ),
    ],
  );
}

class _CommunityTabs extends StatelessWidget {
  const _CommunityTabs({
    required this.selectedIndex,
    required this.onSelected,
    this.isFollowersTabs = false,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final bool isFollowersTabs;

  @override
  Widget build(BuildContext context) {
    final labels = isFollowersTabs
        ? const ['Abonnés', 'Abonnements']
        : const ['Mes communautés', 'Découvrir'];
    return Container(
      height: 46,
      padding: const EdgeInsets.all(AreneTokens.space4),
      decoration: BoxDecoration(
        color: context.palette.card,
        border: Border.all(color: context.palette.line),
        borderRadius: BorderRadius.circular(AreneTokens.radiusPill),
      ),
      child: Row(
        children: [
          for (var index = 0; index < labels.length; index++)
            Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(AreneTokens.radiusPill),
                onTap: () => onSelected(index),
                child: Container(
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: index == selectedIndex
                        ? context.palette.cardRelief
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(AreneTokens.radiusPill),
                    border: index == selectedIndex
                        ? const Border(
                            bottom: BorderSide(
                              color: AreneColors.action,
                              width: 2,
                            ),
                          )
                        : null,
                  ),
                  child: Text(
                    labels[index],
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class FollowersPage extends ConsumerStatefulWidget {
  const FollowersPage({super.key});

  @override
  ConsumerState<FollowersPage> createState() => _FollowersPageState();
}

class _FollowersPageState extends ConsumerState<FollowersPage> {
  var _selectedTab = 0;
  final _scrollController = ScrollController();
  List<FollowMember> _members = const [];
  String? _nextCursor;
  String? _error;
  var _loading = true;
  var _loadingMore = false;
  var _hasMore = true;
  var _requestVersion = 0;
  final Set<String> _busyIds = {};

  @override
  void initState() {
    super.initState();
    unawaited(_loadFirstPage());
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.palette.background,
      appBar: AppBar(
        leading: const BackButton(),
        title: const Text('Abonnés et abonnements'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AreneTokens.space16),
            child: _CommunityTabs(
              selectedIndex: _selectedTab,
              onSelected: _selectTab,
              isFollowersTabs: true,
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _error != null && _members.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('Impossible de charger la liste.'),
                        TextButton(
                          onPressed: _loadFirstPage,
                          child: const Text('Réessayer'),
                        ),
                      ],
                    ),
                  )
                : _members.isEmpty
                ? const Center(child: Text('Aucun membre dans cette liste.'))
                : NotificationListener<ScrollNotification>(
                    onNotification: (notification) {
                      if (notification.metrics.extentAfter < 300) {
                        unawaited(_loadNextPage());
                      }
                      return false;
                    },
                    child: ListView.separated(
                      controller: _scrollController,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AreneTokens.space16,
                      ),
                      itemCount:
                          _members.length +
                          (_loadingMore || _error != null ? 1 : 0),
                      separatorBuilder: (context, index) =>
                          Divider(height: 1, color: context.palette.line),
                      itemBuilder: (context, index) {
                        if (index == _members.length) {
                          if (_error != null) {
                            return TextButton(
                              onPressed: _loadNextPage,
                              child: const Text('Réessayer'),
                            );
                          }
                          return const Padding(
                            padding: EdgeInsets.all(AreneTokens.space16),
                            child: Center(child: CircularProgressIndicator()),
                          );
                        }
                        final member = _members[index];
                        return _FollowRow(
                          member: member,
                          isBusy: _busyIds.contains(member.id),
                          onOpen: () => context.push('/createur/${member.id}'),
                          onToggleFollowing: () => _toggleFollowing(member),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  void _selectTab(int index) {
    if (index == _selectedTab) return;
    setState(() {
      _selectedTab = index;
      _members = const [];
      _nextCursor = null;
      _error = null;
      _hasMore = true;
      _loading = true;
    });
    unawaited(_loadFirstPage());
  }

  Future<void> _loadFirstPage() async {
    final requestVersion = ++_requestVersion;
    setState(() {
      _loading = true;
      _loadingMore = false;
      _error = null;
      _nextCursor = null;
    });
    try {
      final page = await ref
          .read(followRepositoryProvider)
          .fetchConnections(following: _selectedTab == 1);
      if (!mounted || requestVersion != _requestVersion) return;
      setState(() {
        _members = List.unmodifiable(page.items);
        _nextCursor = page.nextCursor;
        _hasMore = page.nextCursor != null;
        _loading = false;
      });
      _loadNextIfViewportNeedsIt();
    } on CommunityRepositoryException catch (error, stackTrace) {
      debugPrint('Échec du chargement des abonnements : $error\n$stackTrace');
      if (mounted && requestVersion == _requestVersion) {
        setState(() {
          _loading = false;
          _error = error.message;
        });
      }
    }
  }

  Future<void> _loadNextPage() async {
    final cursor = _nextCursor;
    if (!_hasMore || _loadingMore || cursor == null || _error != null) return;
    final requestVersion = _requestVersion;
    setState(() => _loadingMore = true);
    try {
      final page = await ref
          .read(followRepositoryProvider)
          .fetchConnections(following: _selectedTab == 1, cursor: cursor);
      if (!mounted || requestVersion != _requestVersion) return;
      final ids = _members.map((member) => member.id).toSet();
      setState(() {
        _members = List.unmodifiable([
          ..._members,
          ...page.items.where((member) => ids.add(member.id)),
        ]);
        _nextCursor = page.nextCursor;
        _hasMore = page.nextCursor != null;
        _loadingMore = false;
      });
      _loadNextIfViewportNeedsIt();
    } on CommunityRepositoryException catch (error, stackTrace) {
      debugPrint('Échec du chargement de la suite : $error\n$stackTrace');
      if (mounted && requestVersion == _requestVersion) {
        setState(() {
          _loadingMore = false;
          _error = error.message;
        });
      }
    }
  }

  void _loadNextIfViewportNeedsIt() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      if (_scrollController.position.extentAfter < 300) {
        unawaited(_loadNextPage());
      }
    });
  }

  Future<void> _toggleFollowing(FollowMember member) async {
    final isFollowing = member.isFollowing == true;
    setState(() => _busyIds.add(member.id));
    try {
      await ref
          .read(followRepositoryProvider)
          .setFollowing(member, !isFollowing);
      await _loadFirstPage();
    } on CommunityRepositoryException catch (error, stackTrace) {
      debugPrint('Échec du désabonnement : $error\n$stackTrace');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(areneErrorMessage(error.message))),
        );
      }
    } finally {
      if (mounted) setState(() => _busyIds.remove(member.id));
    }
  }
}

class _FollowRow extends StatelessWidget {
  const _FollowRow({
    required this.member,
    required this.isBusy,
    required this.onOpen,
    required this.onToggleFollowing,
  });

  final FollowMember member;
  final bool isBusy;
  final VoidCallback onOpen;
  final VoidCallback onToggleFollowing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AreneTokens.space12),
      child: Row(
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: context.palette.cardRelief,
            backgroundImage: member.avatarUrl == null
                ? null
                : NetworkImage(member.avatarUrl!),
            child: member.avatarUrl == null
                ? Text(
                    member.name.isEmpty ? '?' : member.name.substring(0, 1),
                    style: Theme.of(context).textTheme.titleMedium,
                  )
                : null,
          ),
          const SizedBox(width: AreneTokens.space12),
          Expanded(
            child: InkWell(
              onTap: onOpen,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          member.name,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                      ),
                      if (member.verified) ...[
                        const SizedBox(width: AreneTokens.space4),
                        const CreatorEmblem(
                          rank: CreatorRank.creator,
                          size: 14,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: AreneTokens.space4),
                  Text(
                    member.followers == null
                        ? 'Nombre d’abonnés indisponible'
                        : '${_compactFollowerCount(member.followers!)} abonnés',
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: context.palette.secondaryText),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: AreneTokens.space8),
          if (member.isFollowing == true)
            OutlinedButton(
              onPressed: isBusy ? null : onToggleFollowing,
              child: Text(isBusy ? '…' : 'Suivi'),
            )
          else
            FilledButton(
              onPressed: isBusy ? null : onToggleFollowing,
              style: FilledButton.styleFrom(
                backgroundColor: AreneColors.action,
                foregroundColor: context.palette.followButtonForeground,
              ),
              child: Text(isBusy ? '…' : 'Suivre'),
            ),
        ],
      ),
    );
  }
}

TextStyle? _sectionStyle(BuildContext context) =>
    Theme.of(context).textTheme.titleMedium;

// Nombres abrégés à la française (« 2,4 k ») : une seule règle pour toute l'application.
String _compactFollowerCount(int count) => formatCompact(count);
