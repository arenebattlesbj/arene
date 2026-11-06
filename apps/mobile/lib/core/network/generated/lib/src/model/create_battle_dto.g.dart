// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_battle_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CreateBattleDtoCWProxy {
  CreateBattleDto creatorA(String creatorA);

  CreateBattleDto creatorB(String creatorB);

  CreateBattleDto jurors(List<String>? jurors);

  CreateBattleDto specialEvent(bool? specialEvent);

  CreateBattleDto finalTierMinSupporters(num finalTierMinSupporters);

  CreateBattleDto scheduledAt(DateTime? scheduledAt);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CreateBattleDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CreateBattleDto(...).copyWith(id: 12, name: "My name")
  /// ````
  CreateBattleDto call({
    String creatorA,
    String creatorB,
    List<String>? jurors,
    bool? specialEvent,
    num finalTierMinSupporters,
    DateTime? scheduledAt,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCreateBattleDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCreateBattleDto.copyWith.fieldName(...)`
class _$CreateBattleDtoCWProxyImpl implements _$CreateBattleDtoCWProxy {
  const _$CreateBattleDtoCWProxyImpl(this._value);

  final CreateBattleDto _value;

  @override
  CreateBattleDto creatorA(String creatorA) => this(creatorA: creatorA);

  @override
  CreateBattleDto creatorB(String creatorB) => this(creatorB: creatorB);

  @override
  CreateBattleDto jurors(List<String>? jurors) => this(jurors: jurors);

  @override
  CreateBattleDto specialEvent(bool? specialEvent) =>
      this(specialEvent: specialEvent);

  @override
  CreateBattleDto finalTierMinSupporters(num finalTierMinSupporters) =>
      this(finalTierMinSupporters: finalTierMinSupporters);

  @override
  CreateBattleDto scheduledAt(DateTime? scheduledAt) =>
      this(scheduledAt: scheduledAt);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CreateBattleDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CreateBattleDto(...).copyWith(id: 12, name: "My name")
  /// ````
  CreateBattleDto call({
    Object? creatorA = const $CopyWithPlaceholder(),
    Object? creatorB = const $CopyWithPlaceholder(),
    Object? jurors = const $CopyWithPlaceholder(),
    Object? specialEvent = const $CopyWithPlaceholder(),
    Object? finalTierMinSupporters = const $CopyWithPlaceholder(),
    Object? scheduledAt = const $CopyWithPlaceholder(),
  }) {
    return CreateBattleDto(
      creatorA: creatorA == const $CopyWithPlaceholder()
          ? _value.creatorA
          // ignore: cast_nullable_to_non_nullable
          : creatorA as String,
      creatorB: creatorB == const $CopyWithPlaceholder()
          ? _value.creatorB
          // ignore: cast_nullable_to_non_nullable
          : creatorB as String,
      jurors: jurors == const $CopyWithPlaceholder()
          ? _value.jurors
          // ignore: cast_nullable_to_non_nullable
          : jurors as List<String>?,
      specialEvent: specialEvent == const $CopyWithPlaceholder()
          ? _value.specialEvent
          // ignore: cast_nullable_to_non_nullable
          : specialEvent as bool?,
      finalTierMinSupporters:
          finalTierMinSupporters == const $CopyWithPlaceholder()
          ? _value.finalTierMinSupporters
          // ignore: cast_nullable_to_non_nullable
          : finalTierMinSupporters as num,
      scheduledAt: scheduledAt == const $CopyWithPlaceholder()
          ? _value.scheduledAt
          // ignore: cast_nullable_to_non_nullable
          : scheduledAt as DateTime?,
    );
  }
}

extension $CreateBattleDtoCopyWith on CreateBattleDto {
  /// Returns a callable class that can be used as follows: `instanceOfCreateBattleDto.copyWith(...)` or like so:`instanceOfCreateBattleDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CreateBattleDtoCWProxy get copyWith => _$CreateBattleDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreateBattleDto _$CreateBattleDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CreateBattleDto', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['creatorA', 'creatorB', 'finalTierMinSupporters'],
      );
      final val = CreateBattleDto(
        creatorA: $checkedConvert('creatorA', (v) => v as String),
        creatorB: $checkedConvert('creatorB', (v) => v as String),
        jurors: $checkedConvert(
          'jurors',
          (v) => (v as List<dynamic>?)?.map((e) => e as String).toList(),
        ),
        specialEvent: $checkedConvert('specialEvent', (v) => v as bool?),
        finalTierMinSupporters: $checkedConvert(
          'finalTierMinSupporters',
          (v) => v as num,
        ),
        scheduledAt: $checkedConvert(
          'scheduledAt',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
      );
      return val;
    });

Map<String, dynamic> _$CreateBattleDtoToJson(CreateBattleDto instance) =>
    <String, dynamic>{
      'creatorA': instance.creatorA,
      'creatorB': instance.creatorB,
      'jurors': ?instance.jurors,
      'specialEvent': ?instance.specialEvent,
      'finalTierMinSupporters': instance.finalTierMinSupporters,
      'scheduledAt': ?instance.scheduledAt?.toIso8601String(),
    };
