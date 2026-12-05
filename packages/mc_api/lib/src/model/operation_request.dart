//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'operation_request.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class OperationRequest {
  /// Returns a new [OperationRequest] instance.
  OperationRequest({

    required  this.kind,

     this.params,
  });

      /// One of GET /capabilities
  @JsonKey(
    
    name: r'kind',
    required: true,
    includeIfNull: false,
  )


  final String kind;



  @JsonKey(
    
    name: r'params',
    required: false,
    includeIfNull: false,
  )


  final Map<String, Object?>? params;





    @override
    bool operator ==(Object other) => identical(this, other) || other is OperationRequest &&
      other.kind == kind &&
      other.params == params;

    @override
    int get hashCode =>
        kind.hashCode +
        params.hashCode;

  factory OperationRequest.fromJson(Map<String, dynamic> json) => _$OperationRequestFromJson(json);

  Map<String, dynamic> toJson() => _$OperationRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

