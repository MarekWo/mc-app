//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:mc_api/src/model/message.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'message_list.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MessageList {
  /// Returns a new [MessageList] instance.
  MessageList({

    required  this.messages,
  });

  @JsonKey(
    
    name: r'messages',
    required: true,
    includeIfNull: false,
  )


  final List<Message> messages;





    @override
    bool operator ==(Object other) => identical(this, other) || other is MessageList &&
      other.messages == messages;

    @override
    int get hashCode =>
        messages.hashCode;

  factory MessageList.fromJson(Map<String, dynamic> json) => _$MessageListFromJson(json);

  Map<String, dynamic> toJson() => _$MessageListToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

