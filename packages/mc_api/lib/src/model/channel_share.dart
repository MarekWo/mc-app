//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'channel_share.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ChannelShare {
  /// Returns a new [ChannelShare] instance.
  ChannelShare({

    required  this.key,

    required  this.name,

    required  this.region,

    required  this.uri,
  });

      /// 32 hex characters. Anyone who has it can read and write in the channel: do not store or log it
  @JsonKey(
    
    name: r'key',
    required: true,
    includeIfNull: false,
  )


  final String key;



  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: false,
  )


  final String name;



  @JsonKey(
    
    name: r'region',
    required: true,
    includeIfNull: true,
  )


  final String? region;



      /// meshcore://channel/add?name=...&secret=...[&region_scope=...], for a QR code or a share card
  @JsonKey(
    
    name: r'uri',
    required: true,
    includeIfNull: false,
  )


  final String uri;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ChannelShare &&
      other.key == key &&
      other.name == name &&
      other.region == region &&
      other.uri == uri;

    @override
    int get hashCode =>
        key.hashCode +
        name.hashCode +
        (region == null ? 0 : region.hashCode) +
        uri.hashCode;

  factory ChannelShare.fromJson(Map<String, dynamic> json) => _$ChannelShareFromJson(json);

  Map<String, dynamic> toJson() => _$ChannelShareToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

