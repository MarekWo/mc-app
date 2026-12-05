//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'contact_create.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ContactCreate {
  /// Returns a new [ContactCreate] instance.
  ContactCreate({

     this.flags,

     this.hashSize,

     this.name,

     this.path,

     this.publicKey,

     this.target,

     this.type,

     this.uri,
  });

      /// 0 to 255, target device only. Bits: the operation contact.flags
  @JsonKey(
    
    name: r'flags',
    required: false,
    includeIfNull: false,
  )


  final int? flags;



      /// Bytes per hop; null: 1
  @JsonKey(
    
    name: r'hash_size',
    required: false,
    includeIfNull: false,
  unknownEnumValue: ContactCreateHashSizeEnum.unknownDefaultOpenApi,
  )


  final ContactCreateHashSizeEnum? hashSize;



      /// At most 31 bytes of UTF-8
  @JsonKey(
    
    name: r'name',
    required: false,
    includeIfNull: false,
  )


  final String? name;



      /// Target device only. Hex, a multiple of hash_size bytes; at most 63, 32 or 21 hops of 1, 2 or 3 bytes; empty: direct; absent or null: flood
  @JsonKey(
    
    name: r'path',
    required: false,
    includeIfNull: false,
  )


  final String? path;



      /// 64 hex
  @JsonKey(
    
    name: r'public_key',
    required: false,
    includeIfNull: false,
  )


  final String? publicKey;



      /// Default device: the radio. cache: known to this server only, no radio needed
  @JsonKey(
    
    name: r'target',
    required: false,
    includeIfNull: false,
  unknownEnumValue: ContactCreateTargetEnum.unknownDefaultOpenApi,
  )


  final ContactCreateTargetEnum? target;



      /// 1 chat (default), 2 repeater, 3 room, 4 sensor
  @JsonKey(
    
    name: r'type',
    required: false,
    includeIfNull: false,
  unknownEnumValue: ContactCreateTypeEnum.unknownDefaultOpenApi,
  )


  final ContactCreateTypeEnum? type;



      /// meshcore://contact/add?... or a signed advert as meshcore://<hex> (its signature is checked). Instead of the fields
  @JsonKey(
    
    name: r'uri',
    required: false,
    includeIfNull: false,
  )


  final String? uri;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ContactCreate &&
      other.flags == flags &&
      other.hashSize == hashSize &&
      other.name == name &&
      other.path == path &&
      other.publicKey == publicKey &&
      other.target == target &&
      other.type == type &&
      other.uri == uri;

    @override
    int get hashCode =>
        (flags == null ? 0 : flags.hashCode) +
        (hashSize == null ? 0 : hashSize.hashCode) +
        (name == null ? 0 : name.hashCode) +
        (path == null ? 0 : path.hashCode) +
        (publicKey == null ? 0 : publicKey.hashCode) +
        target.hashCode +
        type.hashCode +
        (uri == null ? 0 : uri.hashCode);

  factory ContactCreate.fromJson(Map<String, dynamic> json) => _$ContactCreateFromJson(json);

  Map<String, dynamic> toJson() => _$ContactCreateToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

/// Bytes per hop; null: 1
enum ContactCreateHashSizeEnum {
@JsonValue(1)
number1('1'),
@JsonValue(2)
number2('2'),
@JsonValue(3)
number3('3'),
@JsonValue(11184809)
unknownDefaultOpenApi('11184809');

const ContactCreateHashSizeEnum(this.value);

final String value;

@override
String toString() => value;
}


/// Default device: the radio. cache: known to this server only, no radio needed
enum ContactCreateTargetEnum {
@JsonValue(r'device')
device(r'device'),
@JsonValue(r'cache')
cache(r'cache'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const ContactCreateTargetEnum(this.value);

final String value;

@override
String toString() => value;
}


/// 1 chat (default), 2 repeater, 3 room, 4 sensor
enum ContactCreateTypeEnum {
@JsonValue(1)
number1('1'),
@JsonValue(2)
number2('2'),
@JsonValue(3)
number3('3'),
@JsonValue(4)
number4('4'),
@JsonValue(11184809)
unknownDefaultOpenApi('11184809');

const ContactCreateTypeEnum(this.value);

final String value;

@override
String toString() => value;
}


