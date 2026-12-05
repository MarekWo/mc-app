//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'radio_limits.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RadioLimits {
  /// Returns a new [RadioLimits] instance.
  RadioLimits({

    required  this.channelTextMax,

    required  this.channelsMax,

    required  this.channelsUsed,

    required  this.contactsMax,

    required  this.contactsUsed,

    required  this.dmTextMax,

    required  this.textMaxBytes,
  });

      /// What of it reaches the others in a channel: the radio puts its name in front and cuts the rest off. A region scope does not change it. Changes with the name
  @JsonKey(
    
    name: r'channel_text_max',
    required: true,
    includeIfNull: true,
  )


  final int? channelTextMax;



      /// Slots, the Public one included
  @JsonKey(
    
    name: r'channels_max',
    required: true,
    includeIfNull: true,
  )


  final int? channelsMax;



  @JsonKey(
    
    name: r'channels_used',
    required: true,
    includeIfNull: true,
  )


  final int? channelsUsed;



  @JsonKey(
    
    name: r'contacts_max',
    required: true,
    includeIfNull: true,
  )


  final int? contactsMax;



      /// On the radio (others are cached here)
  @JsonKey(
    
    name: r'contacts_used',
    required: true,
    includeIfNull: true,
  )


  final int? contactsUsed;



      /// What the radio sends in a direct message, its retries included; a longer one is refused
  @JsonKey(
    
    name: r'dm_text_max',
    required: true,
    includeIfNull: true,
  )


  final int? dmTextMax;



      /// What a send accepts (400 above), UTF-8 bytes
  @JsonKey(
    
    name: r'text_max_bytes',
    required: true,
    includeIfNull: true,
  )


  final int? textMaxBytes;





    @override
    bool operator ==(Object other) => identical(this, other) || other is RadioLimits &&
      other.channelTextMax == channelTextMax &&
      other.channelsMax == channelsMax &&
      other.channelsUsed == channelsUsed &&
      other.contactsMax == contactsMax &&
      other.contactsUsed == contactsUsed &&
      other.dmTextMax == dmTextMax &&
      other.textMaxBytes == textMaxBytes;

    @override
    int get hashCode =>
        (channelTextMax == null ? 0 : channelTextMax.hashCode) +
        (channelsMax == null ? 0 : channelsMax.hashCode) +
        (channelsUsed == null ? 0 : channelsUsed.hashCode) +
        (contactsMax == null ? 0 : contactsMax.hashCode) +
        (contactsUsed == null ? 0 : contactsUsed.hashCode) +
        (dmTextMax == null ? 0 : dmTextMax.hashCode) +
        (textMaxBytes == null ? 0 : textMaxBytes.hashCode);

  factory RadioLimits.fromJson(Map<String, dynamic> json) => _$RadioLimitsFromJson(json);

  Map<String, dynamic> toJson() => _$RadioLimitsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

