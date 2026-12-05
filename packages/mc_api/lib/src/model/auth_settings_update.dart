//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'auth_settings_update.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AuthSettingsUpdate {
  /// Returns a new [AuthSettingsUpdate] instance.
  AuthSettingsUpdate({

     this.viewerCanSend,
  });

  @JsonKey(
    
    name: r'viewer_can_send',
    required: false,
    includeIfNull: false,
  )


  final bool? viewerCanSend;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AuthSettingsUpdate &&
      other.viewerCanSend == viewerCanSend;

    @override
    int get hashCode =>
        viewerCanSend.hashCode;

  factory AuthSettingsUpdate.fromJson(Map<String, dynamic> json) => _$AuthSettingsUpdateFromJson(json);

  Map<String, dynamic> toJson() => _$AuthSettingsUpdateToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

