//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'channel_update.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ChannelUpdate {
  /// Returns a new [ChannelUpdate] instance.
  ChannelUpdate({

     this.favorite,

     this.muted,

     this.notifyProfile,

     this.region,
  });

  @JsonKey(
    
    name: r'favorite',
    required: false,
    includeIfNull: false,
  )


  final bool? favorite;



  @JsonKey(
    
    name: r'muted',
    required: false,
    includeIfNull: false,
  )


  final bool? muted;



      /// A profile id, or null (or empty) for every message. Choosing a profile unmutes the channel
  @JsonKey(
    
    name: r'notify_profile',
    required: false,
    includeIfNull: false,
  )


  final String? notifyProfile;



      /// Name of a region (GET /regions) the sends of this channel are scoped to; null or empty: none. Read it back in Channel
  @JsonKey(
    
    name: r'region',
    required: false,
    includeIfNull: false,
  )


  final String? region;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ChannelUpdate &&
      other.favorite == favorite &&
      other.muted == muted &&
      other.notifyProfile == notifyProfile &&
      other.region == region;

    @override
    int get hashCode =>
        favorite.hashCode +
        muted.hashCode +
        (notifyProfile == null ? 0 : notifyProfile.hashCode) +
        (region == null ? 0 : region.hashCode);

  factory ChannelUpdate.fromJson(Map<String, dynamic> json) => _$ChannelUpdateFromJson(json);

  Map<String, dynamic> toJson() => _$ChannelUpdateToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

