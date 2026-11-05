//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:arene_api_client/src/model/feed_item_response.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'feed_page_response.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class FeedPageResponse {
  /// Returns a new [FeedPageResponse] instance.
  FeedPageResponse({

    required  this.items,

     this.nextCursor,

     this.remainingDuelsToVote,

     this.verdictsAvailable,

     this.trendingCreators,

     this.trendingHashtags,

     this.suggestedCreators,
  });

  @JsonKey(
    
    name: r'items',
    required: true,
    includeIfNull: false,
  )


  final List<FeedItemResponse> items;



  @JsonKey(
    
    name: r'nextCursor',
    required: false,
    includeIfNull: false,
  )


  final String? nextCursor;



          // minimum: 0
  @JsonKey(
    
    name: r'remainingDuelsToVote',
    required: false,
    includeIfNull: false,
  )


  final int? remainingDuelsToVote;



  @JsonKey(
    
    name: r'verdictsAvailable',
    required: false,
    includeIfNull: false,
  )


  final bool? verdictsAvailable;



  @JsonKey(
    
    name: r'trendingCreators',
    required: false,
    includeIfNull: false,
  )


  final List<Object>? trendingCreators;



  @JsonKey(
    
    name: r'trendingHashtags',
    required: false,
    includeIfNull: false,
  )


  final List<Object>? trendingHashtags;



  @JsonKey(
    
    name: r'suggestedCreators',
    required: false,
    includeIfNull: false,
  )


  final List<Object>? suggestedCreators;





    @override
    bool operator ==(Object other) => identical(this, other) || other is FeedPageResponse &&
      other.items == items &&
      other.nextCursor == nextCursor &&
      other.remainingDuelsToVote == remainingDuelsToVote &&
      other.verdictsAvailable == verdictsAvailable &&
      other.trendingCreators == trendingCreators &&
      other.trendingHashtags == trendingHashtags &&
      other.suggestedCreators == suggestedCreators;

    @override
    int get hashCode =>
        items.hashCode +
        (nextCursor == null ? 0 : nextCursor.hashCode) +
        remainingDuelsToVote.hashCode +
        verdictsAvailable.hashCode +
        trendingCreators.hashCode +
        trendingHashtags.hashCode +
        suggestedCreators.hashCode;

  factory FeedPageResponse.fromJson(Map<String, dynamic> json) => _$FeedPageResponseFromJson(json);

  Map<String, dynamic> toJson() => _$FeedPageResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

