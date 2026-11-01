// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_duel_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CreateDuelDtoCWProxy {
  CreateDuelDto question(String question);

  CreateDuelDto category(String category);

  CreateDuelDto creatorAId(String creatorAId);

  CreateDuelDto mediaAId(String mediaAId);

  CreateDuelDto creatorBId(String creatorBId);

  CreateDuelDto mediaBId(String mediaBId);

  CreateDuelDto opensAt(DateTime opensAt);

  CreateDuelDto votingClosesAt(DateTime votingClosesAt);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CreateDuelDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CreateDuelDto(...).copyWith(id: 12, name: "My name")
  /// ````
  CreateDuelDto call({
    String question,
    String category,
    String creatorAId,
    String mediaAId,
    String creatorBId,
    String mediaBId,
    DateTime opensAt,
    DateTime votingClosesAt,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCreateDuelDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCreateDuelDto.copyWith.fieldName(...)`
class _$CreateDuelDtoCWProxyImpl implements _$CreateDuelDtoCWProxy {
  const _$CreateDuelDtoCWProxyImpl(this._value);

  final CreateDuelDto _value;

  @override
  CreateDuelDto question(String question) => this(question: question);

  @override
  CreateDuelDto category(String category) => this(category: category);

  @override
  CreateDuelDto creatorAId(String creatorAId) => this(creatorAId: creatorAId);

  @override
  CreateDuelDto mediaAId(String mediaAId) => this(mediaAId: mediaAId);

  @override
  CreateDuelDto creatorBId(String creatorBId) => this(creatorBId: creatorBId);

  @override
  CreateDuelDto mediaBId(String mediaBId) => this(mediaBId: mediaBId);

  @override
  CreateDuelDto opensAt(DateTime opensAt) => this(opensAt: opensAt);

  @override
  CreateDuelDto votingClosesAt(DateTime votingClosesAt) =>
      this(votingClosesAt: votingClosesAt);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CreateDuelDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CreateDuelDto(...).copyWith(id: 12, name: "My name")
  /// ````
  CreateDuelDto call({
    Object? question = const $CopyWithPlaceholder(),
    Object? category = const $CopyWithPlaceholder(),
    Object? creatorAId = const $CopyWithPlaceholder(),
    Object? mediaAId = const $CopyWithPlaceholder(),
    Object? creatorBId = const $CopyWithPlaceholder(),
    Object? mediaBId = const $CopyWithPlaceholder(),
    Object? opensAt = const $CopyWithPlaceholder(),
    Object? votingClosesAt = const $CopyWithPlaceholder(),
  }) {
    return CreateDuelDto(
      question: question == const $CopyWithPlaceholder()
          ? _value.question
          // ignore: cast_nullable_to_non_nullable
          : question as String,
      category: category == const $CopyWithPlaceholder()
          ? _value.category
          // ignore: cast_nullable_to_non_nullable
          : category as String,
      creatorAId: creatorAId == const $CopyWithPlaceholder()
          ? _value.creatorAId
          // ignore: cast_nullable_to_non_nullable
          : creatorAId as String,
      mediaAId: mediaAId == const $CopyWithPlaceholder()
          ? _value.mediaAId
          // ignore: cast_nullable_to_non_nullable
          : mediaAId as String,
      creatorBId: creatorBId == const $CopyWithPlaceholder()
          ? _value.creatorBId
          // ignore: cast_nullable_to_non_nullable
          : creatorBId as String,
      mediaBId: mediaBId == const $CopyWithPlaceholder()
          ? _value.mediaBId
          // ignore: cast_nullable_to_non_nullable
          : mediaBId as String,
      opensAt: opensAt == const $CopyWithPlaceholder()
          ? _value.opensAt
          // ignore: cast_nullable_to_non_nullable
          : opensAt as DateTime,
      votingClosesAt: votingClosesAt == const $CopyWithPlaceholder()
          ? _value.votingClosesAt
          // ignore: cast_nullable_to_non_nullable
          : votingClosesAt as DateTime,
    );
  }
}

extension $CreateDuelDtoCopyWith on CreateDuelDto {
  /// Returns a callable class that can be used as follows: `instanceOfCreateDuelDto.copyWith(...)` or like so:`instanceOfCreateDuelDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CreateDuelDtoCWProxy get copyWith => _$CreateDuelDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreateDuelDto _$CreateDuelDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CreateDuelDto', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'question',
          'category',
          'creatorAId',
          'mediaAId',
          'creatorBId',
          'mediaBId',
          'opensAt',
          'votingClosesAt',
        ],
      );
      final val = CreateDuelDto(
        question: $checkedConvert('question', (v) => v as String),
        category: $checkedConvert('category', (v) => v as String),
        creatorAId: $checkedConvert('creatorAId', (v) => v as String),
        mediaAId: $checkedConvert('mediaAId', (v) => v as String),
        creatorBId: $checkedConvert('creatorBId', (v) => v as String),
        mediaBId: $checkedConvert('mediaBId', (v) => v as String),
        opensAt: $checkedConvert('opensAt', (v) => DateTime.parse(v as String)),
        votingClosesAt: $checkedConvert(
          'votingClosesAt',
          (v) => DateTime.parse(v as String),
        ),
      );
      return val;
    });

Map<String, dynamic> _$CreateDuelDtoToJson(CreateDuelDto instance) =>
    <String, dynamic>{
      'question': instance.question,
      'category': instance.category,
      'creatorAId': instance.creatorAId,
      'mediaAId': instance.mediaAId,
      'creatorBId': instance.creatorBId,
      'mediaBId': instance.mediaBId,
      'opensAt': instance.opensAt.toIso8601String(),
      'votingClosesAt': instance.votingClosesAt.toIso8601String(),
    };
