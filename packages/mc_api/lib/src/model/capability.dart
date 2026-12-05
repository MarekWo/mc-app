//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'capability.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Capability {
  /// Returns a new [Capability] instance.
  Capability({

    required  this.cancellable,

    required  this.kind,

    required  this.ownerOnly,

    required  this.quick,

    required  this.sensitive,
  });

  @JsonKey(
    
    name: r'cancellable',
    required: true,
    includeIfNull: false,
  )


  final bool cancellable;



  @JsonKey(
    
    name: r'kind',
    required: true,
    includeIfNull: false,
  )


  final String kind;



  @JsonKey(
    
    name: r'owner_only',
    required: true,
    includeIfNull: false,
  )


  final bool ownerOnly;



      /// POST waits up to 5 s for it
  @JsonKey(
    
    name: r'quick',
    required: true,
    includeIfNull: false,
  )


  final bool quick;



      /// Result is never pushed; read it with GET
  @JsonKey(
    
    name: r'sensitive',
    required: true,
    includeIfNull: false,
  )


  final bool sensitive;





    @override
    bool operator ==(Object other) => identical(this, other) || other is Capability &&
      other.cancellable == cancellable &&
      other.kind == kind &&
      other.ownerOnly == ownerOnly &&
      other.quick == quick &&
      other.sensitive == sensitive;

    @override
    int get hashCode =>
        cancellable.hashCode +
        kind.hashCode +
        ownerOnly.hashCode +
        quick.hashCode +
        sensitive.hashCode;

  factory Capability.fromJson(Map<String, dynamic> json) => _$CapabilityFromJson(json);

  Map<String, dynamic> toJson() => _$CapabilityToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

