//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'feed_item_response.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class FeedItemResponse {
  /// Returns a new [FeedItemResponse] instance.
  FeedItemResponse({

    required  this.id,

    required  this.type,

    required  this.createdAt,

    required  this.content,

    required  this.sponsored,

     this.sponsorBrandName,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'type',
    required: true,
    includeIfNull: false,
  )


  final FeedItemResponseTypeEnum type;



  @JsonKey(
    
    name: r'createdAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime createdAt;



  @JsonKey(
    
    name: r'content',
    required: true,
    includeIfNull: false,
  )


  final Map<String, Object> content;



  @JsonKey(
    
    name: r'sponsored',
    required: true,
    includeIfNull: false,
  )


  final bool sponsored;



  @JsonKey(
    
    name: r'sponsorBrandName',
    required: false,
    includeIfNull: false,
  )


  final String? sponsorBrandName;





    @override
    bool operator ==(Object other) => identical(this, other) || other is FeedItemResponse &&
      other.id == id &&
      other.type == type &&
      other.createdAt == createdAt &&
      other.content == content &&
      other.sponsored == sponsored &&
      other.sponsorBrandName == sponsorBrandName;

    @override
    int get hashCode =>
        id.hashCode +
        type.hashCode +
        createdAt.hashCode +
        content.hashCode +
        sponsored.hashCode +
        (sponsorBrandName == null ? 0 : sponsorBrandName.hashCode);

  factory FeedItemResponse.fromJson(Map<String, dynamic> json) => _$FeedItemResponseFromJson(json);

  Map<String, dynamic> toJson() => _$FeedItemResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum FeedItemResponseTypeEnum {
@JsonValue(r'duel')
duel(r'duel'),
@JsonValue(r'publication')
publication(r'publication'),
@JsonValue(r'live')
live(r'live'),
@JsonValue(r'ceremony')
ceremony(r'ceremony');

const FeedItemResponseTypeEnum(this.value);

final String value;

@override
String toString() => value;
}


