import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/arene_palette.dart';
import '../../../core/design/arene_colors.dart';
import '../../../core/design/arene_text.dart';
import '../../../core/design/tokens.dart';
import '../../../core/format/nombres.dart';
import '../../../core/widgets/creator_emblem.dart';
import '../../../core/network/api_failure.dart';
import '../data/search_repository.dart';

enum _SearchFilter { all, creators, posts, communities }

class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key});

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchResult {
  const _SearchResult({
    required this.id,
    required this.name,
    required this.detail,
    required this.type,
    required this.ownerId,
    this.body,
    this.avatarUrl,
    this.mediaUrl,
    required this.verified,
    required this.category,
    required this.followerCount,
    required this.memberCount,
    required this.isFollowing,
    required this.isMember,
  });

  final String id;
  final String name;
  final String detail;
  final _SearchFilter type;
  final String ownerId;
  final String? body;
  final String? avatarUrl;
  final String? mediaUrl;
  final bool verified;
  final String? category;
  final int followerCount;
  final int memberCount;
  final bool isFollowing;
  final bool isMember;
}

class _SearchPageState extends ConsumerState<SearchPage> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  Timer? _debounce;
  var _selectedFilter = _SearchFilter.all;
  final List<_SearchResult> _results = [];
  final Set<String> _following = {};
  final Set<String> _members = {};
  List<String> _recentSearches = [];
  String? _nextCursor;
  String? _errorMessage;
  var _isLoading = false;
  var _isLoadingMore = false;
  var _requestVersion = 0;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    unawaited(_loadRecentSearches());
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.palette.background,
      appBar: AppBar(
        leading: const BackButton(),
        title: const Text('Recherche'),
        titleTextStyle: AreneText.titleLarge.copyWith(
          fontFamily: AreneText.family,
          color: context.palette.text,
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AreneTokens.space12),
            child: TextField(
              controller: _controller,
              textInputAction: TextInputAction.search,
              onChanged: _onQueryChanged,
              onSubmitted: (_) => _search(),
              decoration: InputDecoration(
                hintText: 'Créateur, publication, communauté…',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_controller.text.isNotEmpty)
                      IconButton(
                        tooltip: 'Effacer la recherche',
                        onPressed: _clearQuery,
                        icon: const Icon(Icons.close),
                      ),
                    IconButton(
                      tooltip: 'Filtres',
                      onPressed: _showFilters,
                      icon: const Icon(Icons.tune),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SizedBox(
            height: 50,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AreneTokens.space12,
              ),
              child: Row(
                children: [
                  _FilterChip(
                    label: 'Tout',
                    value: _SearchFilter.all,
                    selected: _selectedFilter,
                    onSelected: _selectFilter,
                  ),
                  _FilterChip(
                    label: 'Créateurs',
                    value: _SearchFilter.creators,
                    selected: _selectedFilter,
                    onSelected: _selectFilter,
                  ),
                  _FilterChip(
                    label: 'Publications',
                    value: _SearchFilter.posts,
                    selected: _selectedFilter,
                    onSelected: _selectFilter,
                  ),
                  _FilterChip(
                    label: 'Communautés',
                    value: _SearchFilter.communities,
                    selected: _selectedFilter,
                    onSelected: _selectFilter,
                  ),
                ],
              ),
            ),
          ),
          Expanded(child: _buildResults()),
        ],
      ),
    );
  }

  Widget _buildResults() {
    final query = _controller.text.trim();
    if (query.isEmpty) {
      if (_recentSearches.isEmpty) {
        return Center(
          child: Text(
            'Recherche des créateurs, publications et communautés',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: context.palette.secondaryText),
          ),
        );
      }
      return ListView(
        padding: const EdgeInsets.all(AreneTokens.space16),
        children: [
          Text(
            'Recherches récentes',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          for (final recent in _recentSearches)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.history),
              title: Text(recent),
              onTap: () {
                _controller.text = recent;
                _onQueryChanged(recent);
                _search();
              },
            ),
          TextButton.icon(
            onPressed: _clearRecentSearches,
            icon: const Icon(Icons.delete_outline),
            label: const Text('Effacer l’historique'),
          ),
        ],
      );
    }
    if (query.length < 2) {
      return Center(
        child: Text(
          'Saisis au moins 2 caractères',
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: context.palette.secondaryText),
        ),
      );
    }
    if (_isLoading && _results.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_errorMessage != null && _results.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_errorMessage!, textAlign: TextAlign.center),
            const SizedBox(height: AreneTokens.space8),
            FilledButton(onPressed: _search, child: const Text('Réessayer')),
          ],
        ),
      );
    }
    if (!_isLoading && _results.isEmpty) {
      return Center(
        child: Text(
          'Aucun résultat pour « $query ». Essaie un autre mot.',
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: context.palette.secondaryText),
        ),
      );
    }
    return ListView.separated(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(horizontal: AreneTokens.space12),
      itemCount: _results.length + (_isLoadingMore ? 1 : 0),
      separatorBuilder: (context, index) =>
          Divider(height: 1, color: context.palette.line),
      itemBuilder: (context, index) {
        if (index >= _results.length) {
          return const Padding(
            padding: EdgeInsets.all(AreneTokens.space16),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        final result = _results[index];
        final isCreator = result.type == _SearchFilter.creators;
        final isCommunity = result.type == _SearchFilter.communities;
        return InkWell(
          onTap: () => _openResult(result),
          child: _SearchResultRow(
            result: result,
            actionLabel: isCreator
                ? (_following.contains(result.ownerId) ? 'Suivi' : 'Suivre')
                : isCommunity
                ? (_members.contains(result.ownerId) ? 'Membre' : 'Rejoindre')
                : null,
            onAction: () {
              if (isCreator) {
                _toggleFollowing(result);
              } else if (isCommunity) {
                _toggleMembership(result);
              } else {
                _openResult(result);
              }
            },
          ),
        );
      },
    );
  }

  void _onQueryChanged(String value) {
    _debounce?.cancel();
    _requestVersion++;
    setState(() {
      _results.clear();
      _nextCursor = null;
      _errorMessage = null;
      _isLoading = false;
      _isLoadingMore = false;
    });
    if (value.trim().length < 2) return;
    _debounce = Timer(const Duration(milliseconds: 350), _search);
  }

  void _clearQuery() {
    _controller.clear();
    _debounce?.cancel();
    _requestVersion++;
    setState(() {
      _results.clear();
      _nextCursor = null;
      _errorMessage = null;
      _isLoading = false;
      _isLoadingMore = false;
    });
  }

  Future<void> _search({bool loadMore = false}) async {
    final query = _controller.text.trim();
    if (query.length < 2 ||
        (loadMore && (_nextCursor == null || _isLoadingMore))) {
      return;
    }
    final version = loadMore ? _requestVersion : ++_requestVersion;
    setState(() {
      _errorMessage = null;
      if (loadMore) {
        _isLoadingMore = true;
      } else {
        _isLoading = true;
        _results.clear();
      }
    });
    try {
      final page = await ref
          .read(searchRepositoryProvider)
          .search(
            query: query,
            type: _selectedFilter.name,
            cursor: loadMore ? _nextCursor : null,
          );
      if (!mounted || version != _requestVersion) return;
      setState(() {
        final results = page.items.map(_toSearchResult).toList(growable: false);
        for (final result in results) {
          if (result.isFollowing) {
            _following.add(result.ownerId);
          } else {
            _following.remove(result.ownerId);
          }
          if (result.isMember) {
            _members.add(result.ownerId);
          } else {
            _members.remove(result.ownerId);
          }
        }
        _results.addAll(results);
        _nextCursor = page.nextCursor;
      });
      if (!loadMore) await _rememberSearch(query);
    } on SearchRepositoryException catch (error) {
      if (!mounted || version != _requestVersion) return;
      setState(() => _errorMessage = error.message);
    } on ApiFailure catch (error) {
      if (!mounted || version != _requestVersion) return;
      setState(() => _errorMessage = error.message);
    } finally {
      if (mounted && version == _requestVersion) {
        setState(() {
          _isLoading = false;
          _isLoadingMore = false;
        });
      }
    }
  }

  _SearchResult _toSearchResult(SearchResult result) {
    final type = switch (result.type) {
      'creators' => _SearchFilter.creators,
      'posts' => _SearchFilter.posts,
      'communities' => _SearchFilter.communities,
      _ => _SearchFilter.all,
    };
    final detail = switch (type) {
      _SearchFilter.creators =>
        'Créateur${result.category == null ? '' : ' · ${result.category}'} · ${formatCompact(result.followerCount)} abonnés',
      _SearchFilter.posts => 'Publication · ${_formatDate(result.createdAt)}',
      _SearchFilter.communities =>
        'Communauté · ${formatCompact(result.memberCount)} membres',
      _SearchFilter.all => 'Résultat',
    };
    return _SearchResult(
      id: result.id,
      name: result.title,
      detail: detail,
      type: type,
      ownerId: result.ownerId,
      body: result.body,
      avatarUrl: result.avatarUrl,
      mediaUrl: result.mediaUrl,
      verified: result.verified,
      category: result.category,
      followerCount: result.followerCount,
      memberCount: result.memberCount,
      isFollowing: result.isFollowing,
      isMember: result.isMember,
    );
  }

  String _formatDate(DateTime date) {
    final age = DateTime.now().difference(date);
    if (age.inMinutes < 60) return 'Il y a ${age.inMinutes} min';
    if (age.inHours < 24) return 'Il y a ${age.inHours} h';
    return 'Il y a ${age.inDays} j';
  }

  Future<void> _toggleFollowing(_SearchResult result) async {
    final following = !_following.contains(result.ownerId);
    setState(() {
      if (following) {
        _following.add(result.ownerId);
      } else {
        _following.remove(result.ownerId);
      }
    });
    try {
      await ref
          .read(searchRepositoryProvider)
          .setFollowing(result.ownerId, following: following);
    } on SearchRepositoryException catch (error) {
      if (!mounted) return;
      setState(() {
        if (following) {
          _following.remove(result.ownerId);
        } else {
          _following.add(result.ownerId);
        }
      });
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  Future<void> _toggleMembership(_SearchResult result) async {
    final joined = !_members.contains(result.ownerId);
    setState(() {
      if (joined) {
        _members.add(result.ownerId);
      } else {
        _members.remove(result.ownerId);
      }
    });
    try {
      await ref
          .read(searchRepositoryProvider)
          .setTribeMembership(result.ownerId, joined: joined);
    } on SearchRepositoryException catch (error) {
      if (!mounted) return;
      setState(() {
        if (joined) {
          _members.remove(result.ownerId);
        } else {
          _members.add(result.ownerId);
        }
      });
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  void _openResult(_SearchResult result) {
    if (result.type == _SearchFilter.creators ||
        result.type == _SearchFilter.communities) {
      context.push('/createur/${Uri.encodeComponent(result.ownerId)}');
    } else if (result.type == _SearchFilter.posts) {
      context.push('/publication/${Uri.encodeComponent(result.id)}');
    }
  }

  void _onScroll() {
    if (_scrollController.position.extentAfter < 300 && _nextCursor != null) {
      _search(loadMore: true);
    }
  }

  Future<void> _loadRecentSearches() async {
    final searches = await ref.read(recentSearchesStoreProvider).read();
    if (!mounted) return;
    setState(() => _recentSearches = searches);
  }

  Future<void> _rememberSearch(String query) async {
    final normalized = query.trim();
    final searches = [
      normalized,
      ..._recentSearches.where(
        (item) => item.toLowerCase() != normalized.toLowerCase(),
      ),
    ].take(8).toList();
    setState(() => _recentSearches = searches);
    await ref.read(recentSearchesStoreProvider).write(searches);
  }

  Future<void> _clearRecentSearches() async {
    await ref.read(recentSearchesStoreProvider).clear();
    if (mounted) setState(() => _recentSearches = []);
  }

  void _selectFilter(_SearchFilter filter) {
    _requestVersion++;
    setState(() => _selectedFilter = filter);
    _search();
  }

  Future<void> _showFilters() async {
    final selected = await showModalBottomSheet<_SearchFilter>(
      context: context,
      backgroundColor: context.palette.card,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (filter, label) in [
              (_SearchFilter.all, 'Tout'),
              (_SearchFilter.creators, 'Créateurs'),
              (_SearchFilter.posts, 'Publications'),
              (_SearchFilter.communities, 'Communautés'),
            ])
              ListTile(
                title: Text(label),
                trailing: filter == _selectedFilter
                    ? Icon(Icons.check, color: AreneColors.action)
                    : null,
                onTap: () => Navigator.pop(context, filter),
              ),
          ],
        ),
      ),
    );
    if (selected != null && mounted) _selectFilter(selected);
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.value,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final _SearchFilter value;
  final _SearchFilter selected;
  final ValueChanged<_SearchFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    final isSelected = value == selected;
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AreneTokens.space2),
        child: InkWell(
          borderRadius: BorderRadius.circular(AreneTokens.radiusPill),
          onTap: () => onSelected(value),
          child: Container(
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isSelected
                  ? context.palette.activeTabBackground
                  : context.palette.card,
              border: Border.all(
                color: isSelected
                    ? context.palette.activeTabBackground
                    : context.palette.line,
              ),
              borderRadius: BorderRadius.circular(AreneTokens.radiusPill),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: isSelected
                      ? context.palette.activeTabForeground
                      : context.palette.text,
                  fontWeight: isSelected ? FontWeight.bold : null,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SearchResultRow extends StatelessWidget {
  const _SearchResultRow({
    required this.result,
    required this.actionLabel,
    required this.onAction,
  });

  final _SearchResult result;
  final String? actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AreneTokens.space8),
      child: Row(
        children: [
          if (result.type == _SearchFilter.posts && result.mediaUrl != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(AreneTokens.radiusSmall),
              child: Image.network(
                result.mediaUrl!,
                width: 52,
                height: 64,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    _resultAvatar(context, result),
              ),
            )
          else
            _resultAvatar(context, result),
          const SizedBox(width: AreneTokens.space12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        result.name,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                    ),
                    if (result.verified) ...[
                      const SizedBox(width: AreneTokens.space4),
                      const CreatorEmblem(rank: CreatorRank.creator, size: 14),
                    ],
                  ],
                ),
                const SizedBox(height: AreneTokens.space4),
                Text(
                  result.body?.isNotEmpty == true
                      ? result.body!
                      : result.detail,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: context.palette.secondaryText),
                ),
              ],
            ),
          ),
          if (actionLabel != null) ...[
            const SizedBox(width: AreneTokens.space8),
            FilledButton(
              onPressed: onAction,
              style: FilledButton.styleFrom(
                backgroundColor:
                    actionLabel == 'Suivre' || actionLabel == 'Rejoindre'
                    ? AreneColors.action
                    : context.palette.cardRelief,
                foregroundColor:
                    actionLabel == 'Suivre' || actionLabel == 'Rejoindre'
                    ? Colors.white
                    : context.palette.text,
                minimumSize: const Size(0, 40),
                padding: const EdgeInsets.symmetric(
                  horizontal: AreneTokens.space8,
                ),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                visualDensity: VisualDensity.compact,
              ),
              child: Text(
                actionLabel!,
                maxLines: 1,
                softWrap: false,
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
          ] else
            Icon(Icons.chevron_right, color: context.palette.secondaryText),
        ],
      ),
    );
  }

  Widget _resultAvatar(BuildContext context, _SearchResult result) {
    final color = switch (result.type) {
      _SearchFilter.creators => AreneColors.action,
      _SearchFilter.posts => AreneColors.campA,
      _SearchFilter.communities => AreneColors.campB,
      _SearchFilter.all => context.palette.cardRelief,
    };
    final icon = switch (result.type) {
      _SearchFilter.creators => Icons.person,
      _SearchFilter.posts => Icons.play_arrow,
      _SearchFilter.communities => Icons.groups,
      _SearchFilter.all => Icons.search,
    };
    return CircleAvatar(
      radius: 29,
      backgroundColor: color.withValues(alpha: .24),
      child: result.avatarUrl == null
          ? Icon(icon, color: color)
          : ClipOval(
              child: Image.network(
                result.avatarUrl!,
                width: 58,
                height: 58,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    Icon(icon, color: color),
              ),
            ),
    );
  }
}
