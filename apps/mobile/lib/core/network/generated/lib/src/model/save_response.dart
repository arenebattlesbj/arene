//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'save_response.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SaveResponse {
  /// Returns a new [SaveResponse] instance.
  SaveResponse({

    required  this.postId,

    required  this.saved,
  });

  @JsonKey(
    
    name: r'postId',
    required: true,
    includeIfNull: false,
  )


  final String postId;



  @JsonKey(
    
    name: r'saved',
    required: true,
    includeIfNull: false,
  )


  final bool saved;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SaveResponse &&
      other.postId == postId &&
      other.saved == saved;

    @override
    int get hashCode =>
        postId.hashCode +
        saved.hashCode;

  factory SaveResponse.fromJson(Map<String, dynamic> json) => _$SaveResponseFromJson(json);

  Map<String, dynamic> toJson() => _$SaveResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

