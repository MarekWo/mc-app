//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:mc_api/src/model/delivery.dart';
import 'package:mc_api/src/model/message_author.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'message.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Message {
  /// Returns a new [Message] instance.
  Message({

    required  this.author,

     this.autoResent,

    required  this.canResend,

    required  this.conversation,

    required  this.delivery,

     this.echoState,

    required  this.echoes,

    required  this.hashSize,

    required  this.hops,

    required  this.id,

    required  this.kind,

    required  this.own,

    required  this.packetHash,

    required  this.pathLen,

    required  this.region,

     this.repeaters,

     this.rssi,

    required  this.sender,

    required  this.senderPrefix,

    required  this.senderTs,

    required  this.snr,

    required  this.text,

    required  this.ts,

    required  this.txtType,
  });

      /// Who wrote a room post (R18); null for anything else
  @JsonKey(
    
    name: r'author',
    required: true,
    includeIfNull: true,
  )


  final MessageAuthor? author;



      /// Revision 13: the server resent this own channel message by itself (at most once)
  @JsonKey(
    
    name: r'auto_resent',
    required: false,
    includeIfNull: false,
  )


  final bool? autoResent;



      /// An own channel message whose packet is stored (the firmware is checked by the resend)
  @JsonKey(
    
    name: r'can_resend',
    required: true,
    includeIfNull: false,
  )


  final bool canResend;



      /// c:<channel id> | d:<public key>; d:<12-hex sender prefix> for an incoming DM stored without a contact (revision 4); null for a sent DM whose contact was deleted and an incoming one stored without a contact whose sender prefix is not readable (old rows)
  @JsonKey(
    
    name: r'conversation',
    required: true,
    includeIfNull: true,
  )


  final String? conversation;



  @JsonKey(
    
    name: r'delivery',
    required: true,
    includeIfNull: true,
  )


  final Delivery? delivery;



      /// Own channel messages (revision 13, feature message.echo_state): waiting: no repeater echo yet, the server is checking (and resends once by itself after channel_resend.delay, see Settings); resent: put on air again (automatically or by a resend), checked again; heard: a repeater echoed it (also after failed); failed: this radio heard no echo after the checks. It does not mean the mesh never got it: the radio may just have heard no repeat. A later resend of the same packet makes no new echo, since repeaters drop a packet they already forwarded. Null for anything else and for messages sent before revision 13. Changes come as message.updated
  @JsonKey(
    
    name: r'echo_state',
    required: false,
    includeIfNull: false,
  unknownEnumValue: MessageEchoStateEnum.unknownDefaultOpenApi,
  )


  final MessageEchoStateEnum? echoState;



      /// Copies heard (channel messages; incoming DMs since revision 13, feature message.dm_echoes: null when its packet was not heard, e.g. queued while nothing was connected); the list: GET /messages/{id}/echoes
  @JsonKey(
    
    name: r'echoes',
    required: true,
    includeIfNull: true,
  )


  final int? echoes;



      /// Bytes per hop of the path, 1 to 3
  @JsonKey(
    
    name: r'hash_size',
    required: true,
    includeIfNull: true,
  )


  final int? hashSize;



      /// From path_len; 0 also for a direct route
  @JsonKey(
    
    name: r'hops',
    required: true,
    includeIfNull: true,
  )


  final int? hops;



      /// cm:<n> (channel) or dm:<n> (direct)
  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'kind',
    required: true,
    includeIfNull: false,
  unknownEnumValue: MessageKindEnum.unknownDefaultOpenApi,
  )


  final MessageKindEnum kind;



      /// Sent from this radio
  @JsonKey(
    
    name: r'own',
    required: true,
    includeIfNull: false,
  )


  final bool own;



      /// For analyzer links (channel messages; incoming DMs whose packet was heard, revision 13); null when the packet is not known
  @JsonKey(
    
    name: r'packet_hash',
    required: true,
    includeIfNull: true,
  )


  final String? packetHash;



  @JsonKey(
    
    name: r'path_len',
    required: true,
    includeIfNull: true,
  )


  final int? pathLen;



      /// Region the packet was sent to, when it is one of the regions of this server (channel messages)
  @JsonKey(
    
    name: r'region',
    required: true,
    includeIfNull: true,
  )


  final String? region;



      /// Own channel messages (revision 7): the repeaters that repeated it, as the distinct first hops of the copies heard, upper-case hex cut to the hash size of the first copy, in the order heard (the web UI echo badge counts them). Null for anything else; absent from servers before revision 7
  @JsonKey(
    
    name: r'repeaters',
    required: false,
    includeIfNull: false,
  )


  final List<String>? repeaters;



      /// Revision 13: RSSI (dBm) of the copy of an incoming DM the radio delivered; null for anything else
  @JsonKey(
    
    name: r'rssi',
    required: false,
    includeIfNull: false,
  )


  final int? rssi;



      /// Sender name (channel messages)
  @JsonKey(
    
    name: r'sender',
    required: true,
    includeIfNull: true,
  )


  final String? sender;



      /// Incoming DM stored without a contact (revision 4): the first 6 bytes of the sender key (12 hex), as the DM named it; its conversation is d:<this>. Null otherwise, also once the DM has moved to its contact
  @JsonKey(
    
    name: r'sender_prefix',
    required: true,
    includeIfNull: true,
  )


  final String? senderPrefix;



      /// Unix seconds on the clock of the sender (may be far off)
  @JsonKey(
    
    name: r'sender_ts',
    required: true,
    includeIfNull: true,
  )


  final int? senderTs;



  @JsonKey(
    
    name: r'snr',
    required: true,
    includeIfNull: true,
  )


  final num? snr;



  @JsonKey(
    
    name: r'text',
    required: true,
    includeIfNull: false,
  )


  final String text;



      /// Unix seconds, as received or sent
  @JsonKey(
    
    name: r'ts',
    required: true,
    includeIfNull: false,
  )


  final int ts;



  @JsonKey(
    
    name: r'txt_type',
    required: true,
    includeIfNull: false,
  )


  final int txtType;





    @override
    bool operator ==(Object other) => identical(this, other) || other is Message &&
      other.author == author &&
      other.autoResent == autoResent &&
      other.canResend == canResend &&
      other.conversation == conversation &&
      other.delivery == delivery &&
      other.echoState == echoState &&
      other.echoes == echoes &&
      other.hashSize == hashSize &&
      other.hops == hops &&
      other.id == id &&
      other.kind == kind &&
      other.own == own &&
      other.packetHash == packetHash &&
      other.pathLen == pathLen &&
      other.region == region &&
      other.repeaters == repeaters &&
      other.rssi == rssi &&
      other.sender == sender &&
      other.senderPrefix == senderPrefix &&
      other.senderTs == senderTs &&
      other.snr == snr &&
      other.text == text &&
      other.ts == ts &&
      other.txtType == txtType;

    @override
    int get hashCode =>
        (author == null ? 0 : author.hashCode) +
        autoResent.hashCode +
        canResend.hashCode +
        (conversation == null ? 0 : conversation.hashCode) +
        (delivery == null ? 0 : delivery.hashCode) +
        (echoState == null ? 0 : echoState.hashCode) +
        (echoes == null ? 0 : echoes.hashCode) +
        (hashSize == null ? 0 : hashSize.hashCode) +
        (hops == null ? 0 : hops.hashCode) +
        id.hashCode +
        kind.hashCode +
        own.hashCode +
        (packetHash == null ? 0 : packetHash.hashCode) +
        (pathLen == null ? 0 : pathLen.hashCode) +
        (region == null ? 0 : region.hashCode) +
        (repeaters == null ? 0 : repeaters.hashCode) +
        (rssi == null ? 0 : rssi.hashCode) +
        (sender == null ? 0 : sender.hashCode) +
        (senderPrefix == null ? 0 : senderPrefix.hashCode) +
        (senderTs == null ? 0 : senderTs.hashCode) +
        (snr == null ? 0 : snr.hashCode) +
        text.hashCode +
        ts.hashCode +
        txtType.hashCode;

  factory Message.fromJson(Map<String, dynamic> json) => _$MessageFromJson(json);

  Map<String, dynamic> toJson() => _$MessageToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

/// Own channel messages (revision 13, feature message.echo_state): waiting: no repeater echo yet, the server is checking (and resends once by itself after channel_resend.delay, see Settings); resent: put on air again (automatically or by a resend), checked again; heard: a repeater echoed it (also after failed); failed: this radio heard no echo after the checks. It does not mean the mesh never got it: the radio may just have heard no repeat. A later resend of the same packet makes no new echo, since repeaters drop a packet they already forwarded. Null for anything else and for messages sent before revision 13. Changes come as message.updated
enum MessageEchoStateEnum {
@JsonValue(r'waiting')
waiting(r'waiting'),
@JsonValue(r'resent')
resent(r'resent'),
@JsonValue(r'heard')
heard(r'heard'),
@JsonValue(r'failed')
failed(r'failed'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const MessageEchoStateEnum(this.value);

final String value;

@override
String toString() => value;
}


enum MessageKindEnum {
@JsonValue(r'channel')
channel(r'channel'),
@JsonValue(r'direct')
direct(r'direct'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const MessageKindEnum(this.value);

final String value;

@override
String toString() => value;
}


