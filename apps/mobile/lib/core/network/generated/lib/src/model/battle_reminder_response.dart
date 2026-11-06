//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'battle_reminder_response.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BattleReminderResponse {
  /// Returns a new [BattleReminderResponse] instance.
  BattleReminderResponse({

    required  this.reminded,
  });

  @JsonKey(
    
    name: r'reminded',
    required: true,
    includeIfNull: false,
  )


  final bool reminded;





    @override
    bool operator ==(Object other) => identical(this, other) || other is BattleReminderResponse &&
      other.reminded == reminded;

    @override
    int get hashCode =>
        reminded.hashCode;

  factory BattleReminderResponse.fromJson(Map<String, dynamic> json) => _$BattleReminderResponseFromJson(json);

  Map<String, dynamic> toJson() => _$BattleReminderResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

