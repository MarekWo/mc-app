//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:mc_api/src/model/chat_settings.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'chat_settings_envelope.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ChatSettingsEnvelope {
  /// Returns a new [ChatSettingsEnvelope] instance.
  ChatSettingsEnvelope({

    required  this.chat,
  });

  @JsonKey(
    
    name: r'chat',
    required: true,
    includeIfNull: false,
  )


  final ChatSettings chat;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ChatSettingsEnvelope &&
      other.chat == chat;

    @override
    int get hashCode =>
        chat.hashCode;

  factory ChatSettingsEnvelope.fromJson(Map<String, dynamic> json) => _$ChatSettingsEnvelopeFromJson(json);

  Map<String, dynamic> toJson() => _$ChatSettingsEnvelopeToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

