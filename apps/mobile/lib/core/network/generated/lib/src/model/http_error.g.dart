// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'http_error.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$HttpErrorCWProxy {
  HttpError statusCode(int statusCode);

  HttpError message(String message);

  HttpError error(String? error);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `HttpError(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// HttpError(...).copyWith(id: 12, name: "My name")
  /// ````
  HttpError call({int statusCode, String message, String? error});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfHttpError.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfHttpError.copyWith.fieldName(...)`
class _$HttpErrorCWProxyImpl implements _$HttpErrorCWProxy {
  const _$HttpErrorCWProxyImpl(this._value);

  final HttpError _value;

  @override
  HttpError statusCode(int statusCode) => this(statusCode: statusCode);

  @override
  HttpError message(String message) => this(message: message);

  @override
  HttpError error(String? error) => this(error: error);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `HttpError(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// HttpError(...).copyWith(id: 12, name: "My name")
  /// ````
  HttpError call({
    Object? statusCode = const $CopyWithPlaceholder(),
    Object? message = const $CopyWithPlaceholder(),
    Object? error = const $CopyWithPlaceholder(),
  }) {
    return HttpError(
      statusCode: statusCode == const $CopyWithPlaceholder()
          ? _value.statusCode
          // ignore: cast_nullable_to_non_nullable
          : statusCode as int,
      message: message == const $CopyWithPlaceholder()
          ? _value.message
          // ignore: cast_nullable_to_non_nullable
          : message as String,
      error: error == const $CopyWithPlaceholder()
          ? _value.error
          // ignore: cast_nullable_to_non_nullable
          : error as String?,
    );
  }
}

extension $HttpErrorCopyWith on HttpError {
  /// Returns a callable class that can be used as follows: `instanceOfHttpError.copyWith(...)` or like so:`instanceOfHttpError.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$HttpErrorCWProxy get copyWith => _$HttpErrorCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HttpError _$HttpErrorFromJson(Map<String, dynamic> json) =>
    $checkedCreate('HttpError', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['statusCode', 'message']);
      final val = HttpError(
        statusCode: $checkedConvert('statusCode', (v) => (v as num).toInt()),
        message: $checkedConvert('message', (v) => v as String),
        error: $checkedConvert('error', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$HttpErrorToJson(HttpError instance) => <String, dynamic>{
  'statusCode': instance.statusCode,
  'message': instance.message,
  'error': ?instance.error,
};
