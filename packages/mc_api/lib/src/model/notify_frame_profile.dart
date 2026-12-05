//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'notify_frame_profile.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class NotifyFrameProfile {
  /// Returns a new [NotifyFrameProfile] instance.
  NotifyFrameProfile({

    required  this.id,

    required  this.name,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: true,
  )


  final String? name;





    @override
    bool operator ==(Object other) => identical(this, other) || other is NotifyFrameProfile &&
      other.id == id &&
      other.name == name;

    @override
    int get hashCode =>
        id.hashCode +
        (name == null ? 0 : name.hashCode);

  factory NotifyFrameProfile.fromJson(Map<String, dynamic> json) => _$NotifyFrameProfileFromJson(json);

  Map<String, dynamic> toJson() => _$NotifyFrameProfileToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

