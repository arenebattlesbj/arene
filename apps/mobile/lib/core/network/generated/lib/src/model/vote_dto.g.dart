// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'vote_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$VoteDtoCWProxy {
  VoteDto candidateId(String candidateId);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `VoteDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// VoteDto(...).copyWith(id: 12, name: "My name")
  /// ````
  VoteDto call({String candidateId});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfVoteDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfVoteDto.copyWith.fieldName(...)`
class _$VoteDtoCWProxyImpl implements _$VoteDtoCWProxy {
  const _$VoteDtoCWProxyImpl(this._value);

  final VoteDto _value;

  @override
  VoteDto candidateId(String candidateId) => this(candidateId: candidateId);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `VoteDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// VoteDto(...).copyWith(id: 12, name: "My name")
  /// ````
  VoteDto call({Object? candidateId = const $CopyWithPlaceholder()}) {
    return VoteDto(
      candidateId: candidateId == const $CopyWithPlaceholder()
          ? _value.candidateId
          // ignore: cast_nullable_to_non_nullable
          : candidateId as String,
    );
  }
}

extension $VoteDtoCopyWith on VoteDto {
  /// Returns a callable class that can be used as follows: `instanceOfVoteDto.copyWith(...)` or like so:`instanceOfVoteDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$VoteDtoCWProxy get copyWith => _$VoteDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

VoteDto _$VoteDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('VoteDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['candidateId']);
      final val = VoteDto(
        candidateId: $checkedConvert('candidateId', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$VoteDtoToJson(VoteDto instance) => <String, dynamic>{
  'candidateId': instance.candidateId,
};
