import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/arene_network_client_provider.dart';
import '../data/api_live_repository.dart';
import '../data/gift_cry_player.dart';
import '../data/live_announcements_repository.dart';
import '../data/live_repository.dart';
import '../data/live_video_session.dart';
import '../domain/live_battle.dart';
import '../../shop/shop.dart';

final giftCryPlayerProvider = Provider<GiftCryPlayer>((ref) {
  final player = DeviceGiftCryPlayer();
  ref.onDispose(() => unawaited(player.dispose()));
  return player;
});

final liveRepositoryProvider = Provider<LiveRepository>((ref) {
  final repository = ApiLiveRepository(
    client: ref.watch(areneNetworkClientProvider.future),
    tokenStore: ref.watch(networkTokenStoreProvider),
    giftCatalog: {
      for (final gift in giftCatalog)
        gift.id: LiveGift(
          id: gift.id,
          name: gift.name,
          image: gift.image,
          priceFcfa: gift.priceFcfa,
          energyGain: gift.energyGain,
          isSponsorGift: gift.isSponsorGift,
          lightsUpArena: gift.lightsUpArena,
        ),
    },
  );
  ref.onDispose(repository.dispose);
  return repository;
});

final liveVideoSessionFactoryProvider = Provider<LiveVideoSessionFactory>(
  (ref) => AgoraLiveVideoSession.new,
);

final liveAnnouncementsProvider =
    FutureProvider.autoDispose<LiveAnnouncements>((ref) {
      final repository = LiveAnnouncementsRepository(
        ref.watch(areneNetworkClientProvider.future),
      );
      return repository.load();
    });

final liveEventsProvider = StreamProvider.autoDispose.family<LiveEvent, String>(
  (ref, battleId) {
    final repository = ref.watch(liveRepositoryProvider);
    ref.onDispose(() => unawaited(repository.leaveBattle(battleId)));
    return repository.watchEvents(battleId);
  },
);
