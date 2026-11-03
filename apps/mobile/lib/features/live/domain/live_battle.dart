import '../../duels/duels.dart' show DuelCamp;

sealed class LiveEvent {
  const LiveEvent();

  LiveBattleState applyTo(LiveBattleState state);
}

final class LiveConnectionChanged extends LiveEvent {
  const LiveConnectionChanged(this.connected);

  final bool connected;

  @override
  LiveBattleState applyTo(LiveBattleState state) =>
      state.copyWith(connected: connected);
}

final class LiveBattleStatusChanged extends LiveEvent {
  const LiveBattleStatusChanged({required this.isLive});

  final bool isLive;

  @override
  LiveBattleState applyTo(LiveBattleState state) =>
      state.copyWith(hasServerState: true, isLive: isLive);
}

final class LiveCampIdentitiesConfigured extends LiveEvent {
  const LiveCampIdentitiesConfigured({
    required this.creatorAName,
    required this.campAName,
    required this.campAColorId,
    required this.creatorBName,
    required this.campBName,
    required this.campBColorId,
  });

  final String creatorAName;
  final String campAName;
  final String campAColorId;
  final String creatorBName;
  final String campBName;
  final String campBColorId;

  @override
  LiveBattleState applyTo(LiveBattleState state) => state.copyWith(
    hasServerState: true,
    creatorAName: creatorAName,
    campAName: campAName,
    campAColorId: campAColorId,
    creatorBName: creatorBName,
    campBName: campBName,
    campBColorId: campBColorId,
  );
}

final class LiveRoundStarted extends LiveEvent {
  const LiveRoundStarted(this.round);

  final int round;

  @override
  LiveBattleState applyTo(LiveBattleState state) => state.copyWith(
    hasServerState: true,
    round: round,
    performanceActive: false,
    voteOpen: false,
    voteClosed: false,
    voteRecorded: false,
    truthMomentReached: false,
    clearVotedCamp: true,
  );
}

final class LivePassageStarted extends LiveEvent {
  const LivePassageStarted({
    required this.round,
    required this.activeCamp,
    required this.remainingSeconds,
    required this.spectatorCount,
    required this.scoreA,
    required this.scoreB,
    this.hasAudienceCount = true,
    this.revealScores = true,
  });

  final int round;
  final DuelCamp activeCamp;
  final int remainingSeconds;
  final int spectatorCount;
  final int scoreA;
  final int scoreB;
  final bool hasAudienceCount;
  final bool revealScores;

  @override
  LiveBattleState applyTo(LiveBattleState state) => state.copyWith(
    hasServerState: true,
    isLive: true,
    performanceActive: true,
    round: round,
    activeCamp: activeCamp,
    passageRemainingSeconds: remainingSeconds,
    spectatorCount: spectatorCount,
    hasAudienceCount: hasAudienceCount,
    scoreA: revealScores ? scoreA : state.scoreA,
    scoreB: revealScores ? scoreB : state.scoreB,
    scoresVisible: revealScores || state.scoresVisible,
  );
}

final class LiveAudienceChanged extends LiveEvent {
  const LiveAudienceChanged(this.viewers);

  final int viewers;

  @override
  LiveBattleState applyTo(LiveBattleState state) => state.copyWith(
    hasServerState: true,
    spectatorCount: viewers,
    hasAudienceCount: true,
  );
}

final class LiveScoresRevealed extends LiveEvent {
  const LiveScoresRevealed({required this.scoreA, required this.scoreB});

  final int scoreA;
  final int scoreB;

  @override
  LiveBattleState applyTo(LiveBattleState state) => state.copyWith(
    hasServerState: true,
    scoreA: scoreA,
    scoreB: scoreB,
    scoresVisible: true,
    truthMomentReached: true,
  );
}

final class LiveTruthMomentReached extends LiveEvent {
  const LiveTruthMomentReached();

  @override
  LiveBattleState applyTo(LiveBattleState state) =>
      state.copyWith(hasServerState: true, truthMomentReached: true);
}

final class LivePassageCountdownTick extends LiveEvent {
  const LivePassageCountdownTick(this.secondsLeft);

  final int secondsLeft;

