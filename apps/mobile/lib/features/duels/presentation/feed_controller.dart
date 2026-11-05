import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../../core/network/api_failure.dart';
import '../../../core/network/arene_network_client_provider.dart';
import '../data/api_duel_repository.dart';
import '../data/feed_repository.dart';

final feedRepositoryProvider = Provider<FeedRepository>(
  (ref) => ApiDuelRepository(ref.watch(areneNetworkClientProvider.future)),
);

final feedControllerProvider = ChangeNotifierProvider<FeedController>(
  (ref) => FeedController(ref.watch(feedRepositoryProvider)),
);

class FeedState {
  const FeedState({
    this.items = const [],
    this.nextCursor,
    this.hasMore = true,
    this.isLoading = false,
    this.isRefreshing = false,
    this.newItemsCount = 0,
    this.mode = FeedMode.forYou,
    this.trendingCreators = const [],
    this.trendingHashtags = const [],
    this.suggestedCreators = const [],
    this.remainingDuelsToVote = 0,
    this.verdictsAvailable = false,
    this.error,
  });

  final List<FeedEntry> items;
  final String? nextCursor;
  final bool hasMore;
  final bool isLoading;
  final bool isRefreshing;
  final int newItemsCount;
  final FeedMode mode;
  final List<FeedCreator> trendingCreators;
  final List<FeedHashtag> trendingHashtags;
  final List<FeedCreator> suggestedCreators;
  final int remainingDuelsToVote;
  final bool verdictsAvailable;
  final String? error;

  FeedState copyWith({
    List<FeedEntry>? items,
    String? nextCursor,
    bool clearNextCursor = false,
    bool? hasMore,
    bool? isLoading,
    bool? isRefreshing,
    int? newItemsCount,
    FeedMode? mode,
    List<FeedCreator>? trendingCreators,
    List<FeedHashtag>? trendingHashtags,
    List<FeedCreator>? suggestedCreators,
    int? remainingDuelsToVote,
    bool? verdictsAvailable,
    String? error,
    bool clearError = false,
  }) => FeedState(
    items: items ?? this.items,
    nextCursor: clearNextCursor ? null : nextCursor ?? this.nextCursor,
    hasMore: hasMore ?? this.hasMore,
    isLoading: isLoading ?? this.isLoading,
    isRefreshing: isRefreshing ?? this.isRefreshing,
    newItemsCount: newItemsCount ?? this.newItemsCount,
    mode: mode ?? this.mode,
    trendingCreators: trendingCreators ?? this.trendingCreators,
    trendingHashtags: trendingHashtags ?? this.trendingHashtags,
    suggestedCreators: suggestedCreators ?? this.suggestedCreators,
    remainingDuelsToVote: remainingDuelsToVote ?? this.remainingDuelsToVote,
    verdictsAvailable: verdictsAvailable ?? this.verdictsAvailable,
    error: clearError ? null : error ?? this.error,
  );
}

