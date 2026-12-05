//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:mc_api/src/model/operation.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'operation_envelope.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class OperationEnvelope {
  /// Returns a new [OperationEnvelope] instance.
  OperationEnvelope({

    required  this.operation,
  });

  @JsonKey(
    
    name: r'operation',
    required: true,
    includeIfNull: false,
  )


  final Operation operation;





    @override
    bool operator ==(Object other) => identical(this, other) || other is OperationEnvelope &&
      other.operation == operation;

    @override
    int get hashCode =>
        operation.hashCode;

  factory OperationEnvelope.fromJson(Map<String, dynamic> json) => _$OperationEnvelopeFromJson(json);

  Map<String, dynamic> toJson() => _$OperationEnvelopeToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

