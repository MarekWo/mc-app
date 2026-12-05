//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'database_counts.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class DatabaseCounts {
  /// Returns a new [DatabaseCounts] instance.
  DatabaseCounts({

    required  this.acks,

    required  this.advertisements,

    required  this.channelMessages,

    required  this.channels,

    required  this.contactPaths,

    required  this.contacts,

    required  this.dbSizeBytes,

    required  this.directMessages,

    required  this.echoes,

    required  this.paths,

    required  this.readStatus,
  });

  @JsonKey(
    
    name: r'acks',
    required: true,
    includeIfNull: true,
  )


  final int? acks;



  @JsonKey(
    
    name: r'advertisements',
    required: true,
    includeIfNull: true,
  )


  final int? advertisements;



  @JsonKey(
    
    name: r'channel_messages',
    required: true,
    includeIfNull: true,
  )


  final int? channelMessages;



  @JsonKey(
    
    name: r'channels',
    required: true,
    includeIfNull: true,
  )


  final int? channels;



  @JsonKey(
    
    name: r'contact_paths',
    required: true,
    includeIfNull: true,
  )


  final int? contactPaths;



  @JsonKey(
    
    name: r'contacts',
    required: true,
    includeIfNull: true,
  )


  final int? contacts;



  @JsonKey(
    
    name: r'db_size_bytes',
    required: true,
    includeIfNull: true,
  )


  final int? dbSizeBytes;



  @JsonKey(
    
    name: r'direct_messages',
    required: true,
    includeIfNull: true,
  )


  final int? directMessages;



  @JsonKey(
    
    name: r'echoes',
    required: true,
    includeIfNull: true,
  )


  final int? echoes;



  @JsonKey(
    
    name: r'paths',
    required: true,
    includeIfNull: true,
  )


  final int? paths;



  @JsonKey(
    
    name: r'read_status',
    required: true,
    includeIfNull: true,
  )


  final int? readStatus;





    @override
    bool operator ==(Object other) => identical(this, other) || other is DatabaseCounts &&
      other.acks == acks &&
      other.advertisements == advertisements &&
      other.channelMessages == channelMessages &&
      other.channels == channels &&
      other.contactPaths == contactPaths &&
      other.contacts == contacts &&
      other.dbSizeBytes == dbSizeBytes &&
      other.directMessages == directMessages &&
      other.echoes == echoes &&
      other.paths == paths &&
      other.readStatus == readStatus;

    @override
    int get hashCode =>
        (acks == null ? 0 : acks.hashCode) +
        (advertisements == null ? 0 : advertisements.hashCode) +
        (channelMessages == null ? 0 : channelMessages.hashCode) +
        (channels == null ? 0 : channels.hashCode) +
        (contactPaths == null ? 0 : contactPaths.hashCode) +
        (contacts == null ? 0 : contacts.hashCode) +
        (dbSizeBytes == null ? 0 : dbSizeBytes.hashCode) +
        (directMessages == null ? 0 : directMessages.hashCode) +
        (echoes == null ? 0 : echoes.hashCode) +
        (paths == null ? 0 : paths.hashCode) +
        (readStatus == null ? 0 : readStatus.hashCode);

  factory DatabaseCounts.fromJson(Map<String, dynamic> json) => _$DatabaseCountsFromJson(json);

  Map<String, dynamic> toJson() => _$DatabaseCountsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

