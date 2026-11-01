//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'create_duel_dto.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CreateDuelDto {
  /// Returns a new [CreateDuelDto] instance.
  CreateDuelDto({

    required  this.question,

    required  this.category,

    required  this.creatorAId,

    required  this.mediaAId,

    required  this.creatorBId,

    required  this.mediaBId,

    required  this.opensAt,

    required  this.votingClosesAt,
  });

  @JsonKey(
    
    name: r'question',
    required: true,
    includeIfNull: false,
  )


  final String question;



  @JsonKey(
    
    name: r'category',
    required: true,
    includeIfNull: false,
  )


  final String category;



  @JsonKey(
    
    name: r'creatorAId',
    required: true,
    includeIfNull: false,
  )


  final String creatorAId;



  @JsonKey(
    
    name: r'mediaAId',
    required: true,
    includeIfNull: false,
  )


  final String mediaAId;



  @JsonKey(
    
    name: r'creatorBId',
    required: true,
    includeIfNull: false,
  )


  final String creatorBId;



  @JsonKey(
    
    name: r'mediaBId',
    required: true,
    includeIfNull: false,
  )


  final String mediaBId;



      /// Heure du Bénin, encodée avec son décalage UTC.
  @JsonKey(
    
    name: r'opensAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime opensAt;



      /// Fermeture au plus tard à 20 h 55, heure du Bénin.
  @JsonKey(
    
    name: r'votingClosesAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime votingClosesAt;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CreateDuelDto &&
      other.question == question &&
      other.category == category &&
      other.creatorAId == creatorAId &&
      other.mediaAId == mediaAId &&
      other.creatorBId == creatorBId &&
      other.mediaBId == mediaBId &&
      other.opensAt == opensAt &&
      other.votingClosesAt == votingClosesAt;

    @override
    int get hashCode =>
        question.hashCode +
        category.hashCode +
        creatorAId.hashCode +
        mediaAId.hashCode +
        creatorBId.hashCode +
        mediaBId.hashCode +
        opensAt.hashCode +
        votingClosesAt.hashCode;

  factory CreateDuelDto.fromJson(Map<String, dynamic> json) => _$CreateDuelDtoFromJson(json);

  Map<String, dynamic> toJson() => _$CreateDuelDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

