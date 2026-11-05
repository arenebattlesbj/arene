import 'package:arene_api_client/arene_api_client.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/api_failure.dart';
import '../../core/network/notification_api_service.dart';

final notificationInboxProvider =
    AsyncNotifierProvider<NotificationInboxController, NotificationInboxState>(
      NotificationInboxController.new,
      retry: (_, _) => null,
    );

final notificationPreferencesProvider =
    AsyncNotifierProvider<
      NotificationPreferencesController,
      NotificationPreferencesState
    >(NotificationPreferencesController.new, retry: (_, _) => null);

final notificationUnreadCountProvider = FutureProvider<int>((ref) async {
  final service = await ref.read(notificationApiServiceProvider.future);
  return service.loadUnreadCount();
}, retry: (_, _) => null);

class NotificationInboxState {
  const NotificationInboxState({
    required this.items,
    required this.nextCursor,
    this.filter = 'all',
    this.locallyReadIds = const {},
    this.isLoadingMore = false,
    this.isMarkingAllRead = false,
    this.loadMoreError,
    this.actionError,
  });

  final List<NotificationResponse> items;
  final String? nextCursor;
  final String filter;
  final Set<String> locallyReadIds;
  final bool isLoadingMore;
  final bool isMarkingAllRead;
  final String? loadMoreError;
  final String? actionError;

  bool get hasUnread => items.any(
    (item) => item.readAt == null && !locallyReadIds.contains(item.id),
  );

  NotificationInboxState copyWith({
    List<NotificationResponse>? items,
    String? nextCursor,
    String? filter,
    bool clearNextCursor = false,
    Set<String>? locallyReadIds,
    bool? isLoadingMore,
    bool? isMarkingAllRead,
    String? loadMoreError,
    bool clearLoadMoreError = false,
    String? actionError,
    bool clearActionError = false,
  }) => NotificationInboxState(
    items: items ?? this.items,
    nextCursor: clearNextCursor ? null : nextCursor ?? this.nextCursor,
    filter: filter ?? this.filter,
    locallyReadIds: locallyReadIds ?? this.locallyReadIds,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    isMarkingAllRead: isMarkingAllRead ?? this.isMarkingAllRead,
    loadMoreError: clearLoadMoreError
        ? null
        : loadMoreError ?? this.loadMoreError,
    actionError: clearActionError ? null : actionError ?? this.actionError,
  );
}

