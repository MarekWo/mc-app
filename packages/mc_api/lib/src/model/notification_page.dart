//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:mc_api/src/model/notify_frame.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'notification_page.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class NotificationPage {
  /// Returns a new [NotificationPage] instance.
  NotificationPage({

    required  this.cursor,

    required  this.more,

    required  this.notifications,

    required  this.radio,

    required  this.resyncReason,

    required  this.resyncRequired,
  });

      /// since of the next page
  @JsonKey(
    
    name: r'cursor',
    required: true,
    includeIfNull: false,
  )


  final String cursor;



  @JsonKey(
    
    name: r'more',
    required: true,
    includeIfNull: false,
  )


  final bool more;



      /// Oldest first
  @JsonKey(
    
    name: r'notifications',
    required: true,
    includeIfNull: false,
  )


  final List<NotifyFrame> notifications;



      /// Public key of the radio this data belongs to; null before its first connect. Keep one cache per radio: the same channel has the same id on every radio
  @JsonKey(
    
    name: r'radio',
    required: true,
    includeIfNull: true,
  )


  final String? radio;



      /// As in /sync
  @JsonKey(
    
    name: r'resync_reason',
    required: true,
    includeIfNull: true,
  )


  final String? resyncReason;



  @JsonKey(
    
    name: r'resync_required',
    required: true,
    includeIfNull: false,
  )


  final bool resyncRequired;





    @override
    bool operator ==(Object other) => identical(this, other) || other is NotificationPage &&
      other.cursor == cursor &&
      other.more == more &&
      other.notifications == notifications &&
      other.radio == radio &&
      other.resyncReason == resyncReason &&
      other.resyncRequired == resyncRequired;

    @override
    int get hashCode =>
        cursor.hashCode +
        more.hashCode +
        notifications.hashCode +
        (radio == null ? 0 : radio.hashCode) +
        (resyncReason == null ? 0 : resyncReason.hashCode) +
        resyncRequired.hashCode;

  factory NotificationPage.fromJson(Map<String, dynamic> json) => _$NotificationPageFromJson(json);

  Map<String, dynamic> toJson() => _$NotificationPageToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

