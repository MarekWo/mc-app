//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:mc_api/src/model/notification_profile.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'notification_profile_list.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class NotificationProfileList {
  /// Returns a new [NotificationProfileList] instance.
  NotificationProfileList({

    required  this.profiles,
  });

  @JsonKey(
    
    name: r'profiles',
    required: true,
    includeIfNull: false,
  )


  final List<NotificationProfile> profiles;





    @override
    bool operator ==(Object other) => identical(this, other) || other is NotificationProfileList &&
      other.profiles == profiles;

    @override
    int get hashCode =>
        profiles.hashCode;

  factory NotificationProfileList.fromJson(Map<String, dynamic> json) => _$NotificationProfileListFromJson(json);

  Map<String, dynamic> toJson() => _$NotificationProfileListToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

