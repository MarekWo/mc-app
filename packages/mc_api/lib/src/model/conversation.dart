//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:mc_api/src/model/conversation_room.dart';
import 'package:mc_api/src/model/message.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'conversation.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Conversation {
  /// Returns a new [Conversation] instance.
  Conversation({

    required  this.attentionCount,

    required  this.channel,

    required  this.contact,

    required  this.contactPrefix,

    required  this.favorite,

    required  this.id,

    required  this.kind,

    required  this.lastMessage,

    required  this.muted,

    required  this.name,

    required  this.notifyProfile,

    required  this.readTs,

    required  this.room,

    required  this.unreadCount,
  });

      /// Unread messages that call for attention: none on a muted channel, on a profile channel only those passing the profile (R17). unread_count stays the plain count
  @JsonKey(
    
    name: r'attention_count',
    required: true,
    includeIfNull: false,
  )


  final int attentionCount;



      /// Channel id (channel conversations)
  @JsonKey(
    
    name: r'channel',
    required: true,
    includeIfNull: true,
  )


  final String? channel;



      /// Public key (direct conversations); null in a prefix conversation
  @JsonKey(
    
    name: r'contact',
    required: true,
    includeIfNull: true,
  )


  final String? contact;



      /// Prefix conversation (d:<12 hex>, revision 4, owners only): the sender key prefix. Its DMs came from a sender this server holds no contact for (never resolved, or deleted). name is the prefix too. When the key becomes known the DMs move to d:<public key> (conversation.relinked, data.moved) and this conversation is gone (404). Null for every other conversation
  @JsonKey(
    
    name: r'contact_prefix',
    required: true,
    includeIfNull: true,
  )


  final String? contactPrefix;



      /// Channel: its favourite switch. Direct and room (revision 9): the contact's favourite flag on the radio (contact.flags bit 0); false in a prefix conversation
  @JsonKey(
    
    name: r'favorite',
    required: true,
    includeIfNull: false,
  )


  final bool favorite;



      /// c:<channel id> | d:<public key> | d:<12-hex sender prefix> (revision 4)
  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



      /// room: a room server (R18); its id is still d:<public key>
  @JsonKey(
    
    name: r'kind',
    required: true,
    includeIfNull: false,
  unknownEnumValue: ConversationKindEnum.unknownDefaultOpenApi,
  )


  final ConversationKindEnum kind;



  @JsonKey(
    
    name: r'last_message',
    required: true,
    includeIfNull: true,
  )


  final Message? lastMessage;



  @JsonKey(
    
    name: r'muted',
    required: true,
    includeIfNull: false,
  )


  final bool muted;



  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: false,
  )


  final String name;



      /// The channel's notification profile id
  @JsonKey(
    
    name: r'notify_profile',
    required: true,
    includeIfNull: true,
  )


  final String? notifyProfile;



      /// Read up to (unix seconds), 0 = never
  @JsonKey(
    
    name: r'read_ts',
    required: true,
    includeIfNull: false,
  )


  final int readTs;



      /// Room conversations only
  @JsonKey(
    
    name: r'room',
    required: true,
    includeIfNull: true,
  )


  final ConversationRoom? room;



  @JsonKey(
    
    name: r'unread_count',
    required: true,
    includeIfNull: false,
  )


  final int unreadCount;





    @override
    bool operator ==(Object other) => identical(this, other) || other is Conversation &&
      other.attentionCount == attentionCount &&
      other.channel == channel &&
      other.contact == contact &&
      other.contactPrefix == contactPrefix &&
      other.favorite == favorite &&
      other.id == id &&
      other.kind == kind &&
      other.lastMessage == lastMessage &&
      other.muted == muted &&
      other.name == name &&
      other.notifyProfile == notifyProfile &&
      other.readTs == readTs &&
      other.room == room &&
      other.unreadCount == unreadCount;

    @override
    int get hashCode =>
        attentionCount.hashCode +
        (channel == null ? 0 : channel.hashCode) +
        (contact == null ? 0 : contact.hashCode) +
        (contactPrefix == null ? 0 : contactPrefix.hashCode) +
        favorite.hashCode +
        id.hashCode +
        kind.hashCode +
        (lastMessage == null ? 0 : lastMessage.hashCode) +
        muted.hashCode +
        name.hashCode +
        (notifyProfile == null ? 0 : notifyProfile.hashCode) +
        readTs.hashCode +
        (room == null ? 0 : room.hashCode) +
        unreadCount.hashCode;

  factory Conversation.fromJson(Map<String, dynamic> json) => _$ConversationFromJson(json);

  Map<String, dynamic> toJson() => _$ConversationToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

/// room: a room server (R18); its id is still d:<public key>
enum ConversationKindEnum {
@JsonValue(r'channel')
channel(r'channel'),
@JsonValue(r'direct')
direct(r'direct'),
@JsonValue(r'room')
room(r'room'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const ConversationKindEnum(this.value);

final String value;

@override
String toString() => value;
}


