//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'contact_outcome.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ContactOutcome {
  /// Returns a new [ContactOutcome] instance.
  ContactOutcome({

    required  this.outcome,

    required  this.publicKey,
  });

      /// rejected or not_pending
  @JsonKey(
    
    name: r'outcome',
    required: true,
    includeIfNull: false,
  )


  final String outcome;



  @JsonKey(
    
    name: r'public_key',
    required: true,
    includeIfNull: false,
  )


  final String publicKey;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ContactOutcome &&
      other.outcome == outcome &&
      other.publicKey == publicKey;

    @override
    int get hashCode =>
        outcome.hashCode +
        publicKey.hashCode;

  factory ContactOutcome.fromJson(Map<String, dynamic> json) => _$ContactOutcomeFromJson(json);

  Map<String, dynamic> toJson() => _$ContactOutcomeToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

