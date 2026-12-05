//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:mc_api/src/model/echo.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'echo_list.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class EchoList {
  /// Returns a new [EchoList] instance.
  EchoList({

    required  this.echoes,

    required  this.hasMore,
  });

      /// In the order heard, at most 200
  @JsonKey(
    
    name: r'echoes',
    required: true,
    includeIfNull: false,
  )


  final List<Echo> echoes;



  @JsonKey(
    
    name: r'has_more',
    required: true,
    includeIfNull: false,
  )


  final bool hasMore;





    @override
    bool operator ==(Object other) => identical(this, other) || other is EchoList &&
      other.echoes == echoes &&
      other.hasMore == hasMore;

    @override
    int get hashCode =>
        echoes.hashCode +
        hasMore.hashCode;

  factory EchoList.fromJson(Map<String, dynamic> json) => _$EchoListFromJson(json);

  Map<String, dynamic> toJson() => _$EchoListToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

