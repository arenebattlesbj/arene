// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'official_event.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$OfficialEventCWProxy {
  OfficialEvent type(OfficialEventTypeEnum type);

  OfficialEvent battleId(String battleId);

  OfficialEvent seq(int seq);

  OfficialEvent at(DateTime at);

  OfficialEvent specialEvent(bool specialEvent);

  OfficialEvent publicWeightPercent(int publicWeightPercent);

  OfficialEvent juryWeightPercent(int juryWeightPercent);

  OfficialEvent creatorAName(String creatorAName);

  OfficialEvent creatorACampName(String creatorACampName);

  OfficialEvent creatorACampColorId(
    OfficialEventCreatorACampColorIdEnum creatorACampColorId,
  );

  OfficialEvent creatorBName(String creatorBName);

  OfficialEvent creatorBCampName(String creatorBCampName);

  OfficialEvent creatorBCampColorId(
    OfficialEventCreatorBCampColorIdEnum creatorBCampColorId,
  );

  OfficialEvent status(OfficialEventStatusEnum status);

  OfficialEvent moment(OfficialEventMomentEnum moment);

  OfficialEvent round(int round);

  OfficialEvent weight(int weight);

  OfficialEvent kind(OfficialEventKindEnum kind);

  OfficialEvent side(OfficialEventSideEnum side);

  OfficialEvent endsAt(DateTime endsAt);

  OfficialEvent closesAt(DateTime closesAt);

  OfficialEvent reason(String reason);

  OfficialEvent resumeBy(DateTime resumeBy);

  OfficialEvent winner(OfficialEventWinnerEnum winner);

  OfficialEvent publicShareA(int publicShareA);

  OfficialEvent juryShareA(int juryShareA);

  OfficialEvent juryCounted(bool juryCounted);

  OfficialEvent scoreA(int scoreA);

  OfficialEvent scoreB(int scoreB);

  OfficialEvent pointsA(int pointsA);

  OfficialEvent pointsB(int pointsB);

  OfficialEvent pollId(String pollId);

  OfficialEvent options(List<String> options);

  OfficialEvent option(String option);

  OfficialEvent tier(int tier);

  OfficialEvent giftId(String giftId);

  OfficialEvent donorName(String donorName);

  OfficialEvent itemCode(String itemCode);

  OfficialEvent giftTier(OfficialEventGiftTierEnum giftTier);

  OfficialEvent energyGain(int energyGain);

  OfficialEvent decidedByTiebreak(bool decidedByTiebreak);

  OfficialEvent energyA(int energyA);

  OfficialEvent energyB(int energyB);

  OfficialEvent label(String label);

  OfficialEvent verdictId(String verdictId);

  OfficialEvent revealAt(DateTime revealAt);

  OfficialEvent nonce(String nonce);

  OfficialEvent ciphertext(String ciphertext);

  OfficialEvent authTag(String authTag);

  OfficialEvent revealedAt(DateTime revealedAt);

  OfficialEvent key(String key);

  OfficialEvent resultJson(String resultJson);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `OfficialEvent(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// OfficialEvent(...).copyWith(id: 12, name: "My name")
  /// ````
  OfficialEvent call({
    OfficialEventTypeEnum type,
    String battleId,
    int seq,
    DateTime at,
    bool specialEvent,
    int publicWeightPercent,
    int juryWeightPercent,
    String creatorAName,
    String creatorACampName,
    OfficialEventCreatorACampColorIdEnum creatorACampColorId,
    String creatorBName,
    String creatorBCampName,
    OfficialEventCreatorBCampColorIdEnum creatorBCampColorId,
    OfficialEventStatusEnum status,
    OfficialEventMomentEnum moment,
    int round,
    int weight,
    OfficialEventKindEnum kind,
    OfficialEventSideEnum side,
    DateTime endsAt,
    DateTime closesAt,
    String reason,
    DateTime resumeBy,
    OfficialEventWinnerEnum winner,
    int publicShareA,
    int juryShareA,
    bool juryCounted,
    int scoreA,
    int scoreB,
    int pointsA,
    int pointsB,
    String pollId,
    List<String> options,
    String option,
    int tier,
    String giftId,
    String donorName,
    String itemCode,
    OfficialEventGiftTierEnum giftTier,
    int energyGain,
    bool decidedByTiebreak,
    int energyA,
    int energyB,
    String label,
    String verdictId,
    DateTime revealAt,
    String nonce,
    String ciphertext,
    String authTag,
    DateTime revealedAt,
    String key,
    String resultJson,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfOfficialEvent.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfOfficialEvent.copyWith.fieldName(...)`
