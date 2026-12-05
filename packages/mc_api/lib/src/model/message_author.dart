//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'message_author.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MessageAuthor {
  /// Returns a new [MessageAuthor] instance.
  MessageAuthor({

    required  this.name,

    required  this.prefix,

    required  this.publicKey,
  });

      /// That contact's name; 'system' for the room's own posts
  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: true,
  )


  final String? name;



      /// First 4 bytes of the author key (8 hex)
  @JsonKey(
    
    name: r'prefix',
    required: true,
    includeIfNull: false,
  )


  final String prefix;



      /// The one contact with that prefix (the room itself for its system posts); null when none or several match
  @JsonKey(
    
    name: r'public_key',
    required: true,
    includeIfNull: true,
  )


  final String? publicKey;





    @override
    bool operator ==(Object other) => identical(this, other) || other is MessageAuthor &&
      other.name == name &&
      other.prefix == prefix &&
      other.publicKey == publicKey;

    @override
    int get hashCode =>
        (name == null ? 0 : name.hashCode) +
        prefix.hashCode +
        (publicKey == null ? 0 : publicKey.hashCode);

  factory MessageAuthor.fromJson(Map<String, dynamic> json) => _$MessageAuthorFromJson(json);

  Map<String, dynamic> toJson() => _$MessageAuthorToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

