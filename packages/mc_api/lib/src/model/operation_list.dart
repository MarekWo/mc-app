//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:mc_api/src/model/operation.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'operation_list.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class OperationList {
  /// Returns a new [OperationList] instance.
  OperationList({

    required  this.operations,
  });

      /// Newest first
  @JsonKey(
    
    name: r'operations',
    required: true,
    includeIfNull: false,
  )


  final List<Operation> operations;





    @override
    bool operator ==(Object other) => identical(this, other) || other is OperationList &&
      other.operations == operations;

    @override
    int get hashCode =>
        operations.hashCode;

  factory OperationList.fromJson(Map<String, dynamic> json) => _$OperationListFromJson(json);

  Map<String, dynamic> toJson() => _$OperationListToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

