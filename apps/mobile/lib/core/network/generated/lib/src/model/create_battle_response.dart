//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'create_battle_response.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CreateBattleResponse {
  /// Returns a new [CreateBattleResponse] instance.
  CreateBattleResponse({

    required  this.id,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CreateBattleResponse &&
      other.id == id;

    @override
    int get hashCode =>
        id.hashCode;

  factory CreateBattleResponse.fromJson(Map<String, dynamic> json) => _$CreateBattleResponseFromJson(json);

  Map<String, dynamic> toJson() => _$CreateBattleResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

