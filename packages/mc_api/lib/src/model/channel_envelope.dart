//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:mc_api/src/model/channel.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'channel_envelope.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ChannelEnvelope {
  /// Returns a new [ChannelEnvelope] instance.
  ChannelEnvelope({

    required  this.channel,
  });

  @JsonKey(
    
    name: r'channel',
    required: true,
    includeIfNull: false,
  )


  final Channel channel;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ChannelEnvelope &&
      other.channel == channel;

    @override
    int get hashCode =>
        channel.hashCode;

  factory ChannelEnvelope.fromJson(Map<String, dynamic> json) => _$ChannelEnvelopeFromJson(json);

  Map<String, dynamic> toJson() => _$ChannelEnvelopeToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

