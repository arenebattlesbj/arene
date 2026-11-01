// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'vote_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$VoteResponseCWProxy {
  VoteResponse duelId(String duelId);

  VoteResponse selectedCandidateId(String selectedCandidateId);

  VoteResponse receipt(Map<String, Object> receipt);

  VoteResponse voterCount(num voterCount);

  VoteResponse trend(Map<String, Object>? trend);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `VoteResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// VoteResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  VoteResponse call({
    String duelId,
    String selectedCandidateId,
    Map<String, Object> receipt,
    num voterCount,
    Map<String, Object>? trend,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfVoteResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfVoteResponse.copyWith.fieldName(...)`
class _$VoteResponseCWProxyImpl implements _$VoteResponseCWProxy {
  const _$VoteResponseCWProxyImpl(this._value);

  final VoteResponse _value;

  @override
  VoteResponse duelId(String duelId) => this(duelId: duelId);

  @override
  VoteResponse selectedCandidateId(String selectedCandidateId) =>
      this(selectedCandidateId: selectedCandidateId);

  @override
  VoteResponse receipt(Map<String, Object> receipt) => this(receipt: receipt);

  @override
  VoteResponse voterCount(num voterCount) => this(voterCount: voterCount);

  @override
  VoteResponse trend(Map<String, Object>? trend) => this(trend: trend);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `VoteResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// VoteResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  VoteResponse call({
    Object? duelId = const $CopyWithPlaceholder(),
    Object? selectedCandidateId = const $CopyWithPlaceholder(),
    Object? receipt = const $CopyWithPlaceholder(),
    Object? voterCount = const $CopyWithPlaceholder(),
    Object? trend = const $CopyWithPlaceholder(),
  }) {
    return VoteResponse(
      duelId: duelId == const $CopyWithPlaceholder()
          ? _value.duelId
          // ignore: cast_nullable_to_non_nullable
          : duelId as String,
      selectedCandidateId: selectedCandidateId == const $CopyWithPlaceholder()
          ? _value.selectedCandidateId
          // ignore: cast_nullable_to_non_nullable
          : selectedCandidateId as String,
      receipt: receipt == const $CopyWithPlaceholder()
          ? _value.receipt
          // ignore: cast_nullable_to_non_nullable
          : receipt as Map<String, Object>,
      voterCount: voterCount == const $CopyWithPlaceholder()
          ? _value.voterCount
          // ignore: cast_nullable_to_non_nullable
          : voterCount as num,
      trend: trend == const $CopyWithPlaceholder()
          ? _value.trend
          // ignore: cast_nullable_to_non_nullable
          : trend as Map<String, Object>?,
    );
  }
}

extension $VoteResponseCopyWith on VoteResponse {
  /// Returns a callable class that can be used as follows: `instanceOfVoteResponse.copyWith(...)` or like so:`instanceOfVoteResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$VoteResponseCWProxy get copyWith => _$VoteResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

VoteResponse _$VoteResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('VoteResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'duelId',
      'selectedCandidateId',
      'receipt',
      'voterCount',
      'trend',
    ],
  );
  final val = VoteResponse(
    duelId: $checkedConvert('duelId', (v) => v as String),
    selectedCandidateId: $checkedConvert(
      'selectedCandidateId',
      (v) => v as String,
    ),
    receipt: $checkedConvert(
      'receipt',
      (v) =>
          (v as Map<String, dynamic>).map((k, e) => MapEntry(k, e as Object)),
    ),
    voterCount: $checkedConvert('voterCount', (v) => v as num),
    trend: $checkedConvert(
      'trend',
      (v) =>
          (v as Map<String, dynamic>?)?.map((k, e) => MapEntry(k, e as Object)),
    ),
  );
  return val;
});

Map<String, dynamic> _$VoteResponseToJson(VoteResponse instance) =>
    <String, dynamic>{
      'duelId': instance.duelId,
      'selectedCandidateId': instance.selectedCandidateId,
      'receipt': instance.receipt,
      'voterCount': instance.voterCount,
      'trend': instance.trend,
    };
