//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'cleanup_kept_back_reasons.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CleanupKeptBackReasons {
  /// Returns a new [CleanupKeptBackReasons] instance.
  CleanupKeptBackReasons({

    required  this.blocked,

    required  this.directMessages,

    required  this.myRepeater,

    required  this.protected,

    required  this.room,

    required  this.savedPath,
  });

      /// Blocked: forgetting it would unblock it
  @JsonKey(
    
    name: r'blocked',
    required: true,
    includeIfNull: false,
  )


  final int blocked;



      /// There are direct messages (or room posts) with it
  @JsonKey(
    
    name: r'direct_messages',
    required: true,
    includeIfNull: false,
  )


  final int directMessages;



      /// Listed in GET /repeaters
  @JsonKey(
    
    name: r'my_repeater',
    required: true,
    includeIfNull: false,
  )


  final int myRepeater;



      /// Protected contacts
  @JsonKey(
    
    name: r'protected',
    required: true,
    includeIfNull: false,
  )


  final int protected;



      /// A room with settings, a saved password or a login
  @JsonKey(
    
    name: r'room',
    required: true,
    includeIfNull: false,
  )


  final int room;



      /// A repeater or room server that may be a hop of a saved contact path
  @JsonKey(
    
    name: r'saved_path',
    required: true,
    includeIfNull: false,
  )


  final int savedPath;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CleanupKeptBackReasons &&
      other.blocked == blocked &&
      other.directMessages == directMessages &&
      other.myRepeater == myRepeater &&
      other.protected == protected &&
      other.room == room &&
      other.savedPath == savedPath;

    @override
    int get hashCode =>
        blocked.hashCode +
        directMessages.hashCode +
        myRepeater.hashCode +
        protected.hashCode +
        room.hashCode +
        savedPath.hashCode;

  factory CleanupKeptBackReasons.fromJson(Map<String, dynamic> json) => _$CleanupKeptBackReasonsFromJson(json);

  Map<String, dynamic> toJson() => _$CleanupKeptBackReasonsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

