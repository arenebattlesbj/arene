import 'package:flutter_test/flutter_test.dart';

import 'package:arene_mobile/contracts/events.g.dart' as contracts;
import 'package:arene_mobile/features/live/data/api_live_repository.dart';
import 'package:arene_mobile/features/live/domain/live_battle.dart';

void main() {
  group('LiveEventSequencer', () {
    test('applies official events in order and ignores duplicates', () {
      final applied = <int>[];
      final sequencer = LiveEventSequencer(
        battleId: 'battle-1',
        onEvent: (event, {required replay}) =>
            applied.add((event as contracts.OfficialEvent).seq),
        onGap: () {},
      );

      sequencer
        ..add(_statusEvent(1))
        ..add(_statusEvent(2))
        ..add(_statusEvent(1));

      expect(applied, [1, 2]);
      expect(sequencer.lastSeq, 2);
    });

    test('buffers a sequence gap until the missing event is replayed', () {
      final applied = <int>[];
      final replayed = <int>[];
      var resyncRequests = 0;
      final sequencer = LiveEventSequencer(
        battleId: 'battle-1',
        onEvent: (event, {required replay}) {
          final seq = (event as contracts.OfficialEvent).seq;
          applied.add(seq);
          if (replay) replayed.add(seq);
        },
        onGap: () => resyncRequests++,
      );

      sequencer.add(_statusEvent(2));

      expect(applied, isEmpty);
      expect(resyncRequests, 1);
      expect(sequencer.lastSeq, 0);

      sequencer.addReplay([_statusEvent(1)]);

      expect(applied, [1, 2]);
      expect(replayed, [1]);
      expect(sequencer.lastSeq, 2);
    });

    test('keeps the last sequence across reconnection replay', () {
      final applied = <int>[];
      final sequencer = LiveEventSequencer(
        battleId: 'battle-1',
        initialSeq: 1,
        onEvent: (event, {required replay}) =>
            applied.add((event as contracts.OfficialEvent).seq),
        onGap: () {},
      );

      sequencer.addReplay([_statusEvent(1), _statusEvent(2)]);

      expect(applied, [2]);
      expect(sequencer.lastSeq, 2);
    });

    test('does not count ephemeral events in the official sequence', () {
      final applied = <contracts.ArenaEvent>[];
      final sequencer = LiveEventSequencer(
        battleId: 'battle-1',
        onEvent: (event, {required replay}) => applied.add(event),
        onGap: () {},
      );

      sequencer.add(
        contracts.AudienceCount(
          battleId: 'battle-1',
          at: DateTime.utc(2025, 1, 1),
          viewers: 12,
          supportersA: 4,
          supportersB: 3,
        ),
      );

      expect(applied, hasLength(1));
      expect(sequencer.lastSeq, 0);
    });

    test('rejects events belonging to another battle', () {
      final sequencer = LiveEventSequencer(
        battleId: 'battle-1',
        onEvent: (_, {required replay}) {},
        onGap: () {},
      );

      expect(
        () => sequencer.add(_statusEvent(1, battleId: 'battle-2')),
        throwsFormatException,
      );
    });
  });

  test('surfaces a server action rejection instead of confirming it', () {
    expect(
      () => requireLiveActionAccepted(
        {'accepted': false, 'reason': 'ALREADY_VOTED'},
        resultKey: 'accepted',
        action: 'Vote',
      ),
      throwsA(
        isA<LiveRepositoryException>().having(
          (error) => error.message,
          'message',
          contains('ALREADY_VOTED'),
        ),
      ),
    );
  });

  test('does not expose scores before the truth event', () {
    final initial = const LiveBattleState();
    final beforeTruth = const LiveRoundStarted(1).applyTo(initial);
    final afterTruth = const LiveScoresRevealed(
      scoreA: 7,
      scoreB: 4,
    ).applyTo(beforeTruth);

    expect(initial.scoresVisible, isFalse);
    expect(beforeTruth.scoresVisible, isFalse);
    expect(afterTruth.scoresVisible, isTrue);
    expect(afterTruth.scoreA, 7);
    expect(afterTruth.scoreB, 4);
  });
}

contracts.BattleStatusChanged _statusEvent(
  int seq, {
  String battleId = 'battle-1',
}) => contracts.BattleStatusChanged(
  battleId: battleId,
  seq: seq,
  at: DateTime.utc(2025, 1, 1),
  status: contracts.BattleStatus.live,
);
