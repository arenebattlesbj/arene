// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_comment_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CreateCommentDtoCWProxy {
  CreateCommentDto body(String body);

  CreateCommentDto parentId(Object? parentId);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CreateCommentDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CreateCommentDto(...).copyWith(id: 12, name: "My name")
  /// ````
  CreateCommentDto call({String body, Object? parentId});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCreateCommentDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCreateCommentDto.copyWith.fieldName(...)`
class _$CreateCommentDtoCWProxyImpl implements _$CreateCommentDtoCWProxy {
  const _$CreateCommentDtoCWProxyImpl(this._value);

  final CreateCommentDto _value;

  @override
  CreateCommentDto body(String body) => this(body: body);

  @override
  CreateCommentDto parentId(Object? parentId) => this(parentId: parentId);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CreateCommentDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CreateCommentDto(...).copyWith(id: 12, name: "My name")
  /// ````
  CreateCommentDto call({
    Object? body = const $CopyWithPlaceholder(),
    Object? parentId = const $CopyWithPlaceholder(),
  }) {
    return CreateCommentDto(
      body: body == const $CopyWithPlaceholder()
          ? _value.body
          // ignore: cast_nullable_to_non_nullable
          : body as String,
      parentId: parentId == const $CopyWithPlaceholder()
          ? _value.parentId
          // ignore: cast_nullable_to_non_nullable
          : parentId as Object?,
    );
  }
}

extension $CreateCommentDtoCopyWith on CreateCommentDto {
  /// Returns a callable class that can be used as follows: `instanceOfCreateCommentDto.copyWith(...)` or like so:`instanceOfCreateCommentDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CreateCommentDtoCWProxy get copyWith => _$CreateCommentDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreateCommentDto _$CreateCommentDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CreateCommentDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['body']);
      final val = CreateCommentDto(
        body: $checkedConvert('body', (v) => v as String),
        parentId: $checkedConvert('parentId', (v) => v),
      );
      return val;
    });

Map<String, dynamic> _$CreateCommentDtoToJson(CreateCommentDto instance) =>
    <String, dynamic>{'body': instance.body, 'parentId': ?instance.parentId};
