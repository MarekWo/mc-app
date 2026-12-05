//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:mc_api/src/model/sync_event.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'sync_page.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SyncPage {
  /// Returns a new [SyncPage] instance.
  SyncPage({

    required  this.cursor,

    required  this.events,

    required  this.more,

    required  this.radio,

    required  this.resyncReason,

    required  this.resyncRequired,
  });

      /// Opaque; send it back as since
  @JsonKey(
    
    name: r'cursor',
    required: true,
    includeIfNull: false,
  )


  final String cursor;



  @JsonKey(
    
    name: r'events',
    required: true,
    includeIfNull: false,
  )


  final List<SyncEvent> events;



      /// Another page follows at once (a viewer page may be empty and still have more)
  @JsonKey(
    
    name: r'more',
    required: true,
    includeIfNull: false,
  )


  final bool more;



      /// Public key of the radio this data belongs to; null before its first connect. Keep one cache per radio: the same channel has the same id on every radio
  @JsonKey(
    
    name: r'radio',
    required: true,
    includeIfNull: true,
  )


  final String? radio;



      /// no_cursor; log_changed (another radio, or a restored database: compare radio); expired (older than the kept events); ahead (the database went back in time)
  @JsonKey(
    
    name: r'resync_reason',
    required: true,
    includeIfNull: true,
  )


  final String? resyncReason;



      /// Keep the cursor, drop local state, re-read the resources, then follow /sync
  @JsonKey(
    
    name: r'resync_required',
    required: true,
    includeIfNull: false,
  )


  final bool resyncRequired;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SyncPage &&
      other.cursor == cursor &&
      other.events == events &&
      other.more == more &&
      other.radio == radio &&
      other.resyncReason == resyncReason &&
      other.resyncRequired == resyncRequired;

    @override
    int get hashCode =>
        cursor.hashCode +
        events.hashCode +
        more.hashCode +
        (radio == null ? 0 : radio.hashCode) +
        (resyncReason == null ? 0 : resyncReason.hashCode) +
        resyncRequired.hashCode;

  factory SyncPage.fromJson(Map<String, dynamic> json) => _$SyncPageFromJson(json);

  Map<String, dynamic> toJson() => _$SyncPageToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

