//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'settings_update_channel_resend.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SettingsUpdateChannelResend {
  /// Returns a new [SettingsUpdateChannelResend] instance.
  SettingsUpdateChannelResend({

     this.delay,

     this.enabled,
  });

      /// Seconds between the first 15 s without an echo and the resend (default 10)
          // minimum: 1
          // maximum: 120
  @JsonKey(
    
    name: r'delay',
    required: false,
    includeIfNull: false,
  )


  final int? delay;



      /// The automatic resend is on (default true). Off: failed after the first 15 s
  @JsonKey(
    
    name: r'enabled',
    required: false,
    includeIfNull: false,
  )


  final bool? enabled;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SettingsUpdateChannelResend &&
      other.delay == delay &&
      other.enabled == enabled;

    @override
    int get hashCode =>
        delay.hashCode +
        enabled.hashCode;

  factory SettingsUpdateChannelResend.fromJson(Map<String, dynamic> json) => _$SettingsUpdateChannelResendFromJson(json);

  Map<String, dynamic> toJson() => _$SettingsUpdateChannelResendToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

