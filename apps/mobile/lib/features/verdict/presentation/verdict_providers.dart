import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/arene_network_client_provider.dart';
import '../data/api_verdict_repository.dart';
import '../data/verdict_repository.dart';
import '../domain/official_verdict.dart';
import '../domain/verdict.dart';

final verdictRepositoryProvider = Provider<VerdictRepository>(
  (ref) => ApiVerdictRepository(
    ref.watch(areneNetworkClientProvider.future),
    tokenStore: ref.watch(networkTokenStoreProvider),
  ),
);

final dayVerdictsProvider = FutureProvider<VerdictDay>(
  (ref) => ref.watch(verdictRepositoryProvider).fetchDayVerdicts(),
);

final verdictClockProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);

final officialDuelVerdictProvider =
    FutureProvider.family<OfficialVerdict, String>(
      (ref, duelId) =>
          ref.watch(verdictRepositoryProvider).fetchDuelVerdict(duelId),
    );

final currentFlairProvider = FutureProvider<int>(
  (ref) => ref.watch(verdictRepositoryProvider).fetchCurrentFlair(),
);
