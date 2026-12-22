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

     this.deleted,

     this.done,

     this.failed,

     this.field,

     this.outcome,

     this.phase,

     this.publicKey,

     this.status,

     this.total,
  });

      /// contacts.cleanup: contacts deleted so far
  @JsonKey(
    
    name: r'deleted',
    required: false,
    includeIfNull: false,
  )


  final int? deleted;



      /// Steps done; may be absent
  @JsonKey(
    
    name: r'done',
    required: false,
    includeIfNull: false,
  )


  final int? done;



      /// contacts.cleanup: contacts not deleted so far
  @JsonKey(
    
    name: r'failed',
    required: false,
    includeIfNull: false,
  )


  final int? failed;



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



      /// contacts.cleanup: backup, then delete
  @JsonKey(
    
    name: r'phase',
    required: false,
    includeIfNull: false,
  )


  final String? phase;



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
      other.deleted == deleted &&
      other.done == done &&
      other.failed == failed &&
      other.field == field &&
      other.outcome == outcome &&
      other.phase == phase &&
      other.publicKey == publicKey &&
      other.status == status &&
      other.total == total;

    @override
    int get hashCode =>
        deleted.hashCode +
        done.hashCode +
        failed.hashCode +
        field.hashCode +
        outcome.hashCode +
        phase.hashCode +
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

