// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'duel_verdict_details_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$DuelVerdictDetailsResponseCWProxy {
  DuelVerdictDetailsResponse id(String id);

  DuelVerdictDetailsResponse question(String question);

  DuelVerdictDetailsResponse category(String category);

  DuelVerdictDetailsResponse votingClosesAt(String votingClosesAt);

  DuelVerdictDetailsResponse verdictAt(String verdictAt);

  DuelVerdictDetailsResponse candidates(List<DuelCandidateResponse> candidates);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `DuelVerdictDetailsResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// DuelVerdictDetailsResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  DuelVerdictDetailsResponse call({
    String id,
    String question,
    String category,
    String votingClosesAt,
    String verdictAt,
    List<DuelCandidateResponse> candidates,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfDuelVerdictDetailsResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfDuelVerdictDetailsResponse.copyWith.fieldName(...)`
class _$DuelVerdictDetailsResponseCWProxyImpl
    implements _$DuelVerdictDetailsResponseCWProxy {
  const _$DuelVerdictDetailsResponseCWProxyImpl(this._value);

  final DuelVerdictDetailsResponse _value;

  @override
  DuelVerdictDetailsResponse id(String id) => this(id: id);

  @override
  DuelVerdictDetailsResponse question(String question) =>
      this(question: question);

  @override
  DuelVerdictDetailsResponse category(String category) =>
      this(category: category);

  @override
  DuelVerdictDetailsResponse votingClosesAt(String votingClosesAt) =>
      this(votingClosesAt: votingClosesAt);

  @override
  DuelVerdictDetailsResponse verdictAt(String verdictAt) =>
      this(verdictAt: verdictAt);

  @override
  DuelVerdictDetailsResponse candidates(
    List<DuelCandidateResponse> candidates,
  ) => this(candidates: candidates);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `DuelVerdictDetailsResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// DuelVerdictDetailsResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  DuelVerdictDetailsResponse call({
    Object? id = const $CopyWithPlaceholder(),
    Object? question = const $CopyWithPlaceholder(),
    Object? category = const $CopyWithPlaceholder(),
    Object? votingClosesAt = const $CopyWithPlaceholder(),
    Object? verdictAt = const $CopyWithPlaceholder(),
    Object? candidates = const $CopyWithPlaceholder(),
  }) {
    return DuelVerdictDetailsResponse(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      question: question == const $CopyWithPlaceholder()
          ? _value.question
          // ignore: cast_nullable_to_non_nullable
          : question as String,
      category: category == const $CopyWithPlaceholder()
          ? _value.category
          // ignore: cast_nullable_to_non_nullable
          : category as String,
      votingClosesAt: votingClosesAt == const $CopyWithPlaceholder()
          ? _value.votingClosesAt
          // ignore: cast_nullable_to_non_nullable
          : votingClosesAt as String,
      verdictAt: verdictAt == const $CopyWithPlaceholder()
          ? _value.verdictAt
          // ignore: cast_nullable_to_non_nullable
          : verdictAt as String,
      candidates: candidates == const $CopyWithPlaceholder()
          ? _value.candidates
          // ignore: cast_nullable_to_non_nullable
          : candidates as List<DuelCandidateResponse>,
    );
  }
}

extension $DuelVerdictDetailsResponseCopyWith on DuelVerdictDetailsResponse {
  /// Returns a callable class that can be used as follows: `instanceOfDuelVerdictDetailsResponse.copyWith(...)` or like so:`instanceOfDuelVerdictDetailsResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$DuelVerdictDetailsResponseCWProxy get copyWith =>
      _$DuelVerdictDetailsResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DuelVerdictDetailsResponse _$DuelVerdictDetailsResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('DuelVerdictDetailsResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'question',
      'category',
      'votingClosesAt',
      'verdictAt',
      'candidates',
    ],
  );
  final val = DuelVerdictDetailsResponse(
    id: $checkedConvert('id', (v) => v as String),
    question: $checkedConvert('question', (v) => v as String),
    category: $checkedConvert('category', (v) => v as String),
    votingClosesAt: $checkedConvert('votingClosesAt', (v) => v as String),
    verdictAt: $checkedConvert('verdictAt', (v) => v as String),
    candidates: $checkedConvert(
      'candidates',
      (v) => (v as List<dynamic>)
          .map((e) => DuelCandidateResponse.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$DuelVerdictDetailsResponseToJson(
  DuelVerdictDetailsResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'question': instance.question,
  'category': instance.category,
  'votingClosesAt': instance.votingClosesAt,
  'verdictAt': instance.verdictAt,
  'candidates': instance.candidates.map((e) => e.toJson()).toList(),
};