  @override
  LiveBattleState applyTo(LiveBattleState state) =>
      state.copyWith(passageRemainingSeconds: secondsLeft.clamp(0, 120));
}

final class LiveEnergyTick extends LiveEvent {
  const LiveEnergyTick({required this.camp, required this.percentage});

  final DuelCamp camp;
  final int percentage;

  @override
  LiveBattleState applyTo(LiveBattleState state) {
    final bounded = percentage.clamp(0, 100);
    return camp == DuelCamp.a
        ? state.copyWith(
            hasServerState: true,
            hasEnergy: true,
            energyA: bounded,
          )
        : state.copyWith(
            hasServerState: true,
            hasEnergy: true,
            energyB: bounded,
          );
  }
}

final class LiveVoteOpened extends LiveEvent {
  const LiveVoteOpened({required this.voterCount, required this.secondsLeft});

  final int voterCount;
  final int secondsLeft;

  @override
  LiveBattleState applyTo(LiveBattleState state) => state.copyWith(
    hasServerState: true,
    voteOpen: true,
    voteRecorded: false,
    voteClosed: false,
    performanceActive: false,
    voterCount: voterCount,
    voteRemainingSeconds: secondsLeft,
    truthMomentReached: false,
    clearVotedCamp: true,
  );
}

final class LiveVoteCountdownTick extends LiveEvent {
  const LiveVoteCountdownTick(this.secondsLeft);

  final int secondsLeft;

  @override
  LiveBattleState applyTo(LiveBattleState state) =>
      state.copyWith(voteRemainingSeconds: secondsLeft.clamp(0, 60));
}

final class LiveVoteRegistered extends LiveEvent {
  const LiveVoteRegistered({required this.camp, required this.voterCount});

  final DuelCamp camp;
  final int voterCount;

  @override
  LiveBattleState applyTo(LiveBattleState state) => state.copyWith(
    hasServerState: true,
    voteRecorded: true,
    votedCamp: camp,
    voterCount: voterCount,
  );
}

final class LiveVoteClosed extends LiveEvent {
  const LiveVoteClosed();

  @override
  LiveBattleState applyTo(LiveBattleState state) => state.copyWith(
    hasServerState: true,
    voteOpen: false,
    voteClosed: true,
    truthMomentReached: false,
  );
}

final class LiveGiftConfirmed extends LiveEvent {
  const LiveGiftConfirmed({
    required this.gift,
    required this.camp,
    required this.confirmation,
    required this.donorName,
    this.isHistorical = false,
  });

  final LiveGift gift;
  final DuelCamp camp;
  final int confirmation;
  final String donorName;
  final bool isHistorical;

  @override
  LiveBattleState applyTo(LiveBattleState state) =>
      state.copyWith(hasServerState: true, lastConfirmedGift: this);
}

final class LiveReactionSent extends LiveEvent {
  const LiveReactionSent({required this.reaction, required this.confirmation});

  final LiveReaction reaction;
  final int confirmation;

  @override
  LiveBattleState applyTo(LiveBattleState state) =>
      state.copyWith(hasServerState: true, lastReaction: this);
}

final class LiveBattleState {
  const LiveBattleState({
    this.connected = false,
    this.hasServerState = false,
    this.isLive = false,
    this.performanceActive = false,
    this.hasAudienceCount = false,
    this.hasEnergy = false,
    this.scoresVisible = false,
    this.truthMomentReached = false,
    this.round = 0,
    this.activeCamp = DuelCamp.a,
    this.creatorAName = 'Créateur A',
    this.campAName = 'Camp A',
    this.campAColorId = 'lagoon',
    this.creatorBName = 'Créateur B',
    this.campBName = 'Camp B',
    this.campBColorId = 'electric_blue',
    this.passageRemainingSeconds = 0,
    this.spectatorCount = 0,
    this.scoreA = 0,
    this.scoreB = 0,
    this.energyA = 0,
    this.energyB = 0,
    this.voteOpen = false,
    this.voteRecorded = false,
    this.voteClosed = false,
    this.voterCount = 0,
    this.voteRemainingSeconds = 0,
    this.votedCamp,
    this.lastConfirmedGift,
    this.lastReaction,
  });

