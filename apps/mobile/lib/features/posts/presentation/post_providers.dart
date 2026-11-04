import 'package:flutter_riverpod/legacy.dart';

import '../../../core/network/arene_network_client_provider.dart';
import '../data/api_post_repository.dart';
import '../data/post_repository.dart';

final postRepositoryProvider = ChangeNotifierProvider<PostRepository>(
  (ref) => ApiPostRepository(ref.watch(areneNetworkClientProvider.future)),
);
