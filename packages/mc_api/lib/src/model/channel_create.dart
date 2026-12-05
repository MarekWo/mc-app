//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'channel_create.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ChannelCreate {
  /// Returns a new [ChannelCreate] instance.
  ChannelCreate({

     this.key,

    required  this.name,

     this.region,
  });

      /// 32 hex characters, not all zero. Absent, null or empty: the key of the #name, else a random one. Write-only (owners read it with /share); for a #name any other key is refused (400)
  @JsonKey(
    
    name: r'key',
    required: false,
    includeIfNull: false,
  )


  final String? key;



      /// At most 31 bytes of UTF-8 once trimmed, no control characters. A name that starts with # is a hashtag channel: its key comes from the name (case matters). Without # and without a key only letters, digits, _ and -
  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: false,
  )


  final String name;



      /// Name of a region (GET /regions) to scope its sends to
  @JsonKey(
    
    name: r'region',
    required: false,
    includeIfNull: false,
  )


  final String? region;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ChannelCreate &&
      other.key == key &&
      other.name == name &&
      other.region == region;

    @override
    int get hashCode =>
        (key == null ? 0 : key.hashCode) +
        name.hashCode +
        (region == null ? 0 : region.hashCode);

  factory ChannelCreate.fromJson(Map<String, dynamic> json) => _$ChannelCreateFromJson(json);

  Map<String, dynamic> toJson() => _$ChannelCreateToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

