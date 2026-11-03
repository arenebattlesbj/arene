// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'public_live_battle_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PublicLiveBattleResponseCWProxy {
  PublicLiveBattleResponse id(String id);

  PublicLiveBattleResponse status(PublicLiveBattleResponseStatusEnum status);

  PublicLiveBattleResponse startedAt(DateTime? startedAt);

  PublicLiveBattleResponse campA(PublicLiveCampResponse campA);

  PublicLiveBattleResponse campB(PublicLiveCampResponse campB);

  PublicLiveBattleResponse specialEvent(bool specialEvent);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PublicLiveBattleResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PublicLiveBattleResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  PublicLiveBattleResponse call({
    String id,
    PublicLiveBattleResponseStatusEnum status,
    DateTime? startedAt,
    PublicLiveCampResponse campA,
    PublicLiveCampResponse campB,
    bool specialEvent,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfPublicLiveBattleResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfPublicLiveBattleResponse.copyWith.fieldName(...)`
class _$PublicLiveBattleResponseCWProxyImpl
    implements _$PublicLiveBattleResponseCWProxy {
  const _$PublicLiveBattleResponseCWProxyImpl(this._value);

  final PublicLiveBattleResponse _value;

  @override
  PublicLiveBattleResponse id(String id) => this(id: id);

  @override
  PublicLiveBattleResponse status(PublicLiveBattleResponseStatusEnum status) =>
      this(status: status);

  @override
  PublicLiveBattleResponse startedAt(DateTime? startedAt) =>
      this(startedAt: startedAt);

  @override
  PublicLiveBattleResponse campA(PublicLiveCampResponse campA) =>
      this(campA: campA);

  @override
  PublicLiveBattleResponse campB(PublicLiveCampResponse campB) =>
      this(campB: campB);

  @override
  PublicLiveBattleResponse specialEvent(bool specialEvent) =>
      this(specialEvent: specialEvent);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PublicLiveBattleResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PublicLiveBattleResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  PublicLiveBattleResponse call({
    Object? id = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? startedAt = const $CopyWithPlaceholder(),
    Object? campA = const $CopyWithPlaceholder(),
    Object? campB = const $CopyWithPlaceholder(),
    Object? specialEvent = const $CopyWithPlaceholder(),
  }) {
    return PublicLiveBattleResponse(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      status: status == const $CopyWithPlaceholder()
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as PublicLiveBattleResponseStatusEnum,
      startedAt: startedAt == const $CopyWithPlaceholder()
          ? _value.startedAt
          // ignore: cast_nullable_to_non_nullable
          : startedAt as DateTime?,
      campA: campA == const $CopyWithPlaceholder()
          ? _value.campA
          // ignore: cast_nullable_to_non_nullable
          : campA as PublicLiveCampResponse,
      campB: campB == const $CopyWithPlaceholder()
          ? _value.campB
          // ignore: cast_nullable_to_non_nullable
          : campB as PublicLiveCampResponse,
      specialEvent: specialEvent == const $CopyWithPlaceholder()
          ? _value.specialEvent
          // ignore: cast_nullable_to_non_nullable
          : specialEvent as bool,
    );
  }
}

extension $PublicLiveBattleResponseCopyWith on PublicLiveBattleResponse {
  /// Returns a callable class that can be used as follows: `instanceOfPublicLiveBattleResponse.copyWith(...)` or like so:`instanceOfPublicLiveBattleResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PublicLiveBattleResponseCWProxy get copyWith =>
      _$PublicLiveBattleResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PublicLiveBattleResponse _$PublicLiveBattleResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('PublicLiveBattleResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'status',
      'startedAt',
      'campA',
      'campB',
      'specialEvent',
    ],
  );
  final val = PublicLiveBattleResponse(
    id: $checkedConvert('id', (v) => v as String),
    status: $checkedConvert(
      'status',
      (v) => $enumDecode(_$PublicLiveBattleResponseStatusEnumEnumMap, v),
    ),
    startedAt: $checkedConvert(
      'startedAt',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    campA: $checkedConvert(
      'campA',
      (v) => PublicLiveCampResponse.fromJson(v as Map<String, dynamic>),
    ),
    campB: $checkedConvert(
      'campB',
      (v) => PublicLiveCampResponse.fromJson(v as Map<String, dynamic>),
    ),
    specialEvent: $checkedConvert('specialEvent', (v) => v as bool),
  );
  return val;
});

Map<String, dynamic> _$PublicLiveBattleResponseToJson(
  PublicLiveBattleResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'status': _$PublicLiveBattleResponseStatusEnumEnumMap[instance.status]!,
  'startedAt': instance.startedAt?.toIso8601String(),
  'campA': instance.campA.toJson(),
  'campB': instance.campB.toJson(),
  'specialEvent': instance.specialEvent,
};

const _$PublicLiveBattleResponseStatusEnumEnumMap = {
  PublicLiveBattleResponseStatusEnum.LIVE: 'LIVE',
};
