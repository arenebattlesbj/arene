// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_battle_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CreateBattleResponseCWProxy {
  CreateBattleResponse id(String id);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CreateBattleResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CreateBattleResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  CreateBattleResponse call({String id});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCreateBattleResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCreateBattleResponse.copyWith.fieldName(...)`
class _$CreateBattleResponseCWProxyImpl
    implements _$CreateBattleResponseCWProxy {
  const _$CreateBattleResponseCWProxyImpl(this._value);

  final CreateBattleResponse _value;

  @override
  CreateBattleResponse id(String id) => this(id: id);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CreateBattleResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CreateBattleResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  CreateBattleResponse call({Object? id = const $CopyWithPlaceholder()}) {
    return CreateBattleResponse(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
    );
  }
}

extension $CreateBattleResponseCopyWith on CreateBattleResponse {
  /// Returns a callable class that can be used as follows: `instanceOfCreateBattleResponse.copyWith(...)` or like so:`instanceOfCreateBattleResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CreateBattleResponseCWProxy get copyWith =>
      _$CreateBattleResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreateBattleResponse _$CreateBattleResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CreateBattleResponse', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['id']);
  final val = CreateBattleResponse(
    id: $checkedConvert('id', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$CreateBattleResponseToJson(
  CreateBattleResponse instance,
) => <String, dynamic>{'id': instance.id};
