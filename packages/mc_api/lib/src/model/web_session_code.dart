//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'web_session_code.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class WebSessionCode {
  /// Returns a new [WebSessionCode] instance.
  WebSessionCode({

    required  this.code,

    required  this.expiresIn,

    required  this.signinPath,
  });

      /// One-time, 256 random bits. Redeem within expires_in seconds at signin_path; never log or store it
  @JsonKey(
    
    name: r'code',
    required: true,
    includeIfNull: false,
  )


  final String code;



      /// Seconds (60)
  @JsonKey(
    
    name: r'expires_in',
    required: true,
    includeIfNull: false,
  )


  final int expiresIn;



      /// Always /auth/app-signin (a web page, not under /api/v1)
  @JsonKey(
    
    name: r'signin_path',
    required: true,
    includeIfNull: false,
  )


  final String signinPath;





    @override
    bool operator ==(Object other) => identical(this, other) || other is WebSessionCode &&
      other.code == code &&
      other.expiresIn == expiresIn &&
      other.signinPath == signinPath;

    @override
    int get hashCode =>
        code.hashCode +
        expiresIn.hashCode +
        signinPath.hashCode;

  factory WebSessionCode.fromJson(Map<String, dynamic> json) => _$WebSessionCodeFromJson(json);

  Map<String, dynamic> toJson() => _$WebSessionCodeToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

