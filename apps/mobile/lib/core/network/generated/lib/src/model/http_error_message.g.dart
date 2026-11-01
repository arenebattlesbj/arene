// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'http_error_message.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$HttpErrorMessageCWProxy {
  HttpErrorMessage field(String field);

  HttpErrorMessage message(String message);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `HttpErrorMessage(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// HttpErrorMessage(...).copyWith(id: 12, name: "My name")
  /// ````
  HttpErrorMessage call({String field, String message});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfHttpErrorMessage.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfHttpErrorMessage.copyWith.fieldName(...)`
class _$HttpErrorMessageCWProxyImpl implements _$HttpErrorMessageCWProxy {
  const _$HttpErrorMessageCWProxyImpl(this._value);

  final HttpErrorMessage _value;

  @override
  HttpErrorMessage field(String field) => this(field: field);

  @override
  HttpErrorMessage message(String message) => this(message: message);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `HttpErrorMessage(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// HttpErrorMessage(...).copyWith(id: 12, name: "My name")
  /// ````
  HttpErrorMessage call({
    Object? field = const $CopyWithPlaceholder(),
    Object? message = const $CopyWithPlaceholder(),
  }) {
    return HttpErrorMessage(
      field: field == const $CopyWithPlaceholder()
          ? _value.field
          // ignore: cast_nullable_to_non_nullable
          : field as String,
      message: message == const $CopyWithPlaceholder()
          ? _value.message
          // ignore: cast_nullable_to_non_nullable
          : message as String,
    );
  }
}

extension $HttpErrorMessageCopyWith on HttpErrorMessage {
  /// Returns a callable class that can be used as follows: `instanceOfHttpErrorMessage.copyWith(...)` or like so:`instanceOfHttpErrorMessage.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$HttpErrorMessageCWProxy get copyWith => _$HttpErrorMessageCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HttpErrorMessage _$HttpErrorMessageFromJson(Map<String, dynamic> json) =>
    $checkedCreate('HttpErrorMessage', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['field', 'message']);
      final val = HttpErrorMessage(
        field: $checkedConvert('field', (v) => v as String),
        message: $checkedConvert('message', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$HttpErrorMessageToJson(HttpErrorMessage instance) =>
    <String, dynamic>{'field': instance.field, 'message': instance.message};
