//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:mc_api/src/model/operation_with_result.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'operation_result_envelope.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class OperationResultEnvelope {
  /// Returns a new [OperationResultEnvelope] instance.
  OperationResultEnvelope({

    required  this.operation,
  });

  @JsonKey(
    
    name: r'operation',
    required: true,
    includeIfNull: false,
  )


  final OperationWithResult operation;





    @override
    bool operator ==(Object other) => identical(this, other) || other is OperationResultEnvelope &&
      other.operation == operation;

    @override
    int get hashCode =>
        operation.hashCode;

  factory OperationResultEnvelope.fromJson(Map<String, dynamic> json) => _$OperationResultEnvelopeFromJson(json);

  Map<String, dynamic> toJson() => _$OperationResultEnvelopeToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

