//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:mc_api/src/model/message.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'message_envelope.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MessageEnvelope {
  /// Returns a new [MessageEnvelope] instance.
  MessageEnvelope({

    required  this.message,
  });

  @JsonKey(
    
    name: r'message',
    required: true,
    includeIfNull: false,
  )


  final Message message;





    @override
    bool operator ==(Object other) => identical(this, other) || other is MessageEnvelope &&
      other.message == message;

    @override
    int get hashCode =>
        message.hashCode;

  factory MessageEnvelope.fromJson(Map<String, dynamic> json) => _$MessageEnvelopeFromJson(json);

  Map<String, dynamic> toJson() => _$MessageEnvelopeToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

