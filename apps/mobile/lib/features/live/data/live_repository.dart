import '../../duels/duels.dart' show DuelCamp;
import 'live_video_session.dart';
import '../domain/live_battle.dart';

class LiveBattleParticipants {
  const LiveBattleParticipants({
    required this.creatorAId,
    required this.creatorBId,
    this.creatorAAvatarUrl,
    this.creatorBAvatarUrl,
  });

  final String creatorAId;
  final String creatorBId;
  final String? creatorAAvatarUrl;
  final String? creatorBAvatarUrl;
}

class LiveRepositoryException implements Exception {
  const LiveRepositoryException(this.message);

  final String message;

  @override
  String toString() => message;
}

abstract interface class LiveRepository {
  Stream<LiveEvent> watchEvents(String battleId);

  Future<void> leaveBattle(String battleId);

  Future<LiveVideoAccess> requestVideoAccess(String battleId);

  Future<LiveBattleParticipants?> liveParticipants(String battleId);

  Future<bool> remindMe(String battleId);

  Future<void> markWatching(String battleId, DuelCamp camp);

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
