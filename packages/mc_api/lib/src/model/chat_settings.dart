//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'chat_settings.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ChatSettings {
  /// Returns a new [ChatSettings] instance.
  ChatSettings({

    required  this.pathPopupNoAutoclose,

    required  this.pathPopupTimeoutSec,

    required  this.quoteMaxBytes,
  });

      /// The web UI keeps its route popup open until a click outside (default false)
  @JsonKey(
    
    name: r'path_popup_no_autoclose',
    required: true,
    includeIfNull: false,
  )


  final bool pathPopupNoAutoclose;



      /// The web UI closes its route popup after this (default 8)
          // minimum: 1
          // maximum: 60
  @JsonKey(
    
    name: r'path_popup_timeout_sec',
    required: true,
    includeIfNull: false,
  )


  final int pathPopupTimeoutSec;



      /// A shortened quote keeps at most this many UTF-8 bytes (default 20)
          // minimum: 1
  @JsonKey(
    
    name: r'quote_max_bytes',
    required: true,
    includeIfNull: false,
  )


  final int quoteMaxBytes;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ChatSettings &&
      other.pathPopupNoAutoclose == pathPopupNoAutoclose &&
      other.pathPopupTimeoutSec == pathPopupTimeoutSec &&
      other.quoteMaxBytes == quoteMaxBytes;

    @override
    int get hashCode =>
        pathPopupNoAutoclose.hashCode +
        pathPopupTimeoutSec.hashCode +
        quoteMaxBytes.hashCode;

  factory ChatSettings.fromJson(Map<String, dynamic> json) => _$ChatSettingsFromJson(json);

  Map<String, dynamic> toJson() => _$ChatSettingsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

