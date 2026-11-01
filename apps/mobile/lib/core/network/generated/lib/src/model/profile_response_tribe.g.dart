// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'profile_response_tribe.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ProfileResponseTribeCWProxy {
  ProfileResponseTribe name(String? name);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ProfileResponseTribe(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ProfileResponseTribe(...).copyWith(id: 12, name: "My name")
  /// ````
  ProfileResponseTribe call({String? name});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfProfileResponseTribe.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfProfileResponseTribe.copyWith.fieldName(...)`
class _$ProfileResponseTribeCWProxyImpl
    implements _$ProfileResponseTribeCWProxy {
  const _$ProfileResponseTribeCWProxyImpl(this._value);

  final ProfileResponseTribe _value;

  @override
  ProfileResponseTribe name(String? name) => this(name: name);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ProfileResponseTribe(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ProfileResponseTribe(...).copyWith(id: 12, name: "My name")
  /// ````
  ProfileResponseTribe call({Object? name = const $CopyWithPlaceholder()}) {
    return ProfileResponseTribe(
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String?,
    );
  }
}

extension $ProfileResponseTribeCopyWith on ProfileResponseTribe {
  /// Returns a callable class that can be used as follows: `instanceOfProfileResponseTribe.copyWith(...)` or like so:`instanceOfProfileResponseTribe.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ProfileResponseTribeCWProxy get copyWith =>
      _$ProfileResponseTribeCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProfileResponseTribe _$ProfileResponseTribeFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ProfileResponseTribe', json, ($checkedConvert) {
  final val = ProfileResponseTribe(
    name: $checkedConvert('name', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$ProfileResponseTribeToJson(
  ProfileResponseTribe instance,
) => <String, dynamic>{'name': ?instance.name};
