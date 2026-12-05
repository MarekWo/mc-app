//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'saved_path_update.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SavedPathUpdate {
  /// Returns a new [SavedPathUpdate] instance.
  SavedPathUpdate({

     this.hashSize,

     this.label,

     this.path,

     this.primary,
  });

      /// Null: unchanged
  @JsonKey(
    
    name: r'hash_size',
    required: false,
    includeIfNull: false,
  unknownEnumValue: SavedPathUpdateHashSizeEnum.unknownDefaultOpenApi,
  )


  final SavedPathUpdateHashSizeEnum? hashSize;



      /// Null or empty: none
  @JsonKey(
    
    name: r'label',
    required: false,
    includeIfNull: false,
  )


  final String? label;



      /// Null: unchanged
  @JsonKey(
    
    name: r'path',
    required: false,
    includeIfNull: false,
  )


  final String? path;



  @JsonKey(
    
    name: r'primary',
    required: false,
    includeIfNull: false,
  )


  final bool? primary;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SavedPathUpdate &&
      other.hashSize == hashSize &&
      other.label == label &&
      other.path == path &&
      other.primary == primary;

    @override
    int get hashCode =>
        (hashSize == null ? 0 : hashSize.hashCode) +
        (label == null ? 0 : label.hashCode) +
        (path == null ? 0 : path.hashCode) +
        primary.hashCode;

  factory SavedPathUpdate.fromJson(Map<String, dynamic> json) => _$SavedPathUpdateFromJson(json);

  Map<String, dynamic> toJson() => _$SavedPathUpdateToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

/// Null: unchanged
enum SavedPathUpdateHashSizeEnum {
@JsonValue(1)
number1('1'),
@JsonValue(2)
number2('2'),
@JsonValue(3)
number3('3'),
@JsonValue(11184809)
unknownDefaultOpenApi('11184809');

const SavedPathUpdateHashSizeEnum(this.value);

final String value;

@override
String toString() => value;
}


