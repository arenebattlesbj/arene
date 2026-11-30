import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/fake_live_repository.dart';
import '../data/live_repository.dart';
import '../domain/live_battle.dart';

final liveRepositoryProvider = Provider<LiveRepository>((ref) {
  final repository = FakeLiveRepository();
  ref.onDispose(repository.dispose);
  return repository;
});

final liveEventsProvider = StreamProvider.family<LiveEvent, String>(
  (ref, battleId) => ref.watch(liveRepositoryProvider).watchEvents(battleId),
);
