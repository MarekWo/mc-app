//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:mc_api/src/model/notify_frame_profile.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'notify_frame.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class NotifyFrame {
  /// Returns a new [NotifyFrame] instance.
  NotifyFrame({

    required  this.conversation,

     this.cursor,

    required  this.message,

    required  this.preview,

    required  this.profile,

     this.radio,

    required  this.reason,

    required  this.sender,

    required  this.sound,

    required  this.title,

    required  this.ts,

    required  this.txtType,
  });

  @JsonKey(
    
    name: r'conversation',
    required: true,
    includeIfNull: true,
  )


  final String? conversation;



      /// Revision 3 (feature notify.cursor): the position right after this alert in the event log. In GET /notifications items and in the frames of a notify-mode /api/v1/ws only (not in live frames of the full stream). Resume or page from it to get each alert once. A notification cursor: it skips events, so never use it as a /sync cursor of a cache
  @JsonKey(
    
    name: r'cursor',
    required: false,
    includeIfNull: false,
  )


  final String? cursor;



      /// cm:<id> | dm:<id>. Unique per radio: de-duplicate alerts by (radio, message)
  @JsonKey(
    
    name: r'message',
    required: true,
    includeIfNull: false,
  )


  final String message;



      /// At most 120 characters
  @JsonKey(
    
    name: r'preview',
    required: true,
    includeIfNull: false,
  )


  final String preview;



  @JsonKey(
    
    name: r'profile',
    required: true,
    includeIfNull: true,
  )


  final NotifyFrameProfile? profile;



      /// Revision 3 (feature notify.radio): public key of the radio the message came in on, as radio in /sync and X-MC-Radio; null before its first connect. Absent from older servers
  @JsonKey(
    
    name: r'radio',
    required: false,
    includeIfNull: false,
  )


  final String? radio;



      /// room: a post in a room server (R18)
  @JsonKey(
    
    name: r'reason',
    required: true,
    includeIfNull: false,
  unknownEnumValue: NotifyFrameReasonEnum.unknownDefaultOpenApi,
  )


  final NotifyFrameReasonEnum reason;



  @JsonKey(
    
    name: r'sender',
    required: true,
    includeIfNull: false,
  )


  final String sender;



  @JsonKey(
    
    name: r'sound',
    required: true,
    includeIfNull: false,
  )


  final bool sound;



  @JsonKey(
    
    name: r'title',
    required: true,
    includeIfNull: false,
  )


  final String title;



      /// Unix seconds: when the server received the message (as Message.ts; SyncEvent.ts is in milliseconds)
  @JsonKey(
    
    name: r'ts',
    required: true,
    includeIfNull: true,
  )


  final int? ts;



  @JsonKey(
    
    name: r'txt_type',
    required: true,
    includeIfNull: false,
  )


  final int txtType;





    @override
    bool operator ==(Object other) => identical(this, other) || other is NotifyFrame &&
      other.conversation == conversation &&
      other.cursor == cursor &&
      other.message == message &&
      other.preview == preview &&
      other.profile == profile &&
      other.radio == radio &&
      other.reason == reason &&
      other.sender == sender &&
      other.sound == sound &&
      other.title == title &&
      other.ts == ts &&
      other.txtType == txtType;

    @override
    int get hashCode =>
        (conversation == null ? 0 : conversation.hashCode) +
        cursor.hashCode +
        message.hashCode +
        preview.hashCode +
        (profile == null ? 0 : profile.hashCode) +
        (radio == null ? 0 : radio.hashCode) +
        reason.hashCode +
        sender.hashCode +
        sound.hashCode +
        title.hashCode +
        (ts == null ? 0 : ts.hashCode) +
        txtType.hashCode;

  factory NotifyFrame.fromJson(Map<String, dynamic> json) => _$NotifyFrameFromJson(json);

  Map<String, dynamic> toJson() => _$NotifyFrameToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

/// room: a post in a room server (R18)
enum NotifyFrameReasonEnum {
@JsonValue(r'channel')
channel(r'channel'),
@JsonValue(r'profile')
profile(r'profile'),
@JsonValue(r'dm')
dm(r'dm'),
@JsonValue(r'room')
room(r'room'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const NotifyFrameReasonEnum(this.value);

final String value;

@override
String toString() => value;
}


