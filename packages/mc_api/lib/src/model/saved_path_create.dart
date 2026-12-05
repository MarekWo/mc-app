//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'saved_path_create.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SavedPathCreate {
  /// Returns a new [SavedPathCreate] instance.
  SavedPathCreate({

     this.hashSize,

     this.label,

    required  this.path,

     this.primary,
  });

      /// Bytes per hop; null: 1
  @JsonKey(
    
    name: r'hash_size',
    required: false,
    includeIfNull: false,
  unknownEnumValue: SavedPathCreateHashSizeEnum.unknownDefaultOpenApi,
  )


  final SavedPathCreateHashSizeEnum? hashSize;



  @JsonKey(
    
    name: r'label',
    required: false,
    includeIfNull: false,
  )


  final String? label;



      /// Hex, a multiple of hash_size bytes; at most 63, 32 or 21 hops of 1, 2 or 3 bytes
  @JsonKey(
    
    name: r'path',
    required: true,
    includeIfNull: false,
  )


  final String path;



      /// Takes it from the path that has it
  @JsonKey(
    
    name: r'primary',
    required: false,
    includeIfNull: false,
  )


  final bool? primary;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SavedPathCreate &&
      other.hashSize == hashSize &&
      other.label == label &&
      other.path == path &&
      other.primary == primary;

    @override
    int get hashCode =>
        (hashSize == null ? 0 : hashSize.hashCode) +
        (label == null ? 0 : label.hashCode) +
        path.hashCode +
        primary.hashCode;

  factory SavedPathCreate.fromJson(Map<String, dynamic> json) => _$SavedPathCreateFromJson(json);

  Map<String, dynamic> toJson() => _$SavedPathCreateToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

/// Bytes per hop; null: 1
enum SavedPathCreateHashSizeEnum {
@JsonValue(1)
number1('1'),
@JsonValue(2)
number2('2'),
@JsonValue(3)
number3('3'),
@JsonValue(11184809)
unknownDefaultOpenApi('11184809');

const SavedPathCreateHashSizeEnum(this.value);

final String value;

@override
String toString() => value;
}


