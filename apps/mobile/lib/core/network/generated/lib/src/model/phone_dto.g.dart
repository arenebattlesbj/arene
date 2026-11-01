// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'phone_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PhoneDtoCWProxy {
  PhoneDto phone(Object? phone);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PhoneDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PhoneDto(...).copyWith(id: 12, name: "My name")
  /// ````
  PhoneDto call({Object? phone});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfPhoneDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfPhoneDto.copyWith.fieldName(...)`
class _$PhoneDtoCWProxyImpl implements _$PhoneDtoCWProxy {
  const _$PhoneDtoCWProxyImpl(this._value);

  final PhoneDto _value;

  @override
  PhoneDto phone(Object? phone) => this(phone: phone);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PhoneDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PhoneDto(...).copyWith(id: 12, name: "My name")
  /// ````
  PhoneDto call({Object? phone = const $CopyWithPlaceholder()}) {
    return PhoneDto(
      phone: phone == const $CopyWithPlaceholder()
          ? _value.phone
          // ignore: cast_nullable_to_non_nullable
          : phone as Object?,
    );
  }
}

extension $PhoneDtoCopyWith on PhoneDto {
  /// Returns a callable class that can be used as follows: `instanceOfPhoneDto.copyWith(...)` or like so:`instanceOfPhoneDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PhoneDtoCWProxy get copyWith => _$PhoneDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PhoneDto _$PhoneDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('PhoneDto', json, ($checkedConvert) {
      final val = PhoneDto(phone: $checkedConvert('phone', (v) => v));
      return val;
    });

Map<String, dynamic> _$PhoneDtoToJson(PhoneDto instance) => <String, dynamic>{
  'phone': ?instance.phone,
};
