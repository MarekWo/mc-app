//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'saved_path.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SavedPath {
  /// Returns a new [SavedPath] instance.
  SavedPath({

    required  this.hashSize,

    required  this.id,

    required  this.label,

    required  this.order,

    required  this.path,

    required  this.primary,
  });

  @JsonKey(
    
    name: r'hash_size',
    required: true,
    includeIfNull: false,
  )


  final int hashSize;



  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final int id;



  @JsonKey(
    
    name: r'label',
    required: true,
    includeIfNull: false,
  )


  final String label;



      /// The order DM retries try them in
  @JsonKey(
    
    name: r'order',
    required: true,
    includeIfNull: false,
  )


  final int order;



      /// Hex
  @JsonKey(
    
    name: r'path',
    required: true,
    includeIfNull: false,
  )


  final String path;



      /// The path the contact goes back to after retries
  @JsonKey(
    
    name: r'primary',
    required: true,
    includeIfNull: false,
  )


  final bool primary;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SavedPath &&
      other.hashSize == hashSize &&
      other.id == id &&
      other.label == label &&
      other.order == order &&
      other.path == path &&
      other.primary == primary;

    @override
    int get hashCode =>
        hashSize.hashCode +
        id.hashCode +
        label.hashCode +
        order.hashCode +
        path.hashCode +
        primary.hashCode;

  factory SavedPath.fromJson(Map<String, dynamic> json) => _$SavedPathFromJson(json);

  Map<String, dynamic> toJson() => _$SavedPathToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

