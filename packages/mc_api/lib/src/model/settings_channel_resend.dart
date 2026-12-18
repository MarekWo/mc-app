//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'settings_channel_resend.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SettingsChannelResend {
  /// Returns a new [SettingsChannelResend] instance.
  SettingsChannelResend({

    required  this.delay,

    required  this.enabled,
  });

      /// Seconds between the first 15 s without an echo and the resend (default 10)
  @JsonKey(
    
    name: r'delay',
    required: true,
    includeIfNull: false,
  )


  final int delay;



      /// The automatic resend is on (default true). Off: failed after the first 15 s
  @JsonKey(
    
    name: r'enabled',
    required: true,
    includeIfNull: false,
  )


  final bool enabled;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SettingsChannelResend &&
      other.delay == delay &&
      other.enabled == enabled;

    @override
    int get hashCode =>
        delay.hashCode +
        enabled.hashCode;

  factory SettingsChannelResend.fromJson(Map<String, dynamic> json) => _$SettingsChannelResendFromJson(json);

  Map<String, dynamic> toJson() => _$SettingsChannelResendToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

