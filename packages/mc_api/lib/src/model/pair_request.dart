//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'pair_request.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PairRequest {
  /// Returns a new [PairRequest] instance.
  PairRequest({

    required  this.code,

     this.deviceName,
  });

  @JsonKey(
    
    name: r'code',
    required: true,
    includeIfNull: false,
  )


  final String code;



  @JsonKey(
    
    name: r'device_name',
    required: false,
    includeIfNull: false,
  )


  final String? deviceName;





    @override
    bool operator ==(Object other) => identical(this, other) || other is PairRequest &&
      other.code == code &&
      other.deviceName == deviceName;

    @override
    int get hashCode =>
        code.hashCode +
        deviceName.hashCode;

  factory PairRequest.fromJson(Map<String, dynamic> json) => _$PairRequestFromJson(json);

  Map<String, dynamic> toJson() => _$PairRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

