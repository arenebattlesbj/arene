//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'block_response.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BlockResponse {
  /// Returns a new [BlockResponse] instance.
  BlockResponse({

    required  this.userId,

    required  this.name,

    required  this.createdAt,
  });

  @JsonKey(
    
    name: r'userId',
    required: true,
    includeIfNull: false,
  )


  final String userId;



  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: false,
  )


  final String name;



  @JsonKey(
    
    name: r'createdAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime createdAt;





    @override
    bool operator ==(Object other) => identical(this, other) || other is BlockResponse &&
      other.userId == userId &&
      other.name == name &&
      other.createdAt == createdAt;

    @override
    int get hashCode =>
        userId.hashCode +
        name.hashCode +
        createdAt.hashCode;

  factory BlockResponse.fromJson(Map<String, dynamic> json) => _$BlockResponseFromJson(json);

  Map<String, dynamic> toJson() => _$BlockResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

