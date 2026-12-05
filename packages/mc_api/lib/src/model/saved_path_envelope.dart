//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:mc_api/src/model/saved_path.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'saved_path_envelope.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SavedPathEnvelope {
  /// Returns a new [SavedPathEnvelope] instance.
  SavedPathEnvelope({

    required  this.path,
  });

  @JsonKey(
    
    name: r'path',
    required: true,
    includeIfNull: false,
  )


  final SavedPath path;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SavedPathEnvelope &&
      other.path == path;

    @override
    int get hashCode =>
        path.hashCode;

  factory SavedPathEnvelope.fromJson(Map<String, dynamic> json) => _$SavedPathEnvelopeFromJson(json);

  Map<String, dynamic> toJson() => _$SavedPathEnvelopeToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

