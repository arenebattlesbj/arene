// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_creator_challenge_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CreateCreatorChallengeDtoCWProxy {
  CreateCreatorChallengeDto question(String question);

  CreateCreatorChallengeDto mediaId(String mediaId);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CreateCreatorChallengeDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CreateCreatorChallengeDto(...).copyWith(id: 12, name: "My name")
  /// ````
  CreateCreatorChallengeDto call({String question, String mediaId});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCreateCreatorChallengeDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCreateCreatorChallengeDto.copyWith.fieldName(...)`
class _$CreateCreatorChallengeDtoCWProxyImpl
    implements _$CreateCreatorChallengeDtoCWProxy {
  const _$CreateCreatorChallengeDtoCWProxyImpl(this._value);

  final CreateCreatorChallengeDto _value;

  @override
  CreateCreatorChallengeDto question(String question) =>
      this(question: question);

  @override
  CreateCreatorChallengeDto mediaId(String mediaId) => this(mediaId: mediaId);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CreateCreatorChallengeDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CreateCreatorChallengeDto(...).copyWith(id: 12, name: "My name")
  /// ````
  CreateCreatorChallengeDto call({
    Object? question = const $CopyWithPlaceholder(),
    Object? mediaId = const $CopyWithPlaceholder(),
  }) {
    return CreateCreatorChallengeDto(
      question: question == const $CopyWithPlaceholder()
          ? _value.question
          // ignore: cast_nullable_to_non_nullable
          : question as String,
      mediaId: mediaId == const $CopyWithPlaceholder()
          ? _value.mediaId
          // ignore: cast_nullable_to_non_nullable
          : mediaId as String,
    );
  }
}

extension $CreateCreatorChallengeDtoCopyWith on CreateCreatorChallengeDto {
  /// Returns a callable class that can be used as follows: `instanceOfCreateCreatorChallengeDto.copyWith(...)` or like so:`instanceOfCreateCreatorChallengeDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CreateCreatorChallengeDtoCWProxy get copyWith =>
      _$CreateCreatorChallengeDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreateCreatorChallengeDto _$CreateCreatorChallengeDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CreateCreatorChallengeDto', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['question', 'mediaId']);
  final val = CreateCreatorChallengeDto(
    question: $checkedConvert('question', (v) => v as String),
    mediaId: $checkedConvert('mediaId', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$CreateCreatorChallengeDtoToJson(
  CreateCreatorChallengeDto instance,
) => <String, dynamic>{
  'question': instance.question,
  'mediaId': instance.mediaId,
};
