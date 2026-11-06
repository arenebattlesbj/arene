// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'public_upcoming_battle_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PublicUpcomingBattleResponseCWProxy {
  PublicUpcomingBattleResponse id(String id);

  PublicUpcomingBattleResponse status(
    PublicUpcomingBattleResponseStatusEnum status,
  );

  PublicUpcomingBattleResponse scheduledAt(DateTime scheduledAt);

  PublicUpcomingBattleResponse campA(PublicLiveCampResponse campA);

  PublicUpcomingBattleResponse campB(PublicLiveCampResponse campB);

  PublicUpcomingBattleResponse specialEvent(bool specialEvent);

  PublicUpcomingBattleResponse viewers(num viewers);

  PublicUpcomingBattleResponse reminded(bool reminded);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PublicUpcomingBattleResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PublicUpcomingBattleResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  PublicUpcomingBattleResponse call({
    String id,
    PublicUpcomingBattleResponseStatusEnum status,
    DateTime scheduledAt,
    PublicLiveCampResponse campA,
    PublicLiveCampResponse campB,
    bool specialEvent,
    num viewers,
    bool reminded,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfPublicUpcomingBattleResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfPublicUpcomingBattleResponse.copyWith.fieldName(...)`
class _$PublicUpcomingBattleResponseCWProxyImpl
    implements _$PublicUpcomingBattleResponseCWProxy {
  const _$PublicUpcomingBattleResponseCWProxyImpl(this._value);

  final PublicUpcomingBattleResponse _value;

  @override
  PublicUpcomingBattleResponse id(String id) => this(id: id);

  @override
  PublicUpcomingBattleResponse status(
    PublicUpcomingBattleResponseStatusEnum status,
  ) => this(status: status);

  @override
  PublicUpcomingBattleResponse scheduledAt(DateTime scheduledAt) =>
      this(scheduledAt: scheduledAt);

  @override
  PublicUpcomingBattleResponse campA(PublicLiveCampResponse campA) =>
      this(campA: campA);

  @override
  PublicUpcomingBattleResponse campB(PublicLiveCampResponse campB) =>
      this(campB: campB);

  @override
  PublicUpcomingBattleResponse specialEvent(bool specialEvent) =>
      this(specialEvent: specialEvent);

  @override
  PublicUpcomingBattleResponse viewers(num viewers) => this(viewers: viewers);

  @override
  PublicUpcomingBattleResponse reminded(bool reminded) =>
      this(reminded: reminded);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PublicUpcomingBattleResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PublicUpcomingBattleResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  PublicUpcomingBattleResponse call({
    Object? id = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? scheduledAt = const $CopyWithPlaceholder(),
    Object? campA = const $CopyWithPlaceholder(),
    Object? campB = const $CopyWithPlaceholder(),
    Object? specialEvent = const $CopyWithPlaceholder(),
    Object? viewers = const $CopyWithPlaceholder(),
    Object? reminded = const $CopyWithPlaceholder(),
  }) {
    return PublicUpcomingBattleResponse(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      status: status == const $CopyWithPlaceholder()
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as PublicUpcomingBattleResponseStatusEnum,
      scheduledAt: scheduledAt == const $CopyWithPlaceholder()
          ? _value.scheduledAt
          // ignore: cast_nullable_to_non_nullable
          : scheduledAt as DateTime,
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
      viewers: viewers == const $CopyWithPlaceholder()
          ? _value.viewers
          // ignore: cast_nullable_to_non_nullable
          : viewers as num,
      reminded: reminded == const $CopyWithPlaceholder()
          ? _value.reminded
          // ignore: cast_nullable_to_non_nullable
          : reminded as bool,
    );
  }
}

extension $PublicUpcomingBattleResponseCopyWith
    on PublicUpcomingBattleResponse {
  /// Returns a callable class that can be used as follows: `instanceOfPublicUpcomingBattleResponse.copyWith(...)` or like so:`instanceOfPublicUpcomingBattleResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PublicUpcomingBattleResponseCWProxy get copyWith =>
      _$PublicUpcomingBattleResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PublicUpcomingBattleResponse _$PublicUpcomingBattleResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('PublicUpcomingBattleResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'status',
      'scheduledAt',
      'campA',
      'campB',
      'specialEvent',
      'viewers',
      'reminded',
    ],
  );
  final val = PublicUpcomingBattleResponse(
    id: $checkedConvert('id', (v) => v as String),
    status: $checkedConvert(
      'status',
      (v) => $enumDecode(_$PublicUpcomingBattleResponseStatusEnumEnumMap, v),
    ),
    scheduledAt: $checkedConvert(
      'scheduledAt',
      (v) => DateTime.parse(v as String),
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
    viewers: $checkedConvert('viewers', (v) => v as num),
    reminded: $checkedConvert('reminded', (v) => v as bool),
  );
  return val;
});

Map<String, dynamic> _$PublicUpcomingBattleResponseToJson(
  PublicUpcomingBattleResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'status': _$PublicUpcomingBattleResponseStatusEnumEnumMap[instance.status]!,
  'scheduledAt': instance.scheduledAt.toIso8601String(),
  'campA': instance.campA.toJson(),
  'campB': instance.campB.toJson(),
  'specialEvent': instance.specialEvent,
  'viewers': instance.viewers,
  'reminded': instance.reminded,
};

const _$PublicUpcomingBattleResponseStatusEnumEnumMap = {
  PublicUpcomingBattleResponseStatusEnum.SCHEDULED: 'SCHEDULED',
};
