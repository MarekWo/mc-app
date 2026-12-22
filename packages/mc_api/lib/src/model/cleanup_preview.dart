//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:mc_api/src/model/cleanup_kept_back.dart';
import 'package:mc_api/src/model/cleanup_contact.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'cleanup_preview.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CleanupPreview {
  /// Returns a new [CleanupPreview] instance.
  CleanupPreview({

    required  this.contacts,

    required  this.keptBack,

    required  this.scope,

    required  this.total,
  });

      /// All of them, the longest silent first
  @JsonKey(
    
    name: r'contacts',
    required: true,
    includeIfNull: false,
  )


  final List<CleanupContact> contacts;



  @JsonKey(
    
    name: r'kept_back',
    required: true,
    includeIfNull: false,
  )


  final CleanupKeptBack keptBack;



  @JsonKey(
    
    name: r'scope',
    required: true,
    includeIfNull: false,
  )


  final String scope;



  @JsonKey(
    
    name: r'total',
    required: true,
    includeIfNull: false,
  )


  final int total;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CleanupPreview &&
      other.contacts == contacts &&
      other.keptBack == keptBack &&
      other.scope == scope &&
      other.total == total;

    @override
    int get hashCode =>
        contacts.hashCode +
        keptBack.hashCode +
        scope.hashCode +
        total.hashCode;

  factory CleanupPreview.fromJson(Map<String, dynamic> json) => _$CleanupPreviewFromJson(json);

  Map<String, dynamic> toJson() => _$CleanupPreviewToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

