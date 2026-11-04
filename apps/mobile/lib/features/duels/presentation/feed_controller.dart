import 'package:flutter/foundation.dart';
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
    this.error,
  });

  final List<FeedEntry> items;
  final String? nextCursor;
  final bool hasMore;
  final bool isLoading;
  final bool isRefreshing;
  final String? error;

  FeedState copyWith({
    List<FeedEntry>? items,
    String? nextCursor,
    bool clearNextCursor = false,
    bool? hasMore,
    bool? isLoading,
    bool? isRefreshing,
    String? error,
    bool clearError = false,
  }) => FeedState(
    items: items ?? this.items,
    nextCursor: clearNextCursor ? null : nextCursor ?? this.nextCursor,
    hasMore: hasMore ?? this.hasMore,
    isLoading: isLoading ?? this.isLoading,
    isRefreshing: isRefreshing ?? this.isRefreshing,
    error: clearError ? null : error ?? this.error,
  );
}

class FeedController extends ChangeNotifier {
  FeedController(this._repository);

  final FeedRepository _repository;
  FeedState _state = const FeedState();
  var _initialized = false;
  var _requestVersion = 0;

  FeedState get state => _state;

  Future<void> initialize() async {
    if (_initialized && _state.items.isNotEmpty) return;
    _initialized = true;
    await loadNext();
  }

  Future<void> loadNext() async {
    if (_state.isLoading || _state.isRefreshing || !_state.hasMore) return;
    final requestVersion = _requestVersion;
    _setState(_state.copyWith(isLoading: true, clearError: true));

    try {
      final page = await _repository.page(_state.nextCursor);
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

  Future<void> refresh() async {
    if (_state.isRefreshing) return;
    final requestVersion = ++_requestVersion;
    _setState(
      _state.copyWith(isRefreshing: true, isLoading: false, clearError: true),
    );

    try {
      final page = await _repository.page(null);
      if (requestVersion != _requestVersion) return;
      _setState(
        FeedState(
          items: List.unmodifiable(page.items),
          nextCursor: page.nextCursor,
          hasMore: page.nextCursor != null,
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
