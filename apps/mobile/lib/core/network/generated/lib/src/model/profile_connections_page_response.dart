//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:arene_api_client/src/model/profile_connection_response.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'profile_connections_page_response.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ProfileConnectionsPageResponse {
  /// Returns a new [ProfileConnectionsPageResponse] instance.
  ProfileConnectionsPageResponse({

    required  this.items,

    required  this.nextCursor,
  });

  @JsonKey(
    
    name: r'items',
    required: true,
    includeIfNull: false,
  )


  final List<ProfileConnectionResponse> items;



  @JsonKey(
    
    name: r'nextCursor',
    required: true,
    includeIfNull: true,
  )


  final String? nextCursor;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ProfileConnectionsPageResponse &&
      other.items == items &&
      other.nextCursor == nextCursor;

    @override
    int get hashCode =>
        items.hashCode +
        (nextCursor == null ? 0 : nextCursor.hashCode);

  factory ProfileConnectionsPageResponse.fromJson(Map<String, dynamic> json) => _$ProfileConnectionsPageResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ProfileConnectionsPageResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

