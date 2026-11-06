//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'create_battle_dto.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CreateBattleDto {
  /// Returns a new [CreateBattleDto] instance.
  CreateBattleDto({

    required  this.creatorA,

    required  this.creatorB,

     this.jurors,

     this.specialEvent,

    required  this.finalTierMinSupporters,

     this.scheduledAt,
  });

  @JsonKey(
    
    name: r'creatorA',
    required: true,
    includeIfNull: false,
  )


  final String creatorA;



  @JsonKey(
    
    name: r'creatorB',
    required: true,
    includeIfNull: false,
  )


  final String creatorB;



      /// Facultatif ; une liste vide est utilisée si la propriété est absente.
  @JsonKey(
    
    name: r'jurors',
    required: false,
    includeIfNull: false,
  )


  final List<String>? jurors;



      /// À true uniquement pour un événement spécial avec jury, poids public/jury annoncé à 50/50. Une liste de jurés fournie sans ce champ déclare aussi un événement spécial.
  @JsonKey(
    
    name: r'specialEvent',
    required: false,
    includeIfNull: false,
  )


  final bool? specialEvent;



          // minimum: 1
  @JsonKey(
    
    name: r'finalTierMinSupporters',
    required: true,
    includeIfNull: false,
  )


  final num finalTierMinSupporters;



      /// Heure de début prévue, pour l’annonce et le rappel.
  @JsonKey(
    
    name: r'scheduledAt',
    required: false,
    includeIfNull: false,
  )


  final DateTime? scheduledAt;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CreateBattleDto &&
      other.creatorA == creatorA &&
      other.creatorB == creatorB &&
      other.jurors == jurors &&
      other.specialEvent == specialEvent &&
      other.finalTierMinSupporters == finalTierMinSupporters &&
      other.scheduledAt == scheduledAt;

    @override
    int get hashCode =>
        creatorA.hashCode +
        creatorB.hashCode +
        jurors.hashCode +
        specialEvent.hashCode +
        finalTierMinSupporters.hashCode +
        scheduledAt.hashCode;

  factory CreateBattleDto.fromJson(Map<String, dynamic> json) => _$CreateBattleDtoFromJson(json);

  Map<String, dynamic> toJson() => _$CreateBattleDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

