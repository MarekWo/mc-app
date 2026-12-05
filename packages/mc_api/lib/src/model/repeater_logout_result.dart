//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'repeater_logout_result.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RepeaterLogoutResult {
  /// Returns a new [RepeaterLogoutResult] instance.
  RepeaterLogoutResult({

    required  this.loggedOut,
  });

  @JsonKey(
    
    name: r'logged_out',
    required: true,
    includeIfNull: false,
  )


  final bool loggedOut;





    @override
    bool operator ==(Object other) => identical(this, other) || other is RepeaterLogoutResult &&
      other.loggedOut == loggedOut;

    @override
    int get hashCode =>
        loggedOut.hashCode;

  factory RepeaterLogoutResult.fromJson(Map<String, dynamic> json) => _$RepeaterLogoutResultFromJson(json);

  Map<String, dynamic> toJson() => _$RepeaterLogoutResultToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

