// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'save_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$SaveResponseCWProxy {
  SaveResponse postId(String postId);

  SaveResponse saved(bool saved);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SaveResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SaveResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  SaveResponse call({String postId, bool saved});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfSaveResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfSaveResponse.copyWith.fieldName(...)`
class _$SaveResponseCWProxyImpl implements _$SaveResponseCWProxy {
  const _$SaveResponseCWProxyImpl(this._value);

  final SaveResponse _value;

  @override
  SaveResponse postId(String postId) => this(postId: postId);

  @override
  SaveResponse saved(bool saved) => this(saved: saved);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SaveResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SaveResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  SaveResponse call({
    Object? postId = const $CopyWithPlaceholder(),
    Object? saved = const $CopyWithPlaceholder(),
  }) {
    return SaveResponse(
      postId: postId == const $CopyWithPlaceholder()
          ? _value.postId
          // ignore: cast_nullable_to_non_nullable
          : postId as String,
      saved: saved == const $CopyWithPlaceholder()
          ? _value.saved
          // ignore: cast_nullable_to_non_nullable
          : saved as bool,
    );
  }
}

extension $SaveResponseCopyWith on SaveResponse {
  /// Returns a callable class that can be used as follows: `instanceOfSaveResponse.copyWith(...)` or like so:`instanceOfSaveResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$SaveResponseCWProxy get copyWith => _$SaveResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SaveResponse _$SaveResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SaveResponse', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['postId', 'saved']);
      final val = SaveResponse(
        postId: $checkedConvert('postId', (v) => v as String),
        saved: $checkedConvert('saved', (v) => v as bool),
      );
      return val;
    });

Map<String, dynamic> _$SaveResponseToJson(SaveResponse instance) =>
    <String, dynamic>{'postId': instance.postId, 'saved': instance.saved};
