//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'create_report_dto.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CreateReportDto {
  /// Returns a new [CreateReportDto] instance.
  CreateReportDto({

    required  this.targetType,

    required  this.targetId,

    required  this.category,

     this.comment,
  });

  @JsonKey(
    
    name: r'targetType',
    required: true,
    includeIfNull: false,
  )


  final CreateReportDtoTargetTypeEnum targetType;



  @JsonKey(
    
    name: r'targetId',
    required: true,
    includeIfNull: false,
  )


  final String targetId;



  @JsonKey(
    
    name: r'category',
    required: true,
    includeIfNull: false,
  )


  final CreateReportDtoCategoryEnum category;



  @JsonKey(
    
    name: r'comment',
    required: false,
    includeIfNull: false,
  )


  final String? comment;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CreateReportDto &&
      other.targetType == targetType &&
      other.targetId == targetId &&
      other.category == category &&
      other.comment == comment;

    @override
    int get hashCode =>
        targetType.hashCode +
        targetId.hashCode +
        category.hashCode +
        comment.hashCode;

  factory CreateReportDto.fromJson(Map<String, dynamic> json) => _$CreateReportDtoFromJson(json);

  Map<String, dynamic> toJson() => _$CreateReportDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum CreateReportDtoTargetTypeEnum {
@JsonValue(r'account')
account(r'account'),
@JsonValue(r'post')
post(r'post'),
@JsonValue(r'story')
story(r'story'),
@JsonValue(r'comment')
comment(r'comment'),
@JsonValue(r'duel')
duel(r'duel'),
@JsonValue(r'challenge')
challenge(r'challenge');

const CreateReportDtoTargetTypeEnum(this.value);

final String value;

@override
String toString() => value;
}


enum CreateReportDtoCategoryEnum {
@JsonValue(r'harassment')
harassment(r'harassment'),
@JsonValue(r'hate_discrimination')
hateDiscrimination(r'hate_discrimination'),
@JsonValue(r'violence_danger')
violenceDanger(r'violence_danger'),
@JsonValue(r'sexual_content')
sexualContent(r'sexual_content'),
@JsonValue(r'spam_scam')
spamScam(r'spam_scam'),
@JsonValue(r'impersonation')
impersonation(r'impersonation'),
@JsonValue(r'intellectual_property')
intellectualProperty(r'intellectual_property'),
@JsonValue(r'other')
other(r'other');

const CreateReportDtoCategoryEnum(this.value);

final String value;

@override
String toString() => value;
}


