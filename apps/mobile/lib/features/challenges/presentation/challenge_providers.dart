import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/arene_network_client_provider.dart';
import '../data/challenge_repository.dart';
import '../domain/challenge.dart';

final challengeRepositoryProvider = Provider<ChallengeRepository>(
  (ref) => ApiChallengeRepository(ref.watch(areneNetworkClientProvider.future)),
);

final dailyChallengesProvider = FutureProvider<DailyChallenges>(
  (ref) => ref.watch(challengeRepositoryProvider).fetchDailyChallenges(),
);

final joinedChallengeCampProvider = FutureProvider<ChallengeCamp?>(
  (ref) => ref.watch(challengeRepositoryProvider).fetchJoinedCamp(),
);

final weeklyChallengeCampProvider = FutureProvider<ChallengeWeeklyCamp?>(
  (ref) => ref.watch(challengeRepositoryProvider).fetchCurrentCamp(),
);
