//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:mc_api/src/model/message.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'message_page.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MessagePage {
  /// Returns a new [MessagePage] instance.
  MessagePage({

    required  this.hasMore,

    required  this.hasOlder,

    required  this.messages,
  });

      /// More messages beyond this page (older ones without after, newer ones with after or at)
  @JsonKey(
    
    name: r'has_more',
    required: true,
    includeIfNull: false,
  )


  final bool hasMore;



      /// Messages older than this page exist
  @JsonKey(
    
    name: r'has_older',
    required: true,
    includeIfNull: false,
  )


  final bool hasOlder;



      /// Oldest first
  @JsonKey(
    
    name: r'messages',
    required: true,
    includeIfNull: false,
  )


  final List<Message> messages;





    @override
    bool operator ==(Object other) => identical(this, other) || other is MessagePage &&
      other.hasMore == hasMore &&
      other.hasOlder == hasOlder &&
      other.messages == messages;

    @override
    int get hashCode =>
        hasMore.hashCode +
        hasOlder.hashCode +
        messages.hashCode;

  factory MessagePage.fromJson(Map<String, dynamic> json) => _$MessagePageFromJson(json);

  Map<String, dynamic> toJson() => _$MessagePageToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

