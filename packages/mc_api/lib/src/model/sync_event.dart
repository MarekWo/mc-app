//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'sync_event.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SyncEvent {
  /// Returns a new [SyncEvent] instance.
  SyncEvent({

    required  this.conversation,

    required  this.cursor,

    required  this.data,

    required  this.id,

    required  this.kind,

    required  this.ts,

    required  this.type,
  });

      /// c:<channel id> | d:<public key> | d:<12-hex sender prefix> (revision 4)
  @JsonKey(
    
    name: r'conversation',
    required: true,
    includeIfNull: true,
  )


  final String? conversation;



      /// Resume point right after this event
  @JsonKey(
    
    name: r'cursor',
    required: true,
    includeIfNull: false,
  )


  final String cursor;



  @JsonKey(
    
    name: r'data',
    required: true,
    includeIfNull: true,
  )


  final Map<String, Object?>? data;



  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



      /// What the id names
  @JsonKey(
    
    name: r'kind',
    required: true,
    includeIfNull: false,
  )


  final String kind;



      /// Unix milliseconds
  @JsonKey(
    
    name: r'ts',
    required: true,
    includeIfNull: false,
  )


  final int ts;



      /// e.g. message.added; ignore unknown types
  @JsonKey(
    
    name: r'type',
    required: true,
    includeIfNull: false,
  )


  final String type;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SyncEvent &&
      other.conversation == conversation &&
      other.cursor == cursor &&
      other.data == data &&
      other.id == id &&
      other.kind == kind &&
      other.ts == ts &&
      other.type == type;

    @override
    int get hashCode =>
        (conversation == null ? 0 : conversation.hashCode) +
        cursor.hashCode +
        (data == null ? 0 : data.hashCode) +
        id.hashCode +
        kind.hashCode +
        ts.hashCode +
        type.hashCode;

  factory SyncEvent.fromJson(Map<String, dynamic> json) => _$SyncEventFromJson(json);

  Map<String, dynamic> toJson() => _$SyncEventToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

