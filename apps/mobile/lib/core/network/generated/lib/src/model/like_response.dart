//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'like_response.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class LikeResponse {
  /// Returns a new [LikeResponse] instance.
  LikeResponse({

    required  this.postId,

    required  this.liked,

    required  this.likeCount,
  });

  @JsonKey(
    
    name: r'postId',
    required: true,
    includeIfNull: false,
  )


  final String postId;



  @JsonKey(
    
    name: r'liked',
    required: true,
    includeIfNull: false,
  )


  final bool liked;



          // minimum: 0
  @JsonKey(
    
    name: r'likeCount',
    required: true,
    includeIfNull: false,
  )


  final int likeCount;





    @override
    bool operator ==(Object other) => identical(this, other) || other is LikeResponse &&
      other.postId == postId &&
      other.liked == liked &&
      other.likeCount == likeCount;

    @override
    int get hashCode =>
        postId.hashCode +
        liked.hashCode +
        likeCount.hashCode;

  factory LikeResponse.fromJson(Map<String, dynamic> json) => _$LikeResponseFromJson(json);

  Map<String, dynamic> toJson() => _$LikeResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

