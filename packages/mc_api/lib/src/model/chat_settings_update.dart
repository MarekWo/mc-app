//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'chat_settings_update.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ChatSettingsUpdate {
  /// Returns a new [ChatSettingsUpdate] instance.
  ChatSettingsUpdate({

     this.pathPopupNoAutoclose,

     this.pathPopupTimeoutSec,

     this.quoteMaxBytes,
  });

  @JsonKey(
    
    name: r'path_popup_no_autoclose',
    required: false,
    includeIfNull: false,
  )


  final bool? pathPopupNoAutoclose;



          // minimum: 1
          // maximum: 60
  @JsonKey(
    
    name: r'path_popup_timeout_sec',
    required: false,
    includeIfNull: false,
  )


  final int? pathPopupTimeoutSec;



          // minimum: 1
          // maximum: 1000
  @JsonKey(
    
    name: r'quote_max_bytes',
    required: false,
    includeIfNull: false,
  )


  final int? quoteMaxBytes;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ChatSettingsUpdate &&
      other.pathPopupNoAutoclose == pathPopupNoAutoclose &&
      other.pathPopupTimeoutSec == pathPopupTimeoutSec &&
      other.quoteMaxBytes == quoteMaxBytes;

    @override
    int get hashCode =>
        pathPopupNoAutoclose.hashCode +
        pathPopupTimeoutSec.hashCode +
        quoteMaxBytes.hashCode;

  factory ChatSettingsUpdate.fromJson(Map<String, dynamic> json) => _$ChatSettingsUpdateFromJson(json);

  Map<String, dynamic> toJson() => _$ChatSettingsUpdateToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