class _$OfficialEventCWProxyImpl implements _$OfficialEventCWProxy {
  const _$OfficialEventCWProxyImpl(this._value);

  final OfficialEvent _value;

  @override
  OfficialEvent type(OfficialEventTypeEnum type) => this(type: type);

  @override
  OfficialEvent battleId(String battleId) => this(battleId: battleId);

  @override
  OfficialEvent seq(int seq) => this(seq: seq);

  @override
  OfficialEvent at(DateTime at) => this(at: at);

  @override
  OfficialEvent specialEvent(bool specialEvent) =>
      this(specialEvent: specialEvent);

  @override
  OfficialEvent publicWeightPercent(int publicWeightPercent) =>
      this(publicWeightPercent: publicWeightPercent);

  @override
  OfficialEvent juryWeightPercent(int juryWeightPercent) =>
      this(juryWeightPercent: juryWeightPercent);

  @override
  OfficialEvent creatorAName(String creatorAName) =>
      this(creatorAName: creatorAName);

  @override
  OfficialEvent creatorACampName(String creatorACampName) =>
      this(creatorACampName: creatorACampName);

  @override
  OfficialEvent creatorACampColorId(
    OfficialEventCreatorACampColorIdEnum creatorACampColorId,
  ) => this(creatorACampColorId: creatorACampColorId);

  @override
  OfficialEvent creatorBName(String creatorBName) =>
      this(creatorBName: creatorBName);

  @override
  OfficialEvent creatorBCampName(String creatorBCampName) =>
      this(creatorBCampName: creatorBCampName);

  @override
  OfficialEvent creatorBCampColorId(
    OfficialEventCreatorBCampColorIdEnum creatorBCampColorId,
  ) => this(creatorBCampColorId: creatorBCampColorId);

  @override
  OfficialEvent status(OfficialEventStatusEnum status) => this(status: status);

  @override
  OfficialEvent moment(OfficialEventMomentEnum moment) => this(moment: moment);

  @override
  OfficialEvent round(int round) => this(round: round);

  @override
  OfficialEvent weight(int weight) => this(weight: weight);

  @override
  OfficialEvent kind(OfficialEventKindEnum kind) => this(kind: kind);

  @override
  OfficialEvent side(OfficialEventSideEnum side) => this(side: side);

  @override
  OfficialEvent endsAt(DateTime endsAt) => this(endsAt: endsAt);

  @override
  OfficialEvent closesAt(DateTime closesAt) => this(closesAt: closesAt);

  @override
  OfficialEvent reason(String reason) => this(reason: reason);

  @override
  OfficialEvent resumeBy(DateTime resumeBy) => this(resumeBy: resumeBy);

  @override
  OfficialEvent winner(OfficialEventWinnerEnum winner) => this(winner: winner);

  @override
  OfficialEvent publicShareA(int publicShareA) =>
      this(publicShareA: publicShareA);

  @override
  OfficialEvent juryShareA(int juryShareA) => this(juryShareA: juryShareA);

  @override
  OfficialEvent juryCounted(bool juryCounted) => this(juryCounted: juryCounted);

  @override
  OfficialEvent scoreA(int scoreA) => this(scoreA: scoreA);

  @override
  OfficialEvent scoreB(int scoreB) => this(scoreB: scoreB);

  @override
  OfficialEvent pointsA(int pointsA) => this(pointsA: pointsA);

  @override
  OfficialEvent pointsB(int pointsB) => this(pointsB: pointsB);

  @override
  OfficialEvent pollId(String pollId) => this(pollId: pollId);

  @override
  OfficialEvent options(List<String> options) => this(options: options);

  @override
  OfficialEvent option(String option) => this(option: option);

  @override
  OfficialEvent tier(int tier) => this(tier: tier);

  @override
  OfficialEvent giftId(String giftId) => this(giftId: giftId);

  @override
  OfficialEvent donorName(String donorName) => this(donorName: donorName);

  @override
  OfficialEvent itemCode(String itemCode) => this(itemCode: itemCode);

  @override
  OfficialEvent giftTier(OfficialEventGiftTierEnum giftTier) =>
      this(giftTier: giftTier);

  @override
  OfficialEvent energyGain(int energyGain) => this(energyGain: energyGain);

  @override
  OfficialEvent decidedByTiebreak(bool decidedByTiebreak) =>
      this(decidedByTiebreak: decidedByTiebreak);

  @override
  OfficialEvent energyA(int energyA) => this(energyA: energyA);

  @override
  OfficialEvent energyB(int energyB) => this(energyB: energyB);

  @override
  OfficialEvent label(String label) => this(label: label);

  @override
  OfficialEvent verdictId(String verdictId) => this(verdictId: verdictId);

