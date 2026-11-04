//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'new_posts_count_response.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class NewPostsCountResponse {
  /// Returns a new [NewPostsCountResponse] instance.
  NewPostsCountResponse({

    required  this.count,
  });

          // minimum: 0
          // maximum: 99
  @JsonKey(
    
    name: r'count',
    required: true,
    includeIfNull: false,
  )


  final int count;





    @override
    bool operator ==(Object other) => identical(this, other) || other is NewPostsCountResponse &&
      other.count == count;

    @override
    int get hashCode =>
        count.hashCode;

  factory NewPostsCountResponse.fromJson(Map<String, dynamic> json) => _$NewPostsCountResponseFromJson(json);

  Map<String, dynamic> toJson() => _$NewPostsCountResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