  final bool connected;
  final bool hasServerState;
  final bool isLive;
  final bool performanceActive;
  final bool hasAudienceCount;
  final bool hasEnergy;
  final bool scoresVisible;
  final bool truthMomentReached;
  final int round;
  final DuelCamp activeCamp;
  final String creatorAName;
  final String campAName;
  final String campAColorId;
  final String creatorBName;
  final String campBName;
  final String campBColorId;
  final int passageRemainingSeconds;
  final int spectatorCount;
  final int scoreA;
  final int scoreB;
  final int energyA;
  final int energyB;
  final bool voteOpen;
  final bool voteRecorded;
  final bool voteClosed;
  final int voterCount;
  final int voteRemainingSeconds;
  final DuelCamp? votedCamp;
  final LiveGiftConfirmed? lastConfirmedGift;
  final LiveReactionSent? lastReaction;

  LiveBattleState copyWith({
    bool? connected,
    bool? hasServerState,
    bool? isLive,
    bool? performanceActive,
    bool? hasAudienceCount,
    bool? hasEnergy,
    bool? scoresVisible,
    bool? truthMomentReached,
    int? round,
    DuelCamp? activeCamp,
    String? creatorAName,
    String? campAName,
    String? campAColorId,
    String? creatorBName,
    String? campBName,
    String? campBColorId,
    int? passageRemainingSeconds,
    int? spectatorCount,
    int? scoreA,
    int? scoreB,
    int? energyA,
    int? energyB,
    bool? voteOpen,
    bool? voteRecorded,
    bool? voteClosed,
    int? voterCount,
    int? voteRemainingSeconds,
    DuelCamp? votedCamp,
    LiveGiftConfirmed? lastConfirmedGift,
    LiveReactionSent? lastReaction,
    bool clearVotedCamp = false,
  }) => LiveBattleState(
    connected: connected ?? this.connected,
    hasServerState: hasServerState ?? this.hasServerState,
    isLive: isLive ?? this.isLive,
    performanceActive: performanceActive ?? this.performanceActive,
    hasAudienceCount: hasAudienceCount ?? this.hasAudienceCount,
    hasEnergy: hasEnergy ?? this.hasEnergy,
    scoresVisible: scoresVisible ?? this.scoresVisible,
    truthMomentReached: truthMomentReached ?? this.truthMomentReached,
    round: round ?? this.round,
    activeCamp: activeCamp ?? this.activeCamp,
    creatorAName: creatorAName ?? this.creatorAName,
    campAName: campAName ?? this.campAName,
    campAColorId: campAColorId ?? this.campAColorId,
    creatorBName: creatorBName ?? this.creatorBName,
    campBName: campBName ?? this.campBName,
    campBColorId: campBColorId ?? this.campBColorId,
    passageRemainingSeconds:
        passageRemainingSeconds ?? this.passageRemainingSeconds,
    spectatorCount: spectatorCount ?? this.spectatorCount,
    scoreA: scoreA ?? this.scoreA,
    scoreB: scoreB ?? this.scoreB,
    energyA: energyA ?? this.energyA,
    energyB: energyB ?? this.energyB,
    voteOpen: voteOpen ?? this.voteOpen,
    voteRecorded: voteRecorded ?? this.voteRecorded,
    voteClosed: voteClosed ?? this.voteClosed,
    voterCount: voterCount ?? this.voterCount,
    voteRemainingSeconds: voteRemainingSeconds ?? this.voteRemainingSeconds,
    votedCamp: clearVotedCamp ? null : votedCamp ?? this.votedCamp,
    lastConfirmedGift: lastConfirmedGift ?? this.lastConfirmedGift,
    lastReaction: lastReaction ?? this.lastReaction,
  );
}

class LiveGift {
  const LiveGift({
    required this.id,
    required this.name,
    this.image,
    required this.priceFcfa,
    required this.energyGain,
    this.isSponsorGift = false,
    this.lightsUpArena = false,
  });

  final String id;
  final String name;
  final String? image;
  final int priceFcfa;
  final int energyGain;
  final bool isSponsorGift;
  final bool lightsUpArena;
}

enum LiveReaction { fire, heartEyes, clap, drum, wow }