  @override
  OfficialEvent revealAt(DateTime revealAt) => this(revealAt: revealAt);

  @override
  OfficialEvent nonce(String nonce) => this(nonce: nonce);

  @override
  OfficialEvent ciphertext(String ciphertext) => this(ciphertext: ciphertext);

  @override
  OfficialEvent authTag(String authTag) => this(authTag: authTag);

  @override
  OfficialEvent revealedAt(DateTime revealedAt) => this(revealedAt: revealedAt);

  @override
  OfficialEvent key(String key) => this(key: key);

  @override
  OfficialEvent resultJson(String resultJson) => this(resultJson: resultJson);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `OfficialEvent(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// OfficialEvent(...).copyWith(id: 12, name: "My name")
  /// ````
  OfficialEvent call({
    Object? type = const $CopyWithPlaceholder(),
    Object? battleId = const $CopyWithPlaceholder(),
    Object? seq = const $CopyWithPlaceholder(),
    Object? at = const $CopyWithPlaceholder(),
    Object? specialEvent = const $CopyWithPlaceholder(),
    Object? publicWeightPercent = const $CopyWithPlaceholder(),
    Object? juryWeightPercent = const $CopyWithPlaceholder(),
    Object? creatorAName = const $CopyWithPlaceholder(),
    Object? creatorACampName = const $CopyWithPlaceholder(),
    Object? creatorACampColorId = const $CopyWithPlaceholder(),
    Object? creatorBName = const $CopyWithPlaceholder(),
    Object? creatorBCampName = const $CopyWithPlaceholder(),
    Object? creatorBCampColorId = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? moment = const $CopyWithPlaceholder(),
    Object? round = const $CopyWithPlaceholder(),
    Object? weight = const $CopyWithPlaceholder(),
    Object? kind = const $CopyWithPlaceholder(),
    Object? side = const $CopyWithPlaceholder(),
    Object? endsAt = const $CopyWithPlaceholder(),
    Object? closesAt = const $CopyWithPlaceholder(),
    Object? reason = const $CopyWithPlaceholder(),
    Object? resumeBy = const $CopyWithPlaceholder(),
    Object? winner = const $CopyWithPlaceholder(),
    Object? publicShareA = const $CopyWithPlaceholder(),
    Object? juryShareA = const $CopyWithPlaceholder(),
    Object? juryCounted = const $CopyWithPlaceholder(),
    Object? scoreA = const $CopyWithPlaceholder(),
    Object? scoreB = const $CopyWithPlaceholder(),
    Object? pointsA = const $CopyWithPlaceholder(),
    Object? pointsB = const $CopyWithPlaceholder(),
    Object? pollId = const $CopyWithPlaceholder(),
    Object? options = const $CopyWithPlaceholder(),
    Object? option = const $CopyWithPlaceholder(),
    Object? tier = const $CopyWithPlaceholder(),
    Object? giftId = const $CopyWithPlaceholder(),
    Object? donorName = const $CopyWithPlaceholder(),
    Object? itemCode = const $CopyWithPlaceholder(),
    Object? giftTier = const $CopyWithPlaceholder(),
    Object? energyGain = const $CopyWithPlaceholder(),
    Object? decidedByTiebreak = const $CopyWithPlaceholder(),
    Object? energyA = const $CopyWithPlaceholder(),
    Object? energyB = const $CopyWithPlaceholder(),
    Object? label = const $CopyWithPlaceholder(),
    Object? verdictId = const $CopyWithPlaceholder(),
    Object? revealAt = const $CopyWithPlaceholder(),
    Object? nonce = const $CopyWithPlaceholder(),
    Object? ciphertext = const $CopyWithPlaceholder(),
    Object? authTag = const $CopyWithPlaceholder(),
    Object? revealedAt = const $CopyWithPlaceholder(),
    Object? key = const $CopyWithPlaceholder(),
    Object? resultJson = const $CopyWithPlaceholder(),
  }) {
    return OfficialEvent(
      type: type == const $CopyWithPlaceholder()
          ? _value.type
          // ignore: cast_nullable_to_non_nullable
          : type as OfficialEventTypeEnum,
      battleId: battleId == const $CopyWithPlaceholder()
          ? _value.battleId
          // ignore: cast_nullable_to_non_nullable
          : battleId as String,
      seq: seq == const $CopyWithPlaceholder()
          ? _value.seq
          // ignore: cast_nullable_to_non_nullable
          : seq as int,
      at: at == const $CopyWithPlaceholder()
          ? _value.at
          // ignore: cast_nullable_to_non_nullable
          : at as DateTime,
      specialEvent: specialEvent == const $CopyWithPlaceholder()
          ? _value.specialEvent
          // ignore: cast_nullable_to_non_nullable
          : specialEvent as bool,
      publicWeightPercent: publicWeightPercent == const $CopyWithPlaceholder()
          ? _value.publicWeightPercent
          // ignore: cast_nullable_to_non_nullable
          : publicWeightPercent as int,
      juryWeightPercent: juryWeightPercent == const $CopyWithPlaceholder()
          ? _value.juryWeightPercent
          // ignore: cast_nullable_to_non_nullable
          : juryWeightPercent as int,
      creatorAName: creatorAName == const $CopyWithPlaceholder()
          ? _value.creatorAName
          // ignore: cast_nullable_to_non_nullable
          : creatorAName as String,
      creatorACampName: creatorACampName == const $CopyWithPlaceholder()
          ? _value.creatorACampName
          // ignore: cast_nullable_to_non_nullable
          : creatorACampName as String,
      creatorACampColorId: creatorACampColorId == const $CopyWithPlaceholder()
          ? _value.creatorACampColorId
          // ignore: cast_nullable_to_non_nullable
          : creatorACampColorId as OfficialEventCreatorACampColorIdEnum,
      creatorBName: creatorBName == const $CopyWithPlaceholder()
          ? _value.creatorBName
          // ignore: cast_nullable_to_non_nullable
          : creatorBName as String,
      creatorBCampName: creatorBCampName == const $CopyWithPlaceholder()
          ? _value.creatorBCampName
          // ignore: cast_nullable_to_non_nullable
          : creatorBCampName as String,
      creatorBCampColorId: creatorBCampColorId == const $CopyWithPlaceholder()
          ? _value.creatorBCampColorId
          // ignore: cast_nullable_to_non_nullable
          : creatorBCampColorId as OfficialEventCreatorBCampColorIdEnum,
      status: status == const $CopyWithPlaceholder()
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as OfficialEventStatusEnum,
      moment: moment == const $CopyWithPlaceholder()
          ? _value.moment
          // ignore: cast_nullable_to_non_nullable
          : moment as OfficialEventMomentEnum,
      round: round == const $CopyWithPlaceholder()
          ? _value.round
          // ignore: cast_nullable_to_non_nullable
          : round as int,
      weight: weight == const $CopyWithPlaceholder()
          ? _value.weight
          // ignore: cast_nullable_to_non_nullable
          : weight as int,
      kind: kind == const $CopyWithPlaceholder()
          ? _value.kind
          // ignore: cast_nullable_to_non_nullable
          : kind as OfficialEventKindEnum,
      side: side == const $CopyWithPlaceholder()
          ? _value.side
          // ignore: cast_nullable_to_non_nullable
          : side as OfficialEventSideEnum,
      endsAt: endsAt == const $CopyWithPlaceholder()
          ? _value.endsAt
          // ignore: cast_nullable_to_non_nullable
          : endsAt as DateTime,
      closesAt: closesAt == const $CopyWithPlaceholder()
          ? _value.closesAt
          // ignore: cast_nullable_to_non_nullable
          : closesAt as DateTime,
      reason: reason == const $CopyWithPlaceholder()
          ? _value.reason
          // ignore: cast_nullable_to_non_nullable
          : reason as String,
      resumeBy: resumeBy == const $CopyWithPlaceholder()
          ? _value.resumeBy
          // ignore: cast_nullable_to_non_nullable
          : resumeBy as DateTime,
      winner: winner == const $CopyWithPlaceholder()
          ? _value.winner
          // ignore: cast_nullable_to_non_nullable
          : winner as OfficialEventWinnerEnum,
      publicShareA: publicShareA == const $CopyWithPlaceholder()
          ? _value.publicShareA
          // ignore: cast_nullable_to_non_nullable
          : publicShareA as int,
      juryShareA: juryShareA == const $CopyWithPlaceholder()
          ? _value.juryShareA
          // ignore: cast_nullable_to_non_nullable
          : juryShareA as int,
      juryCounted: juryCounted == const $CopyWithPlaceholder()
          ? _value.juryCounted
          // ignore: cast_nullable_to_non_nullable
          : juryCounted as bool,
      scoreA: scoreA == const $CopyWithPlaceholder()
          ? _value.scoreA
          // ignore: cast_nullable_to_non_nullable
          : scoreA as int,
      scoreB: scoreB == const $CopyWithPlaceholder()
          ? _value.scoreB
          // ignore: cast_nullable_to_non_nullable
          : scoreB as int,
      pointsA: pointsA == const $CopyWithPlaceholder()
          ? _value.pointsA
          // ignore: cast_nullable_to_non_nullable
          : pointsA as int,
      pointsB: pointsB == const $CopyWithPlaceholder()
          ? _value.pointsB
          // ignore: cast_nullable_to_non_nullable
          : pointsB as int,
      pollId: pollId == const $CopyWithPlaceholder()
          ? _value.pollId
          // ignore: cast_nullable_to_non_nullable
          : pollId as String,
      options: options == const $CopyWithPlaceholder()
          ? _value.options
          // ignore: cast_nullable_to_non_nullable
          : options as List<String>,
      option: option == const $CopyWithPlaceholder()
          ? _value.option
          // ignore: cast_nullable_to_non_nullable
          : option as String,
      tier: tier == const $CopyWithPlaceholder()
          ? _value.tier
          // ignore: cast_nullable_to_non_nullable
          : tier as int,
      giftId: giftId == const $CopyWithPlaceholder()
          ? _value.giftId
          // ignore: cast_nullable_to_non_nullable
          : giftId as String,
      donorName: donorName == const $CopyWithPlaceholder()
          ? _value.donorName
          // ignore: cast_nullable_to_non_nullable
          : donorName as String,
      itemCode: itemCode == const $CopyWithPlaceholder()
          ? _value.itemCode
          // ignore: cast_nullable_to_non_nullable
          : itemCode as String,
      giftTier: giftTier == const $CopyWithPlaceholder()
          ? _value.giftTier
          // ignore: cast_nullable_to_non_nullable
          : giftTier as OfficialEventGiftTierEnum,
      energyGain: energyGain == const $CopyWithPlaceholder()
          ? _value.energyGain
          // ignore: cast_nullable_to_non_nullable
          : energyGain as int,
      decidedByTiebreak: decidedByTiebreak == const $CopyWithPlaceholder()
          ? _value.decidedByTiebreak
          // ignore: cast_nullable_to_non_nullable
          : decidedByTiebreak as bool,
      energyA: energyA == const $CopyWithPlaceholder()
          ? _value.energyA
          // ignore: cast_nullable_to_non_nullable
          : energyA as int,
      energyB: energyB == const $CopyWithPlaceholder()
          ? _value.energyB
          // ignore: cast_nullable_to_non_nullable
          : energyB as int,
      label: label == const $CopyWithPlaceholder()
          ? _value.label
          // ignore: cast_nullable_to_non_nullable
          : label as String,
      verdictId: verdictId == const $CopyWithPlaceholder()
          ? _value.verdictId
          // ignore: cast_nullable_to_non_nullable
          : verdictId as String,
      revealAt: revealAt == const $CopyWithPlaceholder()
          ? _value.revealAt
          // ignore: cast_nullable_to_non_nullable
          : revealAt as DateTime,
      nonce: nonce == const $CopyWithPlaceholder()
          ? _value.nonce
          // ignore: cast_nullable_to_non_nullable
          : nonce as String,
      ciphertext: ciphertext == const $CopyWithPlaceholder()
          ? _value.ciphertext
          // ignore: cast_nullable_to_non_nullable
          : ciphertext as String,
      authTag: authTag == const $CopyWithPlaceholder()
          ? _value.authTag
          // ignore: cast_nullable_to_non_nullable
          : authTag as String,
      revealedAt: revealedAt == const $CopyWithPlaceholder()
          ? _value.revealedAt
          // ignore: cast_nullable_to_non_nullable
          : revealedAt as DateTime,
      key: key == const $CopyWithPlaceholder()
          ? _value.key
          // ignore: cast_nullable_to_non_nullable
          : key as String,
      resultJson: resultJson == const $CopyWithPlaceholder()
          ? _value.resultJson
          // ignore: cast_nullable_to_non_nullable
          : resultJson as String,
    );
  }
}

extension $OfficialEventCopyWith on OfficialEvent {
  /// Returns a callable class that can be used as follows: `instanceOfOfficialEvent.copyWith(...)` or like so:`instanceOfOfficialEvent.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$OfficialEventCWProxy get copyWith => _$OfficialEventCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OfficialEvent _$OfficialEventFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('OfficialEvent', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'type',
      'battleId',
      'seq',
      'at',
      'specialEvent',
      'publicWeightPercent',
      'juryWeightPercent',
      'creatorAName',
      'creatorACampName',
      'creatorACampColorId',
      'creatorBName',
      'creatorBCampName',
      'creatorBCampColorId',
      'status',
      'moment',
      'round',
      'weight',
      'kind',
      'side',
      'endsAt',
      'closesAt',
      'reason',
      'resumeBy',
      'winner',
      'publicShareA',
      'juryShareA',
      'juryCounted',
      'scoreA',
      'scoreB',
      'pointsA',
      'pointsB',
      'pollId',
      'options',
      'option',
      'tier',
      'giftId',
      'donorName',
      'itemCode',
      'giftTier',
      'energyGain',
      'decidedByTiebreak',
      'energyA',
      'energyB',
      'label',
      'verdictId',
      'revealAt',
      'nonce',
      'ciphertext',
      'authTag',
      'revealedAt',
      'key',
      'resultJson',
    ],
  );
  final val = OfficialEvent(
    type: $checkedConvert(
      'type',
      (v) => $enumDecode(_$OfficialEventTypeEnumEnumMap, v),
    ),
    battleId: $checkedConvert('battleId', (v) => v as String),
    seq: $checkedConvert('seq', (v) => (v as num).toInt()),
    at: $checkedConvert('at', (v) => DateTime.parse(v as String)),
    specialEvent: $checkedConvert('specialEvent', (v) => v as bool),
    publicWeightPercent: $checkedConvert(
      'publicWeightPercent',
      (v) => (v as num).toInt(),
    ),
    juryWeightPercent: $checkedConvert(
      'juryWeightPercent',
      (v) => (v as num).toInt(),
    ),
    creatorAName: $checkedConvert('creatorAName', (v) => v as String),
    creatorACampName: $checkedConvert('creatorACampName', (v) => v as String),
    creatorACampColorId: $checkedConvert(
      'creatorACampColorId',
      (v) => $enumDecode(_$OfficialEventCreatorACampColorIdEnumEnumMap, v),
    ),
    creatorBName: $checkedConvert('creatorBName', (v) => v as String),
    creatorBCampName: $checkedConvert('creatorBCampName', (v) => v as String),
    creatorBCampColorId: $checkedConvert(
      'creatorBCampColorId',
      (v) => $enumDecode(_$OfficialEventCreatorBCampColorIdEnumEnumMap, v),
    ),
    status: $checkedConvert(
      'status',
      (v) => $enumDecode(_$OfficialEventStatusEnumEnumMap, v),
    ),
    moment: $checkedConvert(
      'moment',
      (v) => $enumDecode(_$OfficialEventMomentEnumEnumMap, v),
    ),
    round: $checkedConvert('round', (v) => (v as num).toInt()),
    weight: $checkedConvert('weight', (v) => (v as num).toInt()),
    kind: $checkedConvert(
      'kind',
      (v) => $enumDecode(_$OfficialEventKindEnumEnumMap, v),
    ),
    side: $checkedConvert(
      'side',
      (v) => $enumDecode(_$OfficialEventSideEnumEnumMap, v),
    ),
    endsAt: $checkedConvert('endsAt', (v) => DateTime.parse(v as String)),
    closesAt: $checkedConvert('closesAt', (v) => DateTime.parse(v as String)),
    reason: $checkedConvert('reason', (v) => v as String),
    resumeBy: $checkedConvert('resumeBy', (v) => DateTime.parse(v as String)),
    winner: $checkedConvert(
      'winner',
      (v) => $enumDecode(_$OfficialEventWinnerEnumEnumMap, v),
    ),
    publicShareA: $checkedConvert('publicShareA', (v) => (v as num).toInt()),
    juryShareA: $checkedConvert('juryShareA', (v) => (v as num).toInt()),
    juryCounted: $checkedConvert('juryCounted', (v) => v as bool),
    scoreA: $checkedConvert('scoreA', (v) => (v as num).toInt()),
    scoreB: $checkedConvert('scoreB', (v) => (v as num).toInt()),
    pointsA: $checkedConvert('pointsA', (v) => (v as num).toInt()),
    pointsB: $checkedConvert('pointsB', (v) => (v as num).toInt()),
    pollId: $checkedConvert('pollId', (v) => v as String),
    options: $checkedConvert(
      'options',
      (v) => (v as List<dynamic>).map((e) => e as String).toList(),
    ),
    option: $checkedConvert('option', (v) => v as String),
    tier: $checkedConvert('tier', (v) => (v as num).toInt()),
    giftId: $checkedConvert('giftId', (v) => v as String),
    donorName: $checkedConvert('donorName', (v) => v as String),
    itemCode: $checkedConvert('itemCode', (v) => v as String),
    giftTier: $checkedConvert(
      'giftTier',
      (v) => $enumDecode(_$OfficialEventGiftTierEnumEnumMap, v),
    ),
    energyGain: $checkedConvert('energyGain', (v) => (v as num).toInt()),
    decidedByTiebreak: $checkedConvert('decidedByTiebreak', (v) => v as bool),
    energyA: $checkedConvert('energyA', (v) => (v as num).toInt()),
    energyB: $checkedConvert('energyB', (v) => (v as num).toInt()),
    label: $checkedConvert('label', (v) => v as String),
    verdictId: $checkedConvert('verdictId', (v) => v as String),
    revealAt: $checkedConvert('revealAt', (v) => DateTime.parse(v as String)),
    nonce: $checkedConvert('nonce', (v) => v as String),
    ciphertext: $checkedConvert('ciphertext', (v) => v as String),
    authTag: $checkedConvert('authTag', (v) => v as String),
    revealedAt: $checkedConvert(
      'revealedAt',
      (v) => DateTime.parse(v as String),
    ),
    key: $checkedConvert('key', (v) => v as String),
    resultJson: $checkedConvert('resultJson', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$OfficialEventToJson(OfficialEvent instance) =>
    <String, dynamic>{
      'type': _$OfficialEventTypeEnumEnumMap[instance.type]!,
      'battleId': instance.battleId,
      'seq': instance.seq,
      'at': instance.at.toIso8601String(),
      'specialEvent': instance.specialEvent,
      'publicWeightPercent': instance.publicWeightPercent,
      'juryWeightPercent': instance.juryWeightPercent,
      'creatorAName': instance.creatorAName,
      'creatorACampName': instance.creatorACampName,
      'creatorACampColorId':
          _$OfficialEventCreatorACampColorIdEnumEnumMap[instance
              .creatorACampColorId]!,
      'creatorBName': instance.creatorBName,
      'creatorBCampName': instance.creatorBCampName,
      'creatorBCampColorId':
          _$OfficialEventCreatorBCampColorIdEnumEnumMap[instance
              .creatorBCampColorId]!,
      'status': _$OfficialEventStatusEnumEnumMap[instance.status]!,
      'moment': _$OfficialEventMomentEnumEnumMap[instance.moment]!,
      'round': instance.round,
      'weight': instance.weight,
      'kind': _$OfficialEventKindEnumEnumMap[instance.kind]!,
      'side': _$OfficialEventSideEnumEnumMap[instance.side]!,
      'endsAt': instance.endsAt.toIso8601String(),
      'closesAt': instance.closesAt.toIso8601String(),
      'reason': instance.reason,
      'resumeBy': instance.resumeBy.toIso8601String(),
      'winner': _$OfficialEventWinnerEnumEnumMap[instance.winner]!,
      'publicShareA': instance.publicShareA,
      'juryShareA': instance.juryShareA,
      'juryCounted': instance.juryCounted,
      'scoreA': instance.scoreA,
      'scoreB': instance.scoreB,
      'pointsA': instance.pointsA,
      'pointsB': instance.pointsB,
      'pollId': instance.pollId,
      'options': instance.options,
      'option': instance.option,
      'tier': instance.tier,
      'giftId': instance.giftId,
      'donorName': instance.donorName,
      'itemCode': instance.itemCode,
      'giftTier': _$OfficialEventGiftTierEnumEnumMap[instance.giftTier]!,
      'energyGain': instance.energyGain,
      'decidedByTiebreak': instance.decidedByTiebreak,
      'energyA': instance.energyA,
      'energyB': instance.energyB,
      'label': instance.label,
      'verdictId': instance.verdictId,
      'revealAt': instance.revealAt.toIso8601String(),
      'nonce': instance.nonce,
      'ciphertext': instance.ciphertext,
      'authTag': instance.authTag,
      'revealedAt': instance.revealedAt.toIso8601String(),
      'key': instance.key,
      'resultJson': instance.resultJson,
    };

const _$OfficialEventTypeEnumEnumMap = {
  OfficialEventTypeEnum.BATTLE_CONFIGURED: 'BATTLE_CONFIGURED',
  OfficialEventTypeEnum.BATTLE_STATUS_CHANGED: 'BATTLE_STATUS_CHANGED',
  OfficialEventTypeEnum.MOMENT_TRIGGERED: 'MOMENT_TRIGGERED',
  OfficialEventTypeEnum.ROUND_STARTED: 'ROUND_STARTED',
  OfficialEventTypeEnum.PERFORMANCE_STARTED: 'PERFORMANCE_STARTED',
  OfficialEventTypeEnum.VOTE_OPENED: 'VOTE_OPENED',
  OfficialEventTypeEnum.VOTE_CLOSED: 'VOTE_CLOSED',
  OfficialEventTypeEnum.ROUND_PAUSED: 'ROUND_PAUSED',
  OfficialEventTypeEnum.ROUND_RESUMED: 'ROUND_RESUMED',
  OfficialEventTypeEnum.ROUND_REPLAYED: 'ROUND_REPLAYED',
  OfficialEventTypeEnum.ROUND_REVEALED: 'ROUND_REVEALED',
  OfficialEventTypeEnum.CHALLENGE_POLL_OPENED: 'CHALLENGE_POLL_OPENED',
  OfficialEventTypeEnum.CHALLENGE_SELECTED: 'CHALLENGE_SELECTED',
  OfficialEventTypeEnum.ARENA_TIER_REACHED: 'ARENA_TIER_REACHED',
  OfficialEventTypeEnum.GIFT_CONFIRMED: 'GIFT_CONFIRMED',
  OfficialEventTypeEnum.BATTLE_ENDED: 'BATTLE_ENDED',
  OfficialEventTypeEnum.SUPPORTERS_CUP_AWARDED: 'SUPPORTERS_CUP_AWARDED',
  OfficialEventTypeEnum.GAGE_SELECTED: 'GAGE_SELECTED',
  OfficialEventTypeEnum.STREAM_CUT: 'STREAM_CUT',
  OfficialEventTypeEnum.VERDICT_SEALED: 'VERDICT_SEALED',
  OfficialEventTypeEnum.VERDICT_REVEALED: 'VERDICT_REVEALED',
};

const _$OfficialEventCreatorACampColorIdEnumEnumMap = {
  OfficialEventCreatorACampColorIdEnum.lagoon: 'lagoon',
  OfficialEventCreatorACampColorIdEnum.electricBlue: 'electric_blue',
  OfficialEventCreatorACampColorIdEnum.jade: 'jade',
  OfficialEventCreatorACampColorIdEnum.violet: 'violet',
  OfficialEventCreatorACampColorIdEnum.rose: 'rose',
  OfficialEventCreatorACampColorIdEnum.coral: 'coral',
  OfficialEventCreatorACampColorIdEnum.turquoise: 'turquoise',
  OfficialEventCreatorACampColorIdEnum.citron: 'citron',
};

const _$OfficialEventCreatorBCampColorIdEnumEnumMap = {
  OfficialEventCreatorBCampColorIdEnum.lagoon: 'lagoon',
  OfficialEventCreatorBCampColorIdEnum.electricBlue: 'electric_blue',
  OfficialEventCreatorBCampColorIdEnum.jade: 'jade',
  OfficialEventCreatorBCampColorIdEnum.violet: 'violet',
  OfficialEventCreatorBCampColorIdEnum.rose: 'rose',
  OfficialEventCreatorBCampColorIdEnum.coral: 'coral',
  OfficialEventCreatorBCampColorIdEnum.turquoise: 'turquoise',
  OfficialEventCreatorBCampColorIdEnum.citron: 'citron',
};

const _$OfficialEventStatusEnumEnumMap = {
  OfficialEventStatusEnum.DRAFT: 'DRAFT',
  OfficialEventStatusEnum.SCHEDULED: 'SCHEDULED',
  OfficialEventStatusEnum.PREPARATION: 'PREPARATION',
  OfficialEventStatusEnum.LIVE: 'LIVE',
  OfficialEventStatusEnum.ENDED: 'ENDED',
  OfficialEventStatusEnum.ARCHIVED: 'ARCHIVED',
  OfficialEventStatusEnum.POSTPONED: 'POSTPONED',
  OfficialEventStatusEnum.CANCELLED: 'CANCELLED',
  OfficialEventStatusEnum.INTERRUPTED: 'INTERRUPTED',
  OfficialEventStatusEnum.SUSPENDED: 'SUSPENDED',
};

const _$OfficialEventMomentEnumEnumMap = {
  OfficialEventMomentEnum.CREATORS_ENTRANCE: 'CREATORS_ENTRANCE',
  OfficialEventMomentEnum.FINAL_COUNTDOWN: 'FINAL_COUNTDOWN',
  OfficialEventMomentEnum.TRUTH: 'TRUTH',
};

const _$OfficialEventKindEnumEnumMap = {
  OfficialEventKindEnum.NORMAL: 'NORMAL',
  OfficialEventKindEnum.TIEBREAK: 'TIEBREAK',
};

const _$OfficialEventSideEnumEnumMap = {
  OfficialEventSideEnum.A: 'A',
  OfficialEventSideEnum.B: 'B',
};

const _$OfficialEventWinnerEnumEnumMap = {
  OfficialEventWinnerEnum.A: 'A',
  OfficialEventWinnerEnum.B: 'B',
};

const _$OfficialEventGiftTierEnumEnumMap = {
  OfficialEventGiftTierEnum.STANDARD: 'STANDARD',
  OfficialEventGiftTierEnum.RARE: 'RARE',
  OfficialEventGiftTierEnum.LEGENDARY: 'LEGENDARY',
};
