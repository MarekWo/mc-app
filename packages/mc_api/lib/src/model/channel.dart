//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'channel.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Channel {
  /// Returns a new [Channel] instance.
  Channel({

    required  this.conversation,

    required  this.id,

    required  this.isPublic,

    required  this.name,

    required  this.region,

    required  this.slot,
  });

  @JsonKey(
    
    name: r'conversation',
    required: true,
    includeIfNull: false,
  )


  final String conversation;



      /// Stable id: k + 16 hex (hash of the key) or n + 16 hex (hash of the name). The key itself is never served
  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



      /// The Public channel (slot 0): it cannot be deleted
  @JsonKey(
    
    name: r'is_public',
    required: true,
    includeIfNull: false,
  )


  final bool isPublic;



  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: false,
  )


  final String name;



      /// Region scope of sends
  @JsonKey(
    
    name: r'region',
    required: true,
    includeIfNull: true,
  )


  final String? region;



      /// Device slot today; slots are reused, never an id
  @JsonKey(
    
    name: r'slot',
    required: true,
    includeIfNull: true,
  )


  final int? slot;





    @override
    bool operator ==(Object other) => identical(this, other) || other is Channel &&
      other.conversation == conversation &&
      other.id == id &&
      other.isPublic == isPublic &&
      other.name == name &&
      other.region == region &&
      other.slot == slot;

    @override
    int get hashCode =>
        conversation.hashCode +
        id.hashCode +
        isPublic.hashCode +
        name.hashCode +
        (region == null ? 0 : region.hashCode) +
        (slot == null ? 0 : slot.hashCode);

  factory Channel.fromJson(Map<String, dynamic> json) => _$ChannelFromJson(json);

  Map<String, dynamic> toJson() => _$ChannelToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

