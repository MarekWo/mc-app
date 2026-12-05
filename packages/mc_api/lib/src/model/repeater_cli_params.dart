//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'repeater_cli_params.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RepeaterCliParams {
  /// Returns a new [RepeaterCliParams] instance.
  RepeaterCliParams({

    required  this.command,

     this.confirmName,

    required  this.publicKey,
  });

      /// At most 160 bytes in one line, one less with a radio before companion firmware 1.16
  @JsonKey(
    
    name: r'command',
    required: true,
    includeIfNull: false,
  )


  final String command;



      /// The name of the node, for commands it may not come back from: poweroff, shutdown, erase, start ota, clkreboot, tempradio, set radio, set freq, set prv.key (400 without). region load is never sent: the node would swallow every later command
  @JsonKey(
    
    name: r'confirm_name',
    required: false,
    includeIfNull: false,
  )


  final String? confirmName;



      /// 64 hex
  @JsonKey(
    
    name: r'public_key',
    required: true,
    includeIfNull: false,
  )


  final String publicKey;





    @override
    bool operator ==(Object other) => identical(this, other) || other is RepeaterCliParams &&
      other.command == command &&
      other.confirmName == confirmName &&
      other.publicKey == publicKey;

    @override
    int get hashCode =>
        command.hashCode +
        (confirmName == null ? 0 : confirmName.hashCode) +
        publicKey.hashCode;

  factory RepeaterCliParams.fromJson(Map<String, dynamic> json) => _$RepeaterCliParamsFromJson(json);

  Map<String, dynamic> toJson() => _$RepeaterCliParamsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

