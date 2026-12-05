//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'revoked.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Revoked {
  /// Returns a new [Revoked] instance.
  Revoked({

    required  this.revoked,
  });

  @JsonKey(
    
    name: r'revoked',
    required: true,
    includeIfNull: false,
  )


  final int revoked;





    @override
    bool operator ==(Object other) => identical(this, other) || other is Revoked &&
      other.revoked == revoked;

    @override
    int get hashCode =>
        revoked.hashCode;

  factory Revoked.fromJson(Map<String, dynamic> json) => _$RevokedFromJson(json);

  Map<String, dynamic> toJson() => _$RevokedToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

