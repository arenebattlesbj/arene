import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/arene_network_client_provider.dart';
import '../data/api_post_repository.dart';
import '../data/post_repository.dart';

final postRepositoryProvider = Provider<PostRepository>(
  (ref) => ApiPostRepository(ref.watch(areneNetworkClientProvider.future)),
);