class NotificationInboxController
    extends AsyncNotifier<NotificationInboxState> {
  static const _pageSize = 20;
  var _filter = 'all';

  @override
  Future<NotificationInboxState> build() async {
    final service = await _service();
    final page = await service.loadInbox(limit: _pageSize, filter: _filter);
    return NotificationInboxState(
      items: page.items,
      nextCursor: page.nextCursor,
      filter: _filter,
    );
  }

  Future<void> setFilter(String filter) async {
    if (!const {'all', 'duels', 'communities', 'system'}.contains(filter) ||
        filter == _filter) {
      return;
    }
    _filter = filter;
    state = const AsyncLoading();
    state = await AsyncValue.guard(build);
  }

  Future<void> retry() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(build);
  }

  Future<void> loadMore() async {
    final current = state.asData?.value;
    if (current == null ||
        current.nextCursor == null ||
        current.isLoadingMore) {
      return;
    }

    state = AsyncData(
      current.copyWith(
        isLoadingMore: true,
        clearLoadMoreError: true,
        clearActionError: true,
      ),
    );
    try {
      final page = await (await _service()).loadInbox(
        cursor: current.nextCursor,
        limit: _pageSize,
        filter: current.filter,
      );
      final latest = state.asData?.value ?? current;
      state = AsyncData(
        latest.copyWith(
          items: [...latest.items, ...page.items],
          nextCursor: page.nextCursor,
          clearNextCursor: page.nextCursor == null,
          isLoadingMore: false,
        ),
      );
    } on ApiFailure catch (failure) {
      final latest = state.asData?.value ?? current;
      state = AsyncData(
        latest.copyWith(
          isLoadingMore: false,
          loadMoreError: areneErrorMessage(failure),
        ),
      );
    }
  }

  Future<bool> markRead(String id) async {
    final current = state.asData?.value;
    if (current == null) return false;
    final matchingItems = current.items.where((item) => item.id == id);
    if (matchingItems.isEmpty) return false;
    final item = matchingItems.first;
    if (item.readAt != null || current.locallyReadIds.contains(id)) return true;

    state = AsyncData(current.copyWith(clearActionError: true));
    try {
      await (await _service()).markRead(id);
      final latest = state.asData?.value ?? current;
      state = AsyncData(
        latest.copyWith(
          locallyReadIds: {...latest.locallyReadIds, id},
          clearActionError: true,
        ),
      );
      return true;
    } on ApiFailure catch (failure) {
      final latest = state.asData?.value ?? current;
      state = AsyncData(
        latest.copyWith(actionError: areneErrorMessage(failure)),
      );
      return false;
    }
  }

  Future<bool> markAllRead() async {
    final current = state.asData?.value;
    if (current == null || current.isMarkingAllRead) return false;
    state = AsyncData(
      current.copyWith(isMarkingAllRead: true, clearActionError: true),
    );
    try {
      await (await _service()).markAllRead();
      final latest = state.asData?.value ?? current;
      state = AsyncData(
        latest.copyWith(
          locallyReadIds: {
            ...latest.locallyReadIds,
            for (final item in latest.items) item.id,
          },
          isMarkingAllRead: false,
          clearActionError: true,
        ),
      );
      return true;
    } on ApiFailure catch (failure) {
      final latest = state.asData?.value ?? current;
      state = AsyncData(
        latest.copyWith(
          isMarkingAllRead: false,
          actionError: areneErrorMessage(failure),
        ),
      );
      return false;
    }
  }

  Future<NotificationApiService> _service() =>
      ref.read(notificationApiServiceProvider.future);
}

class NotificationPreferencesState {
  const NotificationPreferencesState({
    required this.items,
    this.savingCategory,
    this.errorMessage,
  });

  final List<NotificationPushPreference> items;
  final String? savingCategory;
  final String? errorMessage;

  NotificationPreferencesState copyWith({
    List<NotificationPushPreference>? items,
    String? savingCategory,
    bool clearSavingCategory = false,
    String? errorMessage,
    bool clearErrorMessage = false,
  }) => NotificationPreferencesState(
    items: items ?? this.items,
    savingCategory: clearSavingCategory
        ? null
        : savingCategory ?? this.savingCategory,
    errorMessage: clearErrorMessage ? null : errorMessage ?? this.errorMessage,
  );
}

class NotificationPreferencesController
    extends AsyncNotifier<NotificationPreferencesState> {
  @override
  Future<NotificationPreferencesState> build() async =>
      NotificationPreferencesState(
        items: await (await _service()).loadPreferences(),
      );

  Future<void> retry() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(build);
  }

  Future<bool> setPreference({
    required String category,
    required bool pushEnabled,
  }) async {
    final current = state.asData?.value;
    if (current == null || current.savingCategory != null) return false;
    state = AsyncData(
      current.copyWith(savingCategory: category, clearErrorMessage: true),
    );
    try {
      final service = await _service();
      await service.setPreference(category: category, pushEnabled: pushEnabled);
      final refreshedItems = await service.loadPreferences();
      state = AsyncData(NotificationPreferencesState(items: refreshedItems));
      return true;
    } on ApiFailure catch (failure) {
      state = AsyncData(
        current.copyWith(
          errorMessage: areneErrorMessage(failure),
          clearSavingCategory: true,
        ),
      );
      return false;
    }
  }

  Future<NotificationApiService> _service() =>
      ref.read(notificationApiServiceProvider.future);
}
