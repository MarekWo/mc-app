//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'repeater_cli_result.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RepeaterCliResult {
  /// Returns a new [RepeaterCliResult] instance.
  RepeaterCliResult({

    required  this.elapsedMs,

    required  this.reply,
  });

  @JsonKey(
    
    name: r'elapsed_ms',
    required: true,
    includeIfNull: false,
  )


  final int elapsedMs;



      /// At most 160 bytes; a changed admin password is masked
  @JsonKey(
    
    name: r'reply',
    required: true,
    includeIfNull: false,
  )


  final String reply;





    @override
    bool operator ==(Object other) => identical(this, other) || other is RepeaterCliResult &&
      other.elapsedMs == elapsedMs &&
      other.reply == reply;

    @override
    int get hashCode =>
        elapsedMs.hashCode +
        reply.hashCode;

  factory RepeaterCliResult.fromJson(Map<String, dynamic> json) => _$RepeaterCliResultFromJson(json);

  Map<String, dynamic> toJson() => _$RepeaterCliResultToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

