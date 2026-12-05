//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'device_path.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class DevicePath {
  /// Returns a new [DevicePath] instance.
  DevicePath({

     this.hashSize,

    required  this.path,
  });

      /// Bytes per hop; null: 1
  @JsonKey(
    
    name: r'hash_size',
    required: false,
    includeIfNull: false,
  unknownEnumValue: DevicePathHashSizeEnum.unknownDefaultOpenApi,
  )


  final DevicePathHashSizeEnum? hashSize;



      /// Hex, a multiple of hash_size bytes; at most 63, 32 or 21 hops of 1, 2 or 3 bytes; empty: direct, no repeater in between
  @JsonKey(
    
    name: r'path',
    required: true,
    includeIfNull: false,
  )


  final String path;





    @override
    bool operator ==(Object other) => identical(this, other) || other is DevicePath &&
      other.hashSize == hashSize &&
      other.path == path;

    @override
    int get hashCode =>
        (hashSize == null ? 0 : hashSize.hashCode) +
        path.hashCode;

  factory DevicePath.fromJson(Map<String, dynamic> json) => _$DevicePathFromJson(json);

  Map<String, dynamic> toJson() => _$DevicePathToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

/// Bytes per hop; null: 1
enum DevicePathHashSizeEnum {
@JsonValue(1)
number1('1'),
@JsonValue(2)
number2('2'),
@JsonValue(3)
number3('3'),
@JsonValue(11184809)
unknownDefaultOpenApi('11184809');

const DevicePathHashSizeEnum(this.value);

final String value;

@override
String toString() => value;
}


