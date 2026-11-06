//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'profile_response_tribe.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ProfileResponseTribe {
  /// Returns a new [ProfileResponseTribe] instance.
  ProfileResponseTribe({

     this.name,

     this.memberCount,

     this.isMember,
  });

  @JsonKey(
    
    name: r'name',
    required: false,
    includeIfNull: false,
  )


  final String? name;



          // minimum: 0
  @JsonKey(
    
    name: r'memberCount',
    required: false,
    includeIfNull: false,
  )


  final int? memberCount;



  @JsonKey(
    
    name: r'isMember',
    required: false,
    includeIfNull: false,
  )


  final bool? isMember;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ProfileResponseTribe &&
      other.name == name &&
      other.memberCount == memberCount &&
      other.isMember == isMember;

    @override
    int get hashCode =>
        name.hashCode +
        memberCount.hashCode +
        isMember.hashCode;

  factory ProfileResponseTribe.fromJson(Map<String, dynamic> json) => _$ProfileResponseTribeFromJson(json);

  Map<String, dynamic> toJson() => _$ProfileResponseTribeToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

