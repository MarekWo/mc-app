//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:mc_api/src/model/operation_progress_info.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'operation_progress.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class OperationProgress {
  /// Returns a new [OperationProgress] instance.
  OperationProgress({

    required  this.cancellable,

    required  this.createdAt,

    required  this.error,

    required  this.errorType,

    required  this.finishedAt,

    required  this.id,

    required  this.info,

    required  this.kind,

    required  this.state,

    required  this.target,
  });

  @JsonKey(
    
    name: r'cancellable',
    required: true,
    includeIfNull: false,
  )


  final bool cancellable;



      /// Unix seconds
  @JsonKey(
    
    name: r'created_at',
    required: true,
    includeIfNull: false,
  )


  final num createdAt;



  @JsonKey(
    
    name: r'error',
    required: true,
    includeIfNull: true,
  )


  final String? error;



      /// Exception class name, e.g. RadioTimeout
  @JsonKey(
    
    name: r'error_type',
    required: true,
    includeIfNull: true,
  )


  final String? errorType;



      /// Unix seconds; null while running
  @JsonKey(
    
    name: r'finished_at',
    required: true,
    includeIfNull: true,
  )


  final num? finishedAt;



  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'info',
    required: true,
    includeIfNull: false,
  )


  final OperationProgressInfo info;



  @JsonKey(
    
    name: r'kind',
    required: true,
    includeIfNull: false,
  )


  final String kind;



  @JsonKey(
    
    name: r'state',
    required: true,
    includeIfNull: false,
  unknownEnumValue: OperationProgressStateEnum.unknownDefaultOpenApi,
  )


  final OperationProgressStateEnum state;



      /// What it acts on (a contact, a path...)
  @JsonKey(
    
    name: r'target',
    required: true,
    includeIfNull: true,
  )


  final String? target;





    @override
    bool operator ==(Object other) => identical(this, other) || other is OperationProgress &&
      other.cancellable == cancellable &&
      other.createdAt == createdAt &&
      other.error == error &&
      other.errorType == errorType &&
      other.finishedAt == finishedAt &&
      other.id == id &&
      other.info == info &&
      other.kind == kind &&
      other.state == state &&
      other.target == target;

    @override
    int get hashCode =>
        cancellable.hashCode +
        createdAt.hashCode +
        (error == null ? 0 : error.hashCode) +
        (errorType == null ? 0 : errorType.hashCode) +
        (finishedAt == null ? 0 : finishedAt.hashCode) +
        id.hashCode +
        info.hashCode +
        kind.hashCode +
        state.hashCode +
        (target == null ? 0 : target.hashCode);

  factory OperationProgress.fromJson(Map<String, dynamic> json) => _$OperationProgressFromJson(json);

  Map<String, dynamic> toJson() => _$OperationProgressToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum OperationProgressStateEnum {
@JsonValue(r'running')
running(r'running'),
@JsonValue(r'succeeded')
succeeded(r'succeeded'),
@JsonValue(r'failed')
failed(r'failed'),
@JsonValue(r'cancelled')
cancelled(r'cancelled'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const OperationProgressStateEnum(this.value);

final String value;

@override
String toString() => value;
}


