import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/profile_repository.dart';
import '../domain/profile.dart';
import '../../../core/network/arene_network_client_provider.dart';

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => ApiProfileRepository(ref.watch(areneNetworkClientProvider.future)),
);

final myProfileProvider = FutureProvider<UserProfile>(
  (ref) => ref.watch(profileRepositoryProvider).fetchMyProfile(),
);

final creatorProfileProvider = FutureProvider.family<CreatorProfile?, String>(
  (ref, id) => ref.watch(profileRepositoryProvider).fetchCreator(id),
);
