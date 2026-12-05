//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'notification_profile_deleted.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class NotificationProfileDeleted {
  /// Returns a new [NotificationProfileDeleted] instance.
  NotificationProfileDeleted({

    required  this.channels,

    required  this.deleted,
  });

      /// Ids of the channels that used it: on every message now
  @JsonKey(
    
    name: r'channels',
    required: true,
    includeIfNull: false,
  )


  final List<String> channels;



      /// The profile id
  @JsonKey(
    
    name: r'deleted',
    required: true,
    includeIfNull: false,
  )


  final String deleted;





    @override
    bool operator ==(Object other) => identical(this, other) || other is NotificationProfileDeleted &&
      other.channels == channels &&
      other.deleted == deleted;

    @override
    int get hashCode =>
        channels.hashCode +
        deleted.hashCode;

  factory NotificationProfileDeleted.fromJson(Map<String, dynamic> json) => _$NotificationProfileDeletedFromJson(json);

  Map<String, dynamic> toJson() => _$NotificationProfileDeletedToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

