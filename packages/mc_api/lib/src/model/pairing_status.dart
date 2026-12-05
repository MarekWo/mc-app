//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:mc_api/src/model/pairing_state.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'pairing_status.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PairingStatus {
  /// Returns a new [PairingStatus] instance.
  PairingStatus({

    required  this.pairing,
  });

  @JsonKey(
    
    name: r'pairing',
    required: true,
    includeIfNull: true,
  )


  final PairingState? pairing;





    @override
    bool operator ==(Object other) => identical(this, other) || other is PairingStatus &&
      other.pairing == pairing;

    @override
    int get hashCode =>
        (pairing == null ? 0 : pairing.hashCode);

  factory PairingStatus.fromJson(Map<String, dynamic> json) => _$PairingStatusFromJson(json);

  Map<String, dynamic> toJson() => _$PairingStatusToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

