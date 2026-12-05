//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:mc_api/src/model/contact_outcome.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'contact_outcomes.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ContactOutcomes {
  /// Returns a new [ContactOutcomes] instance.
  ContactOutcomes({

    required  this.outcomes,
  });

  @JsonKey(
    
    name: r'outcomes',
    required: true,
    includeIfNull: false,
  )


  final List<ContactOutcome> outcomes;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ContactOutcomes &&
      other.outcomes == outcomes;

    @override
    int get hashCode =>
        outcomes.hashCode;

  factory ContactOutcomes.fromJson(Map<String, dynamic> json) => _$ContactOutcomesFromJson(json);

  Map<String, dynamic> toJson() => _$ContactOutcomesToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

