// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'story_reaction_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$StoryReactionDtoCWProxy {
  StoryReactionDto reaction(String reaction);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `StoryReactionDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// StoryReactionDto(...).copyWith(id: 12, name: "My name")
  /// ````
  StoryReactionDto call({String reaction});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfStoryReactionDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfStoryReactionDto.copyWith.fieldName(...)`
class _$StoryReactionDtoCWProxyImpl implements _$StoryReactionDtoCWProxy {
  const _$StoryReactionDtoCWProxyImpl(this._value);

  final StoryReactionDto _value;

  @override
  StoryReactionDto reaction(String reaction) => this(reaction: reaction);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `StoryReactionDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// StoryReactionDto(...).copyWith(id: 12, name: "My name")
  /// ````
  StoryReactionDto call({Object? reaction = const $CopyWithPlaceholder()}) {
    return StoryReactionDto(
      reaction: reaction == const $CopyWithPlaceholder()
          ? _value.reaction
          // ignore: cast_nullable_to_non_nullable
          : reaction as String,
    );
  }
}

extension $StoryReactionDtoCopyWith on StoryReactionDto {
  /// Returns a callable class that can be used as follows: `instanceOfStoryReactionDto.copyWith(...)` or like so:`instanceOfStoryReactionDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$StoryReactionDtoCWProxy get copyWith => _$StoryReactionDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StoryReactionDto _$StoryReactionDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('StoryReactionDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['reaction']);
      final val = StoryReactionDto(
        reaction: $checkedConvert('reaction', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$StoryReactionDtoToJson(StoryReactionDto instance) =>
    <String, dynamic>{'reaction': instance.reaction};
