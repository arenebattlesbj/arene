import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../../core/network/api_failure.dart';
import '../../../core/network/arene_network_client_provider.dart';
import '../data/api_duel_repository.dart';
import '../data/duel_repository.dart';
import '../domain/duel.dart';
import '../domain/vote_state.dart';

final duelRepositoryProvider = Provider<DuelRepository>(
  (ref) => ApiDuelRepository(ref.watch(areneNetworkClientProvider.future)),
);

typedef DuelClock = DateTime Function();

final duelClockProvider = Provider<DuelClock>(
  (ref) =>
      () => DateTime.now(),
);

final duelPredictionRepositoryProvider = Provider<DuelPredictionRepository>(
  (ref) => ApiDuelRepository(ref.watch(areneNetworkClientProvider.future)),
);

final duelsProvider = FutureProvider<List<Duel>>(
  (ref) => ref.watch(duelRepositoryProvider).fetchDuels(),
);

final duelsControllerProvider = ChangeNotifierProvider<DuelsController>(
  (ref) => DuelsController(ref.watch(duelRepositoryProvider)),
);

class DuelsState {
  const DuelsState({
    this.items = const [],
    this.nextCursor,
    this.hasMore = true,
    this.isLoading = false,
    this.hasLoaded = false,
    this.error,
  });

  final List<Duel> items;
  final String? nextCursor;
  final bool hasMore;
  final bool isLoading;
  final bool hasLoaded;
  final String? error;

  DuelsState copyWith({
    List<Duel>? items,
    String? nextCursor,
    bool clearNextCursor = false,
    bool? hasMore,
    bool? isLoading,
    bool? hasLoaded,
    String? error,
    bool clearError = false,
  }) => DuelsState(
    items: items ?? this.items,
    nextCursor: clearNextCursor ? null : nextCursor ?? this.nextCursor,
    hasMore: hasMore ?? this.hasMore,
    isLoading: isLoading ?? this.isLoading,
    hasLoaded: hasLoaded ?? this.hasLoaded,
    error: clearError ? null : error ?? this.error,
  );
}

class DuelsController extends ChangeNotifier {
  DuelsController(this._repository);

  final DuelRepository _repository;
  DuelsState _state = const DuelsState();

  DuelsState get state => _state;

  Future<void> loadNext() async {
    if (_state.isLoading || !_state.hasMore) return;
    _setState(_state.copyWith(isLoading: true, clearError: true));

    try {
      final page = await _fetchPage(_state.nextCursor);
      final ids = _state.items.map((duel) => duel.id).toSet();
      final items = [
        ..._state.items,
        for (final duel in page.items)
          if (ids.add(duel.id)) duel,
      ];
      _setState(
        _state.copyWith(
          items: List.unmodifiable(items),
          nextCursor: page.nextCursor,
          clearNextCursor: page.nextCursor == null,
          hasMore: page.nextCursor != null,
          isLoading: false,
          hasLoaded: true,
          clearError: true,
        ),
      );
    } on DuelRepositoryException catch (error) {
      _setState(
        _state.copyWith(
          isLoading: false,
          hasLoaded: true,
          error: areneErrorMessage(error.message),
        ),
      );
    }
  }

  Future<DuelPage> _fetchPage(String? cursor) async {
    final repository = _repository;
    if (repository is PaginatedDuelRepository) {
      return repository.fetchDuelsPage(cursor);
    }
    if (cursor != null) return const DuelPage(items: [], nextCursor: null);
    return DuelPage(items: await _repository.fetchDuels(), nextCursor: null);
  }

  void _setState(DuelsState value) {
    _state = value;
    notifyListeners();
  }
}

final duelVoteProvider =
    NotifierProvider<DuelVoteController, Map<String, DuelVoteState>>(
      DuelVoteController.new,
    );

class DuelVoteController extends Notifier<Map<String, DuelVoteState>> {
  @override
  Map<String, DuelVoteState> build() => const {};

  void select(Duel duel, String candidateId) {
    final current = stateFor(duel.id);
    if (current.status == DuelVoteStatus.sending ||
        current.status == DuelVoteStatus.recorded ||
        duel.selectedCandidateId != null ||
        duel.candidate(candidateId) == null) {
      return;
    }
    state = {
      ...state,
      duel.id: current.copyWith(
        status: DuelVoteStatus.selected,
        selectedCandidateId: candidateId,
        clearError: true,
      ),
    };
  }

  Future<void> submit(Duel duel) async {
    final current = stateFor(duel.id);
    final candidateId = current.selectedCandidateId;
    if (candidateId == null ||
        current.status == DuelVoteStatus.sending ||
        current.status == DuelVoteStatus.recorded ||
        duel.selectedCandidateId != null) {
      return;
    }
    _update(
      duel.id,
      current.copyWith(status: DuelVoteStatus.sending, clearError: true),
    );

    try {
      final receipt = await ref
          .read(duelRepositoryProvider)
          .submitVote(duel.id, candidateId);
      _update(
        duel.id,
        stateFor(duel.id).copyWith(
          status: DuelVoteStatus.recorded,
          receipt: receipt,
          clearError: true,
        ),
      );
    } on DuelRepositoryException catch (error) {
      _update(
        duel.id,
        stateFor(duel.id).copyWith(
          status: DuelVoteStatus.failed,
          errorMessage: areneErrorMessage(error.message),
        ),
      );
    }
  }

  DuelVoteState stateFor(String duelId) =>
      state[duelId] ?? const DuelVoteState();

  void _update(String duelId, DuelVoteState value) {
    state = {...state, duelId: value};
  }
}
