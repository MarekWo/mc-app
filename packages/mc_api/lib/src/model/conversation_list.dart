//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:mc_api/src/model/conversation.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'conversation_list.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ConversationList {
  /// Returns a new [ConversationList] instance.
  ConversationList({

    required  this.conversations,
  });

      /// Order not significant
  @JsonKey(
    
    name: r'conversations',
    required: true,
    includeIfNull: false,
  )


  final List<Conversation> conversations;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ConversationList &&
      other.conversations == conversations;

    @override
    int get hashCode =>
        conversations.hashCode;

  factory ConversationList.fromJson(Map<String, dynamic> json) => _$ConversationListFromJson(json);

  Map<String, dynamic> toJson() => _$ConversationListToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

