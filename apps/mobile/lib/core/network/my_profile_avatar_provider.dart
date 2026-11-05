import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'arene_network_client_provider.dart';

class MyProfileAvatar {
  const MyProfileAvatar({required this.initial, this.url});

  final String initial;
  final String? url;
}

final myProfileAvatarProvider = FutureProvider<MyProfileAvatar>((ref) async {
  final client = await ref.watch(areneNetworkClientProvider.future);
  final response = await client.api.getProfilsApi().profilesControllerMe();
  final profile = response.data;
  if (profile == null) {
    throw const FormatException('Le serveur n’a pas renvoyé le profil.');
  }
  final initial = profile.name.isEmpty
      ? '?'
      : String.fromCharCode(profile.name.runes.first).toUpperCase();
  return MyProfileAvatar(initial: initial, url: profile.avatarUrl);
});
