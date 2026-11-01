// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'duels_controller_pronostic201_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$DuelsControllerPronostic201ResponseCWProxy {
  DuelsControllerPronostic201Response duelId(String duelId);

  DuelsControllerPronostic201Response candidateId(String candidateId);

  DuelsControllerPronostic201Response recorded(bool recorded);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `DuelsControllerPronostic201Response(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// DuelsControllerPronostic201Response(...).copyWith(id: 12, name: "My name")
  /// ````
  DuelsControllerPronostic201Response call({
    String duelId,
    String candidateId,
    bool recorded,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfDuelsControllerPronostic201Response.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfDuelsControllerPronostic201Response.copyWith.fieldName(...)`
class _$DuelsControllerPronostic201ResponseCWProxyImpl
    implements _$DuelsControllerPronostic201ResponseCWProxy {
  const _$DuelsControllerPronostic201ResponseCWProxyImpl(this._value);

  final DuelsControllerPronostic201Response _value;

  @override
  DuelsControllerPronostic201Response duelId(String duelId) =>
      this(duelId: duelId);

  @override
  DuelsControllerPronostic201Response candidateId(String candidateId) =>
      this(candidateId: candidateId);

  @override
  DuelsControllerPronostic201Response recorded(bool recorded) =>
      this(recorded: recorded);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `DuelsControllerPronostic201Response(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// DuelsControllerPronostic201Response(...).copyWith(id: 12, name: "My name")
  /// ````
  DuelsControllerPronostic201Response call({
    Object? duelId = const $CopyWithPlaceholder(),
    Object? candidateId = const $CopyWithPlaceholder(),
    Object? recorded = const $CopyWithPlaceholder(),
  }) {
    return DuelsControllerPronostic201Response(
      duelId: duelId == const $CopyWithPlaceholder()
          ? _value.duelId
          // ignore: cast_nullable_to_non_nullable
          : duelId as String,
      candidateId: candidateId == const $CopyWithPlaceholder()
          ? _value.candidateId
          // ignore: cast_nullable_to_non_nullable
          : candidateId as String,
      recorded: recorded == const $CopyWithPlaceholder()
          ? _value.recorded
          // ignore: cast_nullable_to_non_nullable
          : recorded as bool,
    );
  }
}

extension $DuelsControllerPronostic201ResponseCopyWith
    on DuelsControllerPronostic201Response {
  /// Returns a callable class that can be used as follows: `instanceOfDuelsControllerPronostic201Response.copyWith(...)` or like so:`instanceOfDuelsControllerPronostic201Response.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$DuelsControllerPronostic201ResponseCWProxy get copyWith =>
      _$DuelsControllerPronostic201ResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DuelsControllerPronostic201Response
_$DuelsControllerPronostic201ResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('DuelsControllerPronostic201Response', json, (
      $checkedConvert,
    ) {
      $checkKeys(
        json,
        requiredKeys: const ['duelId', 'candidateId', 'recorded'],
      );
      final val = DuelsControllerPronostic201Response(
        duelId: $checkedConvert('duelId', (v) => v as String),
        candidateId: $checkedConvert('candidateId', (v) => v as String),
        recorded: $checkedConvert('recorded', (v) => v as bool),
      );
      return val;
    });

Map<String, dynamic> _$DuelsControllerPronostic201ResponseToJson(
  DuelsControllerPronostic201Response instance,
) => <String, dynamic>{
  'duelId': instance.duelId,
  'candidateId': instance.candidateId,
  'recorded': instance.recorded,
};
