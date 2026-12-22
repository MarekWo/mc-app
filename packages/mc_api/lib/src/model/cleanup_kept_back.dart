//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:mc_api/src/model/cleanup_kept_back_reasons.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'cleanup_kept_back.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CleanupKeptBack {
  /// Returns a new [CleanupKeptBack] instance.
  CleanupKeptBack({

    required  this.reasons,

    required  this.total,
  });

  @JsonKey(
    
    name: r'reasons',
    required: true,
    includeIfNull: false,
  )


  final CleanupKeptBackReasons reasons;



      /// Contacts that matched and are never deleted
  @JsonKey(
    
    name: r'total',
    required: true,
    includeIfNull: false,
  )


  final int total;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CleanupKeptBack &&
      other.reasons == reasons &&
      other.total == total;

    @override
    int get hashCode =>
        reasons.hashCode +
        total.hashCode;

  factory CleanupKeptBack.fromJson(Map<String, dynamic> json) => _$CleanupKeptBackFromJson(json);

  Map<String, dynamic> toJson() => _$CleanupKeptBackToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

