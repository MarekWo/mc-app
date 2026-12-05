//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'operation_progress_info.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class OperationProgressInfo {
  /// Returns a new [OperationProgressInfo] instance.
  OperationProgressInfo({

     this.done,

     this.field,

     this.outcome,

     this.publicKey,

     this.status,

     this.total,
  });

      /// Steps done; may be absent
  @JsonKey(
    
    name: r'done',
    required: false,
    includeIfNull: false,
  )


  final int? done;



      /// repeater.settings.*: the setting
  @JsonKey(
    
    name: r'field',
    required: false,
    includeIfNull: false,
  )


  final String? field;



      /// contacts.approve: as in the result
  @JsonKey(
    
    name: r'outcome',
    required: false,
    includeIfNull: false,
  )


  final String? outcome;



      /// contacts.approve: the contact
  @JsonKey(
    
    name: r'public_key',
    required: false,
    includeIfNull: false,
  )


  final String? publicKey;



      /// repeater.settings.*: how it went, as in the result; not_tried for what was left out
  @JsonKey(
    
    name: r'status',
    required: false,
    includeIfNull: false,
  )


  final String? status;



      /// Steps in all; may be absent
  @JsonKey(
    
    name: r'total',
    required: false,
    includeIfNull: false,
  )


  final int? total;





    @override
    bool operator ==(Object other) => identical(this, other) || other is OperationProgressInfo &&
      other.done == done &&
      other.field == field &&
      other.outcome == outcome &&
      other.publicKey == publicKey &&
      other.status == status &&
      other.total == total;

    @override
    int get hashCode =>
        done.hashCode +
        field.hashCode +
        outcome.hashCode +
        publicKey.hashCode +
        status.hashCode +
        total.hashCode;

  factory OperationProgressInfo.fromJson(Map<String, dynamic> json) => _$OperationProgressInfoFromJson(json);

  Map<String, dynamic> toJson() => _$OperationProgressInfoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

