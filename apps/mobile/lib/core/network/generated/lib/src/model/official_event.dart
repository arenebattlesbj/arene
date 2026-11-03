//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:arene_api_client/src/model/battleconfigured.dart';
import 'package:arene_api_client/src/model/arenatierreached.dart';
import 'package:arene_api_client/src/model/challengeselected.dart';
import 'package:arene_api_client/src/model/streamcut.dart';
import 'package:arene_api_client/src/model/battleended.dart';
import 'package:arene_api_client/src/model/giftconfirmed.dart';
import 'package:arene_api_client/src/model/verdictsealed.dart';
import 'package:arene_api_client/src/model/battlestatuschanged.dart';
import 'package:arene_api_client/src/model/supporterscupawarded.dart';
import 'package:arene_api_client/src/model/roundrevealed.dart';
import 'package:arene_api_client/src/model/voteopened.dart';
import 'package:arene_api_client/src/model/performancestarted.dart';
import 'package:arene_api_client/src/model/roundpaused.dart';
import 'package:arene_api_client/src/model/verdictrevealed.dart';
import 'package:arene_api_client/src/model/momenttriggered.dart';
import 'package:arene_api_client/src/model/challengepollopened.dart';
import 'package:arene_api_client/src/model/roundstarted.dart';
import 'package:arene_api_client/src/model/voteclosed.dart';
import 'package:arene_api_client/src/model/gageselected.dart';
import 'package:arene_api_client/src/model/roundresumed.dart';
import 'package:arene_api_client/src/model/roundreplayed.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'official_event.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class OfficialEvent {
  /// Returns a new [OfficialEvent] instance.
  OfficialEvent({

    required  this.type,

    required  this.battleId,

    required  this.seq,

    required  this.at,

    required  this.specialEvent,

    required  this.publicWeightPercent,

    required  this.juryWeightPercent,

    required  this.creatorAName,

    required  this.creatorACampName,

    required  this.creatorACampColorId,

    required  this.creatorBName,

    required  this.creatorBCampName,

    required  this.creatorBCampColorId,

    required  this.status,

    required  this.moment,

    required  this.round,

    required  this.weight,

    required  this.kind,

    required  this.side,

    required  this.endsAt,

    required  this.closesAt,

    required  this.reason,

    required  this.resumeBy,

    required  this.winner,

    required  this.publicShareA,

    required  this.juryShareA,

    required  this.juryCounted,

    required  this.scoreA,

    required  this.scoreB,

    required  this.pointsA,

    required  this.pointsB,

    required  this.pollId,

    required  this.options,

    required  this.option,

    required  this.tier,

    required  this.giftId,

    required  this.donorName,

    required  this.itemCode,

    required  this.giftTier,

    required  this.energyGain,

    required  this.decidedByTiebreak,

    required  this.energyA,

    required  this.energyB,

    required  this.label,

    required  this.verdictId,

    required  this.revealAt,

    required  this.nonce,

    required  this.ciphertext,

    required  this.authTag,

    required  this.revealedAt,

    required  this.key,

    required  this.resultJson,
  });

  @JsonKey(
    
    name: r'type',
    required: true,
    includeIfNull: false,
  )


  final OfficialEventTypeEnum type;



  @JsonKey(
    
    name: r'battleId',
    required: true,
    includeIfNull: false,
  )


  final String battleId;



          // minimum: 1
  @JsonKey(
    
    name: r'seq',
    required: true,
    includeIfNull: false,
  )


  final int seq;



  @JsonKey(
    
    name: r'at',
    required: true,
    includeIfNull: false,
  )


  final DateTime at;



  @JsonKey(
    
    name: r'specialEvent',
    required: true,
    includeIfNull: false,
  )


  final bool specialEvent;



  @JsonKey(
    
    name: r'publicWeightPercent',
    required: true,
    includeIfNull: false,
  )


  final int publicWeightPercent;



  @JsonKey(
    
    name: r'juryWeightPercent',
    required: true,
    includeIfNull: false,
  )


  final int juryWeightPercent;



  @JsonKey(
    
    name: r'creatorAName',
    required: true,
    includeIfNull: false,
  )


  final String creatorAName;



  @JsonKey(
    
    name: r'creatorACampName',
    required: true,
    includeIfNull: false,
  )


  final String creatorACampName;



  @JsonKey(
    
    name: r'creatorACampColorId',
    required: true,
    includeIfNull: false,
  )


  final OfficialEventCreatorACampColorIdEnum creatorACampColorId;



  @JsonKey(
    
    name: r'creatorBName',
    required: true,
    includeIfNull: false,
  )


  final String creatorBName;



  @JsonKey(
    
    name: r'creatorBCampName',
    required: true,
    includeIfNull: false,
  )


  final String creatorBCampName;



  @JsonKey(
    
    name: r'creatorBCampColorId',
    required: true,
    includeIfNull: false,
  )


  final OfficialEventCreatorBCampColorIdEnum creatorBCampColorId;



  @JsonKey(
    
    name: r'status',
    required: true,
    includeIfNull: false,
  )


  final OfficialEventStatusEnum status;



  @JsonKey(
    
    name: r'moment',
    required: true,
    includeIfNull: false,
  )


  final OfficialEventMomentEnum moment;



  @JsonKey(
    
    name: r'round',
    required: true,
    includeIfNull: false,
  )


  final int round;



  @JsonKey(
    
    name: r'weight',
    required: true,
    includeIfNull: false,
  )


  final int weight;



  @JsonKey(
    
    name: r'kind',
    required: true,
    includeIfNull: false,
  )


  final OfficialEventKindEnum kind;



  @JsonKey(
    
    name: r'side',
    required: true,
    includeIfNull: false,
  )


  final OfficialEventSideEnum side;



  @JsonKey(
    
    name: r'endsAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime endsAt;



  @JsonKey(
    
    name: r'closesAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime closesAt;



  @JsonKey(
    
    name: r'reason',
    required: true,
    includeIfNull: false,
  )


  final String reason;



  @JsonKey(
    
    name: r'resumeBy',
    required: true,
    includeIfNull: false,
  )


  final DateTime resumeBy;



  @JsonKey(
    
    name: r'winner',
    required: true,
    includeIfNull: false,
  )


  final OfficialEventWinnerEnum winner;



  @JsonKey(
    
    name: r'publicShareA',
    required: true,
    includeIfNull: false,
  )


  final int publicShareA;



  @JsonKey(
    
    name: r'juryShareA',
    required: true,
    includeIfNull: false,
  )


  final int juryShareA;



  @JsonKey(
    
    name: r'juryCounted',
    required: true,
    includeIfNull: false,
  )


  final bool juryCounted;



  @JsonKey(
    
    name: r'scoreA',
    required: true,
    includeIfNull: false,
  )


  final int scoreA;



  @JsonKey(
    
    name: r'scoreB',
    required: true,
    includeIfNull: false,
  )


  final int scoreB;



  @JsonKey(
    
    name: r'pointsA',
    required: true,
    includeIfNull: false,
  )


  final int pointsA;



  @JsonKey(
    
    name: r'pointsB',
    required: true,
    includeIfNull: false,
  )


  final int pointsB;



  @JsonKey(
    
    name: r'pollId',
    required: true,
    includeIfNull: false,
  )


  final String pollId;



  @JsonKey(
    
    name: r'options',
    required: true,
    includeIfNull: false,
  )


  final List<String> options;



  @JsonKey(
    
    name: r'option',
    required: true,
    includeIfNull: false,
  )


  final String option;



  @JsonKey(
    
    name: r'tier',
    required: true,
    includeIfNull: false,
  )


  final int tier;



  @JsonKey(
    
    name: r'giftId',
    required: true,
    includeIfNull: false,
  )


  final String giftId;



  @JsonKey(
    
    name: r'donorName',
    required: true,
    includeIfNull: false,
  )


  final String donorName;



  @JsonKey(
    
    name: r'itemCode',
    required: true,
    includeIfNull: false,
  )


  final String itemCode;



  @JsonKey(
    
    name: r'giftTier',
    required: true,
    includeIfNull: false,
  )


  final OfficialEventGiftTierEnum giftTier;



  @JsonKey(
    
    name: r'energyGain',
    required: true,
    includeIfNull: false,
  )


  final int energyGain;



  @JsonKey(
    
    name: r'decidedByTiebreak',
    required: true,
    includeIfNull: false,
  )


  final bool decidedByTiebreak;



  @JsonKey(
    
    name: r'energyA',
    required: true,
    includeIfNull: false,
  )


  final int energyA;



  @JsonKey(
    
    name: r'energyB',
    required: true,
    includeIfNull: false,
  )


  final int energyB;



  @JsonKey(
    
    name: r'label',
    required: true,
    includeIfNull: false,
  )


  final String label;



  @JsonKey(
    
    name: r'verdictId',
    required: true,
    includeIfNull: false,
  )


  final String verdictId;



  @JsonKey(
    
    name: r'revealAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime revealAt;



  @JsonKey(
    
    name: r'nonce',
    required: true,
    includeIfNull: false,
  )


  final String nonce;



  @JsonKey(
    
    name: r'ciphertext',
    required: true,
    includeIfNull: false,
  )


  final String ciphertext;



  @JsonKey(
    
    name: r'authTag',
    required: true,
    includeIfNull: false,
  )


  final String authTag;



  @JsonKey(
    
    name: r'revealedAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime revealedAt;



  @JsonKey(
    
    name: r'key',
    required: true,
    includeIfNull: false,
  )


  final String key;



  @JsonKey(
    
    name: r'resultJson',
    required: true,
    includeIfNull: false,
  )


  final String resultJson;





    @override
    bool operator ==(Object other) => identical(this, other) || other is OfficialEvent &&
      other.type == type &&
      other.battleId == battleId &&
      other.seq == seq &&
      other.at == at &&
      other.specialEvent == specialEvent &&
      other.publicWeightPercent == publicWeightPercent &&
      other.juryWeightPercent == juryWeightPercent &&
      other.creatorAName == creatorAName &&
      other.creatorACampName == creatorACampName &&
      other.creatorACampColorId == creatorACampColorId &&
      other.creatorBName == creatorBName &&
      other.creatorBCampName == creatorBCampName &&
      other.creatorBCampColorId == creatorBCampColorId &&
      other.status == status &&
      other.moment == moment &&
      other.round == round &&
      other.weight == weight &&
      other.kind == kind &&
      other.side == side &&
      other.endsAt == endsAt &&
      other.closesAt == closesAt &&
      other.reason == reason &&
      other.resumeBy == resumeBy &&
      other.winner == winner &&
      other.publicShareA == publicShareA &&
      other.juryShareA == juryShareA &&
      other.juryCounted == juryCounted &&
      other.scoreA == scoreA &&
      other.scoreB == scoreB &&
      other.pointsA == pointsA &&
      other.pointsB == pointsB &&
      other.pollId == pollId &&
      other.options == options &&
      other.option == option &&
      other.tier == tier &&
      other.giftId == giftId &&
      other.donorName == donorName &&
      other.itemCode == itemCode &&
      other.giftTier == giftTier &&
      other.energyGain == energyGain &&
      other.decidedByTiebreak == decidedByTiebreak &&
      other.energyA == energyA &&
      other.energyB == energyB &&
      other.label == label &&
      other.verdictId == verdictId &&
      other.revealAt == revealAt &&
      other.nonce == nonce &&
      other.ciphertext == ciphertext &&
      other.authTag == authTag &&
      other.revealedAt == revealedAt &&
      other.key == key &&
      other.resultJson == resultJson;

    @override
    int get hashCode =>
        type.hashCode +
        battleId.hashCode +
        seq.hashCode +
        at.hashCode +
        specialEvent.hashCode +
        publicWeightPercent.hashCode +
        juryWeightPercent.hashCode +
        creatorAName.hashCode +
        creatorACampName.hashCode +
        creatorACampColorId.hashCode +
        creatorBName.hashCode +
        creatorBCampName.hashCode +
        creatorBCampColorId.hashCode +
        status.hashCode +
        moment.hashCode +
        round.hashCode +
        weight.hashCode +
        kind.hashCode +
        side.hashCode +
        endsAt.hashCode +
        closesAt.hashCode +
        reason.hashCode +
        resumeBy.hashCode +
        winner.hashCode +
        publicShareA.hashCode +
        juryShareA.hashCode +
        juryCounted.hashCode +
        scoreA.hashCode +
        scoreB.hashCode +
        pointsA.hashCode +
        pointsB.hashCode +
        pollId.hashCode +
        options.hashCode +
        option.hashCode +
        tier.hashCode +
        giftId.hashCode +
        donorName.hashCode +
        itemCode.hashCode +
        giftTier.hashCode +
        energyGain.hashCode +
        decidedByTiebreak.hashCode +
        energyA.hashCode +
        energyB.hashCode +
        label.hashCode +
        verdictId.hashCode +
        revealAt.hashCode +
        nonce.hashCode +
        ciphertext.hashCode +
        authTag.hashCode +
        revealedAt.hashCode +
        key.hashCode +
        resultJson.hashCode;

  factory OfficialEvent.fromJson(Map<String, dynamic> json) => _$OfficialEventFromJson(json);

  Map<String, dynamic> toJson() => _$OfficialEventToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum OfficialEventTypeEnum {
@JsonValue(r'BATTLE_CONFIGURED')
BATTLE_CONFIGURED(r'BATTLE_CONFIGURED'),
@JsonValue(r'BATTLE_STATUS_CHANGED')
BATTLE_STATUS_CHANGED(r'BATTLE_STATUS_CHANGED'),
@JsonValue(r'MOMENT_TRIGGERED')
MOMENT_TRIGGERED(r'MOMENT_TRIGGERED'),
@JsonValue(r'ROUND_STARTED')
ROUND_STARTED(r'ROUND_STARTED'),
@JsonValue(r'PERFORMANCE_STARTED')
PERFORMANCE_STARTED(r'PERFORMANCE_STARTED'),
@JsonValue(r'VOTE_OPENED')
VOTE_OPENED(r'VOTE_OPENED'),
@JsonValue(r'VOTE_CLOSED')
VOTE_CLOSED(r'VOTE_CLOSED'),
@JsonValue(r'ROUND_PAUSED')
ROUND_PAUSED(r'ROUND_PAUSED'),
@JsonValue(r'ROUND_RESUMED')
ROUND_RESUMED(r'ROUND_RESUMED'),
@JsonValue(r'ROUND_REPLAYED')
ROUND_REPLAYED(r'ROUND_REPLAYED'),
@JsonValue(r'ROUND_REVEALED')
ROUND_REVEALED(r'ROUND_REVEALED'),
@JsonValue(r'CHALLENGE_POLL_OPENED')
CHALLENGE_POLL_OPENED(r'CHALLENGE_POLL_OPENED'),
@JsonValue(r'CHALLENGE_SELECTED')
CHALLENGE_SELECTED(r'CHALLENGE_SELECTED'),
@JsonValue(r'ARENA_TIER_REACHED')
ARENA_TIER_REACHED(r'ARENA_TIER_REACHED'),
@JsonValue(r'GIFT_CONFIRMED')
GIFT_CONFIRMED(r'GIFT_CONFIRMED'),
@JsonValue(r'BATTLE_ENDED')
BATTLE_ENDED(r'BATTLE_ENDED'),
@JsonValue(r'SUPPORTERS_CUP_AWARDED')
SUPPORTERS_CUP_AWARDED(r'SUPPORTERS_CUP_AWARDED'),
@JsonValue(r'GAGE_SELECTED')
GAGE_SELECTED(r'GAGE_SELECTED'),
@JsonValue(r'STREAM_CUT')
STREAM_CUT(r'STREAM_CUT'),
@JsonValue(r'VERDICT_SEALED')
VERDICT_SEALED(r'VERDICT_SEALED'),
@JsonValue(r'VERDICT_REVEALED')
VERDICT_REVEALED(r'VERDICT_REVEALED');

const OfficialEventTypeEnum(this.value);

final String value;

@override
String toString() => value;
}


enum OfficialEventCreatorACampColorIdEnum {
@JsonValue(r'lagoon')
lagoon(r'lagoon'),
@JsonValue(r'electric_blue')
electricBlue(r'electric_blue'),
@JsonValue(r'jade')
jade(r'jade'),
@JsonValue(r'violet')
violet(r'violet'),
@JsonValue(r'rose')
rose(r'rose'),
@JsonValue(r'coral')
coral(r'coral'),
@JsonValue(r'turquoise')
turquoise(r'turquoise'),
@JsonValue(r'citron')
citron(r'citron');

const OfficialEventCreatorACampColorIdEnum(this.value);

final String value;

@override
String toString() => value;
}


enum OfficialEventCreatorBCampColorIdEnum {
@JsonValue(r'lagoon')
lagoon(r'lagoon'),
@JsonValue(r'electric_blue')
electricBlue(r'electric_blue'),
@JsonValue(r'jade')
jade(r'jade'),
@JsonValue(r'violet')
violet(r'violet'),
@JsonValue(r'rose')
rose(r'rose'),
@JsonValue(r'coral')
coral(r'coral'),
@JsonValue(r'turquoise')
turquoise(r'turquoise'),
@JsonValue(r'citron')
citron(r'citron');

const OfficialEventCreatorBCampColorIdEnum(this.value);

final String value;

@override
String toString() => value;
}


enum OfficialEventStatusEnum {
@JsonValue(r'DRAFT')
DRAFT(r'DRAFT'),
@JsonValue(r'SCHEDULED')
SCHEDULED(r'SCHEDULED'),
@JsonValue(r'PREPARATION')
PREPARATION(r'PREPARATION'),
@JsonValue(r'LIVE')
LIVE(r'LIVE'),
@JsonValue(r'ENDED')
ENDED(r'ENDED'),
@JsonValue(r'ARCHIVED')
ARCHIVED(r'ARCHIVED'),
@JsonValue(r'POSTPONED')
POSTPONED(r'POSTPONED'),
@JsonValue(r'CANCELLED')
CANCELLED(r'CANCELLED'),
@JsonValue(r'INTERRUPTED')
INTERRUPTED(r'INTERRUPTED'),
@JsonValue(r'SUSPENDED')
SUSPENDED(r'SUSPENDED');

const OfficialEventStatusEnum(this.value);

final String value;

@override
String toString() => value;
}


enum OfficialEventMomentEnum {
@JsonValue(r'CREATORS_ENTRANCE')
CREATORS_ENTRANCE(r'CREATORS_ENTRANCE'),
@JsonValue(r'FINAL_COUNTDOWN')
FINAL_COUNTDOWN(r'FINAL_COUNTDOWN'),
@JsonValue(r'TRUTH')
TRUTH(r'TRUTH');

const OfficialEventMomentEnum(this.value);

final String value;

@override
String toString() => value;
}


enum OfficialEventKindEnum {
@JsonValue(r'NORMAL')
NORMAL(r'NORMAL'),
@JsonValue(r'TIEBREAK')
TIEBREAK(r'TIEBREAK');

const OfficialEventKindEnum(this.value);

final String value;

@override
String toString() => value;
}


enum OfficialEventSideEnum {
@JsonValue(r'A')
A(r'A'),
@JsonValue(r'B')
B(r'B');

const OfficialEventSideEnum(this.value);

final String value;

@override
String toString() => value;
}


enum OfficialEventWinnerEnum {
@JsonValue(r'A')
A(r'A'),
@JsonValue(r'B')
B(r'B');

const OfficialEventWinnerEnum(this.value);

final String value;

@override
String toString() => value;
}


enum OfficialEventGiftTierEnum {
@JsonValue(r'STANDARD')
STANDARD(r'STANDARD'),
@JsonValue(r'RARE')
RARE(r'RARE'),
@JsonValue(r'LEGENDARY')
LEGENDARY(r'LEGENDARY');

const OfficialEventGiftTierEnum(this.value);

final String value;

@override
String toString() => value;
}


