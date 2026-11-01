import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/fake_live_repository.dart';
import '../data/gift_cry_player.dart';
import '../data/live_repository.dart';
import '../domain/live_battle.dart';

final giftCryPlayerProvider = Provider<GiftCryPlayer>((ref) {
  final player = DeviceGiftCryPlayer();
  ref.onDispose(() => unawaited(player.dispose()));
  return player;
});

final liveRepositoryProvider = Provider<LiveRepository>((ref) {
  final repository = FakeLiveRepository();
  ref.onDispose(repository.dispose);
  return repository;
});

final liveEventsProvider = StreamProvider.family<LiveEvent, String>(
  (ref, battleId) => ref.watch(liveRepositoryProvider).watchEvents(battleId),
);
