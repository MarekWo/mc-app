//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'cleanup_contact_newer.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CleanupContactNewer {
  /// Returns a new [CleanupContactNewer] instance.
  CleanupContactNewer({

    required  this.lastSeen,

    required  this.publicKey,
  });

  @JsonKey(
    
    name: r'last_seen',
    required: true,
    includeIfNull: false,
  )


  final int lastSeen;



  @JsonKey(
    
    name: r'public_key',
    required: true,
    includeIfNull: false,
  )


  final String publicKey;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CleanupContactNewer &&
      other.lastSeen == lastSeen &&
      other.publicKey == publicKey;

    @override
    int get hashCode =>
        lastSeen.hashCode +
        publicKey.hashCode;

  factory CleanupContactNewer.fromJson(Map<String, dynamic> json) => _$CleanupContactNewerFromJson(json);

  Map<String, dynamic> toJson() => _$CleanupContactNewerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

