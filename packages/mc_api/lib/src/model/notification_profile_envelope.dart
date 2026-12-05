//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:mc_api/src/model/notification_profile.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'notification_profile_envelope.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class NotificationProfileEnvelope {
  /// Returns a new [NotificationProfileEnvelope] instance.
  NotificationProfileEnvelope({

    required  this.profile,
  });

  @JsonKey(
    
    name: r'profile',
    required: true,
    includeIfNull: false,
  )


  final NotificationProfile profile;





    @override
    bool operator ==(Object other) => identical(this, other) || other is NotificationProfileEnvelope &&
      other.profile == profile;

    @override
    int get hashCode =>
        profile.hashCode;

  factory NotificationProfileEnvelope.fromJson(Map<String, dynamic> json) => _$NotificationProfileEnvelopeFromJson(json);

  Map<String, dynamic> toJson() => _$NotificationProfileEnvelopeToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

