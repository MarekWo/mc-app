//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:mc_api/src/model/conversation.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'conversation_envelope.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ConversationEnvelope {
  /// Returns a new [ConversationEnvelope] instance.
  ConversationEnvelope({

    required  this.conversation,
  });

  @JsonKey(
    
    name: r'conversation',
    required: true,
    includeIfNull: false,
  )


  final Conversation conversation;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ConversationEnvelope &&
      other.conversation == conversation;

    @override
    int get hashCode =>
        conversation.hashCode;

  factory ConversationEnvelope.fromJson(Map<String, dynamic> json) => _$ConversationEnvelopeFromJson(json);

  Map<String, dynamic> toJson() => _$ConversationEnvelopeToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