class FeedController extends ChangeNotifier with WidgetsBindingObserver {
  FeedController(this._repository, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final FeedRepository _repository;
  final DateTime Function() _clock;
  FeedState _state = const FeedState();
  var _initialized = false;
  var _requestVersion = 0;
  Timer? _newItemsTimer;
  DateTime? _backgroundedAt;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      _backgroundedAt ??= _clock();
    } else if (state == AppLifecycleState.resumed) {
      final backgroundedAt = _backgroundedAt;
      _backgroundedAt = null;
      if (backgroundedAt != null &&
          _clock().difference(backgroundedAt) > const Duration(minutes: 45)) {
        unawaited(refresh());
      } else {
        unawaited(checkForNewItems());
      }
    }
  }

  @override
  void dispose() {
    _newItemsTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  FeedState get state => _state;

  Future<void> initialize() async {
    if (!_initialized) {
      _initialized = true;
      WidgetsBinding.instance.addObserver(this);
      _newItemsTimer = Timer.periodic(
        const Duration(minutes: 2),
        (_) => unawaited(checkForNewItems()),
      );
    }
    if (_state.items.isNotEmpty) return;
    await loadNext();
  }

  Future<void> loadNext() async {
    if (_state.isLoading || _state.isRefreshing || !_state.hasMore) return;
    final requestVersion = _requestVersion;
    _setState(_state.copyWith(isLoading: true, clearError: true));

    try {
      final page = await _repository.page(_state.nextCursor, mode: _state.mode);
      if (requestVersion != _requestVersion) return;
      final existingIds = _state.items.map((item) => item.id).toSet();
      final appended = [
        ..._state.items,
        for (final item in page.items)
          if (existingIds.add(item.id)) item,
      ];
      _setState(
        _state.copyWith(
          items: List.unmodifiable(appended),
          nextCursor: page.nextCursor,
          clearNextCursor: page.nextCursor == null,
          hasMore: page.nextCursor != null,
          trendingCreators: page.trendingCreators,
          trendingHashtags: page.trendingHashtags,
          suggestedCreators: page.suggestedCreators,
          remainingDuelsToVote: page.remainingDuelsToVote,
          verdictsAvailable: page.verdictsAvailable,
          isLoading: false,
          clearError: true,
        ),
      );
    } on FeedRepositoryException catch (error) {
      if (requestVersion != _requestVersion) return;
      _setState(
        _state.copyWith(
          isLoading: false,
          error: areneErrorMessage(error.toString()),
        ),
      );
    }
  }

  Future<void> refresh({FeedMode? mode}) async {
    if (_state.isRefreshing) return;
    final selectedMode = mode ?? _state.mode;
    final requestVersion = ++_requestVersion;
    _setState(
      _state.copyWith(
        isRefreshing: true,
        isLoading: false,
        mode: selectedMode,
        clearError: true,
      ),
    );

    try {
      final page = await _repository.page(null, mode: selectedMode);
      if (requestVersion != _requestVersion) return;
      _setState(
        FeedState(
          items: List.unmodifiable(page.items),
          nextCursor: page.nextCursor,
          hasMore: page.nextCursor != null,
          newItemsCount: 0,
          mode: selectedMode,
          trendingCreators: page.trendingCreators,
          trendingHashtags: page.trendingHashtags,
          suggestedCreators: page.suggestedCreators,
          remainingDuelsToVote: page.remainingDuelsToVote,
          verdictsAvailable: page.verdictsAvailable,
        ),
      );
    } on FeedRepositoryException catch (error) {
      if (requestVersion != _requestVersion) return;
      _setState(
        _state.copyWith(
          isRefreshing: false,
          error: areneErrorMessage(error.toString()),
        ),
      );
    }
  }

  Future<void> checkForNewItems() async {
    if (_state.mode != FeedMode.forYou ||
        _state.isRefreshing ||
        _state.isLoading) {
      return;
    }
    final firstPublication = _state.items.cast<FeedEntry?>().firstWhere(
      (item) => item?.type == FeedItemType.publication,
      orElse: () => null,
    );
    if (firstPublication == null) return;
    final rawCreatedAt = firstPublication.serverContent?['createdAt'];
    final after =
        firstPublication.createdAt ??
        (rawCreatedAt is String ? DateTime.tryParse(rawCreatedAt) : null);
    if (after == null) return;
    try {
      final count = await _repository.countNewPosts(after);
      _setState(_state.copyWith(newItemsCount: count));
    } on FeedRepositoryException {
      // Le compteur reste discret si le serveur est indisponible.
    }
  }

  Future<void> recordViewed(List<String> postIds) async {
    final repository = switch (_repository) {
      FeedViewRepository value => value,
      _ => null,
    };
    if (postIds.isEmpty || repository == null) return;
    try {
      await repository.recordViewed(postIds);
    } on FeedRepositoryException catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stackTrace,
          library: 'feed views',
        ),
      );
    }
  }

  void removeItem(String id) {
    final items = _state.items.where((item) => item.id != id).toList();
    if (items.length == _state.items.length) return;
    _setState(_state.copyWith(items: List.unmodifiable(items)));
  }

  void _setState(FeedState value) {
    _state = value;
    notifyListeners();
  }
}
