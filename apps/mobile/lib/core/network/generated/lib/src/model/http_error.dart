//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'http_error.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class HttpError {
  /// Returns a new [HttpError] instance.
  HttpError({

    required  this.statusCode,

    required  this.message,

     this.error,
  });

      /// Code de statut HTTP.
  @JsonKey(
    
    name: r'statusCode',
    required: true,
    includeIfNull: false,
  )


  final int statusCode;



      /// Message d’erreur en français.
  @JsonKey(
    
    name: r'message',
    required: true,
    includeIfNull: false,
  )


  final String message;



  @JsonKey(
    
    name: r'error',
    required: false,
    includeIfNull: false,
  )


  final String? error;





    @override
    bool operator ==(Object other) => identical(this, other) || other is HttpError &&
      other.statusCode == statusCode &&
      other.message == message &&
      other.error == error;

    @override
    int get hashCode =>
        statusCode.hashCode +
        message.hashCode +
        error.hashCode;

  factory HttpError.fromJson(Map<String, dynamic> json) => _$HttpErrorFromJson(json);

  Map<String, dynamic> toJson() => _$HttpErrorToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

