import '../../duels/duels.dart' show DuelCamp;
import '../domain/live_battle.dart';

abstract interface class LiveRepository {
  Stream<LiveEvent> watchEvents(String battleId);

  Future<void> leaveBattle(String battleId);

  Future<void> sendDrum(String battleId, DuelCamp camp);

  Future<void> sendGift(
    String battleId,
    LiveGift gift,
    DuelCamp camp, {
    required String idempotencyKey,
  });

  Future<void> sendReaction(String battleId, LiveReaction reaction);

  Future<void> castVote(String battleId, DuelCamp camp);

  void dispose();
}
