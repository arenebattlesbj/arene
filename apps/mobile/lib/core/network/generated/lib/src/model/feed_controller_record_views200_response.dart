//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'feed_controller_record_views200_response.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class FeedControllerRecordViews200Response {
  /// Returns a new [FeedControllerRecordViews200Response] instance.
  FeedControllerRecordViews200Response({

     this.recorded,
  });

          // minimum: 0
  @JsonKey(
    
    name: r'recorded',
    required: false,
    includeIfNull: false,
  )


  final int? recorded;





    @override
    bool operator ==(Object other) => identical(this, other) || other is FeedControllerRecordViews200Response &&
      other.recorded == recorded;

    @override
    int get hashCode =>
        recorded.hashCode;

  factory FeedControllerRecordViews200Response.fromJson(Map<String, dynamic> json) => _$FeedControllerRecordViews200ResponseFromJson(json);

  Map<String, dynamic> toJson() => _$FeedControllerRecordViews200ResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

