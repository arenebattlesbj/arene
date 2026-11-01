// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'me_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MeResponseCWProxy {
  MeResponse id(String id);

  MeResponse email(String email);

  MeResponse emailVerifiedAt(DateTime emailVerifiedAt);

  MeResponse pseudo(String pseudo);

  MeResponse phone(String? phone);

  MeResponse createdAt(DateTime createdAt);

  MeResponse roles(List<MeResponseRolesEnum> roles);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MeResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MeResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  MeResponse call({
    String id,
    String email,
    DateTime emailVerifiedAt,
    String pseudo,
    String? phone,
    DateTime createdAt,
    List<MeResponseRolesEnum> roles,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfMeResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfMeResponse.copyWith.fieldName(...)`
class _$MeResponseCWProxyImpl implements _$MeResponseCWProxy {
  const _$MeResponseCWProxyImpl(this._value);

  final MeResponse _value;

  @override
  MeResponse id(String id) => this(id: id);

  @override
  MeResponse email(String email) => this(email: email);

  @override
  MeResponse emailVerifiedAt(DateTime emailVerifiedAt) =>
      this(emailVerifiedAt: emailVerifiedAt);

  @override
  MeResponse pseudo(String pseudo) => this(pseudo: pseudo);

  @override
  MeResponse phone(String? phone) => this(phone: phone);

  @override
  MeResponse createdAt(DateTime createdAt) => this(createdAt: createdAt);

  @override
  MeResponse roles(List<MeResponseRolesEnum> roles) => this(roles: roles);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MeResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MeResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  MeResponse call({
    Object? id = const $CopyWithPlaceholder(),
    Object? email = const $CopyWithPlaceholder(),
    Object? emailVerifiedAt = const $CopyWithPlaceholder(),
    Object? pseudo = const $CopyWithPlaceholder(),
    Object? phone = const $CopyWithPlaceholder(),
    Object? createdAt = const $CopyWithPlaceholder(),
    Object? roles = const $CopyWithPlaceholder(),
  }) {
    return MeResponse(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      email: email == const $CopyWithPlaceholder()
          ? _value.email
          // ignore: cast_nullable_to_non_nullable
          : email as String,
      emailVerifiedAt: emailVerifiedAt == const $CopyWithPlaceholder()
          ? _value.emailVerifiedAt
          // ignore: cast_nullable_to_non_nullable
          : emailVerifiedAt as DateTime,
      pseudo: pseudo == const $CopyWithPlaceholder()
          ? _value.pseudo
          // ignore: cast_nullable_to_non_nullable
          : pseudo as String,
      phone: phone == const $CopyWithPlaceholder()
          ? _value.phone
          // ignore: cast_nullable_to_non_nullable
          : phone as String?,
      createdAt: createdAt == const $CopyWithPlaceholder()
          ? _value.createdAt
          // ignore: cast_nullable_to_non_nullable
          : createdAt as DateTime,
      roles: roles == const $CopyWithPlaceholder()
          ? _value.roles
          // ignore: cast_nullable_to_non_nullable
          : roles as List<MeResponseRolesEnum>,
    );
  }
}

extension $MeResponseCopyWith on MeResponse {
  /// Returns a callable class that can be used as follows: `instanceOfMeResponse.copyWith(...)` or like so:`instanceOfMeResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MeResponseCWProxy get copyWith => _$MeResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MeResponse _$MeResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('MeResponse', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'email',
          'emailVerifiedAt',
          'pseudo',
          'phone',
          'createdAt',
          'roles',
        ],
      );
      final val = MeResponse(
        id: $checkedConvert('id', (v) => v as String),
        email: $checkedConvert('email', (v) => v as String),
        emailVerifiedAt: $checkedConvert(
          'emailVerifiedAt',
          (v) => DateTime.parse(v as String),
        ),
        pseudo: $checkedConvert('pseudo', (v) => v as String),
        phone: $checkedConvert('phone', (v) => v as String?),
        createdAt: $checkedConvert(
          'createdAt',
          (v) => DateTime.parse(v as String),
        ),
        roles: $checkedConvert(
          'roles',
          (v) => (v as List<dynamic>)
              .map((e) => $enumDecode(_$MeResponseRolesEnumEnumMap, e))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$MeResponseToJson(
  MeResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'email': instance.email,
  'emailVerifiedAt': instance.emailVerifiedAt.toIso8601String(),
  'pseudo': instance.pseudo,
  'phone': instance.phone,
  'createdAt': instance.createdAt.toIso8601String(),
  'roles': instance.roles.map((e) => _$MeResponseRolesEnumEnumMap[e]!).toList(),
};

const _$MeResponseRolesEnumEnumMap = {
  MeResponseRolesEnum.membre: 'membre',
  MeResponseRolesEnum.createurVerifie: 'createur_verifie',
  MeResponseRolesEnum.regie: 'regie',
  MeResponseRolesEnum.admin: 'admin',
};
