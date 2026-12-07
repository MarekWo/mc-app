//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'contact.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Contact {
  /// Returns a new [Contact] instance.
  Contact({

    required  this.blocked,

    required  this.conversation,

    required  this.firstSeen,

    required  this.flags,

    required  this.hashSize,

    required  this.ignored,

    required  this.lastAdvert,

    required  this.lastSeen,

    required  this.lat,

    required  this.lon,

    required  this.name,

    required  this.noAutoFlood,

    required  this.onDevice,

    required  this.outPathLen,

    required  this.path,

    required  this.pending,

    required  this.protected,

    required  this.publicKey,

    required  this.source_,

    required  this.type,
  });

  @JsonKey(
    
    name: r'blocked',
    required: true,
    includeIfNull: false,
  )


  final bool blocked;



  @JsonKey(
    
    name: r'conversation',
    required: true,
    includeIfNull: false,
  )


  final String conversation;



      /// Unix seconds (server clock)
  @JsonKey(
    
    name: r'first_seen',
    required: true,
    includeIfNull: true,
  )


  final int? firstSeen;



  @JsonKey(
    
    name: r'flags',
    required: true,
    includeIfNull: false,
  )


  final int flags;



      /// Bytes per hop of path, 1 to 3
  @JsonKey(
    
    name: r'hash_size',
    required: true,
    includeIfNull: true,
  )


  final int? hashSize;



  @JsonKey(
    
    name: r'ignored',
    required: true,
    includeIfNull: false,
  )


  final bool ignored;



      /// Unix seconds on the clock of the node, from its last advert (may be far off, even years ahead: compare with last_seen, never with the server time)
  @JsonKey(
    
    name: r'last_advert',
    required: true,
    includeIfNull: true,
  )


  final int? lastAdvert;



      /// Unix seconds (server clock)
  @JsonKey(
    
    name: r'last_seen',
    required: true,
    includeIfNull: true,
  )


  final int? lastSeen;



  @JsonKey(
    
    name: r'lat',
    required: true,
    includeIfNull: true,
  )


  final num? lat;



  @JsonKey(
    
    name: r'lon',
    required: true,
    includeIfNull: true,
  )


  final num? lon;



  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: false,
  )


  final String name;



  @JsonKey(
    
    name: r'no_auto_flood',
    required: true,
    includeIfNull: false,
  )


  final bool noAutoFlood;



      /// On the radio (source is how it became known)
  @JsonKey(
    
    name: r'on_device',
    required: true,
    includeIfNull: false,
  )


  final bool onDevice;



  @JsonKey(
    
    name: r'out_path_len',
    required: true,
    includeIfNull: true,
  )


  final int? outPathLen;



      /// Its path on the radio (hex); empty: direct; null: flood, unknown or not on the radio
  @JsonKey(
    
    name: r'path',
    required: true,
    includeIfNull: true,
  )


  final String? path;



      /// Waiting for approval (GET /contacts/pending)
  @JsonKey(
    
    name: r'pending',
    required: true,
    includeIfNull: false,
  )


  final bool pending;



  @JsonKey(
    
    name: r'protected',
    required: true,
    includeIfNull: false,
  )


  final bool protected;



  @JsonKey(
    
    name: r'public_key',
    required: true,
    includeIfNull: false,
  )


  final String publicKey;



  @JsonKey(
    
    name: r'source',
    required: true,
    includeIfNull: true,
  )


  final String? source_;



      /// 1 chat, 2 repeater, 3 room, 4 sensor
  @JsonKey(
    
    name: r'type',
    required: true,
    includeIfNull: false,
  )


  final int type;





    @override
    bool operator ==(Object other) => identical(this, other) || other is Contact &&
      other.blocked == blocked &&
      other.conversation == conversation &&
      other.firstSeen == firstSeen &&
      other.flags == flags &&
      other.hashSize == hashSize &&
      other.ignored == ignored &&
      other.lastAdvert == lastAdvert &&
      other.lastSeen == lastSeen &&
      other.lat == lat &&
      other.lon == lon &&
      other.name == name &&
      other.noAutoFlood == noAutoFlood &&
      other.onDevice == onDevice &&
      other.outPathLen == outPathLen &&
      other.path == path &&
      other.pending == pending &&
      other.protected == protected &&
      other.publicKey == publicKey &&
      other.source_ == source_ &&
      other.type == type;

    @override
    int get hashCode =>
        blocked.hashCode +
        conversation.hashCode +
        (firstSeen == null ? 0 : firstSeen.hashCode) +
        flags.hashCode +
        (hashSize == null ? 0 : hashSize.hashCode) +
        ignored.hashCode +
        (lastAdvert == null ? 0 : lastAdvert.hashCode) +
        (lastSeen == null ? 0 : lastSeen.hashCode) +
        (lat == null ? 0 : lat.hashCode) +
        (lon == null ? 0 : lon.hashCode) +
        name.hashCode +
        noAutoFlood.hashCode +
        onDevice.hashCode +
        (outPathLen == null ? 0 : outPathLen.hashCode) +
        (path == null ? 0 : path.hashCode) +
        pending.hashCode +
        protected.hashCode +
        publicKey.hashCode +
        (source_ == null ? 0 : source_.hashCode) +
        type.hashCode;

  factory Contact.fromJson(Map<String, dynamic> json) => _$ContactFromJson(json);

  Map<String, dynamic> toJson() => _$ContactToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

