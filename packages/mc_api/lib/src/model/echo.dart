//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'echo.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Echo {
  /// Returns a new [Echo] instance.
  Echo({

    required  this.direction,

    required  this.hashSize,

    required  this.hops,

    required  this.path,

     this.rssi,

    required  this.snr,

    required  this.ts,
  });

      /// sent: a repeat of a message from this radio, matched when it was heard
  @JsonKey(
    
    name: r'direction',
    required: true,
    includeIfNull: false,
  unknownEnumValue: EchoDirectionEnum.unknownDefaultOpenApi,
  )


  final EchoDirectionEnum direction;



      /// Bytes per hop
  @JsonKey(
    
    name: r'hash_size',
    required: true,
    includeIfNull: true,
  )


  final int? hashSize;



  @JsonKey(
    
    name: r'hops',
    required: true,
    includeIfNull: true,
  )


  final int? hops;



      /// Repeaters it came through, hex, hash_size bytes each; empty: straight from the sender; null: the stored one is damaged
  @JsonKey(
    
    name: r'path',
    required: true,
    includeIfNull: true,
  )


  final String? path;



      /// Revision 13: dBm; null for copies stored before
  @JsonKey(
    
    name: r'rssi',
    required: false,
    includeIfNull: false,
  )


  final int? rssi;



  @JsonKey(
    
    name: r'snr',
    required: true,
    includeIfNull: true,
  )


  final num? snr;



      /// When it was heard (unix seconds)
  @JsonKey(
    
    name: r'ts',
    required: true,
    includeIfNull: true,
  )


  final int? ts;





    @override
    bool operator ==(Object other) => identical(this, other) || other is Echo &&
      other.direction == direction &&
      other.hashSize == hashSize &&
      other.hops == hops &&
      other.path == path &&
      other.rssi == rssi &&
      other.snr == snr &&
      other.ts == ts;

    @override
    int get hashCode =>
        direction.hashCode +
        (hashSize == null ? 0 : hashSize.hashCode) +
        (hops == null ? 0 : hops.hashCode) +
        (path == null ? 0 : path.hashCode) +
        (rssi == null ? 0 : rssi.hashCode) +
        (snr == null ? 0 : snr.hashCode) +
        (ts == null ? 0 : ts.hashCode);

  factory Echo.fromJson(Map<String, dynamic> json) => _$EchoFromJson(json);

  Map<String, dynamic> toJson() => _$EchoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

/// sent: a repeat of a message from this radio, matched when it was heard
enum EchoDirectionEnum {
@JsonValue(r'incoming')
incoming(r'incoming'),
@JsonValue(r'sent')
sent(r'sent'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const EchoDirectionEnum(this.value);

final String value;

@override
String toString() => value;
}


