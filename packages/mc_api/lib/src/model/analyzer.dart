//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'analyzer.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Analyzer {
  /// Returns a new [Analyzer] instance.
  Analyzer({

    required  this.id,

    required  this.isDefault,

     this.isDisabled,

    required  this.name,

    required  this.urlTemplate,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final int id;



  @JsonKey(
    
    name: r'is_default',
    required: true,
    includeIfNull: false,
  )


  final bool isDefault;



      /// Revision 10. Always false but with include_disabled (owners)
  @JsonKey(
    
    name: r'is_disabled',
    required: false,
    includeIfNull: false,
  )


  final bool? isDisabled;



  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: false,
  )


  final String name;



      /// Replace {packetHash} with packet_hash
  @JsonKey(
    
    name: r'url_template',
    required: true,
    includeIfNull: false,
  )


  final String urlTemplate;





    @override
    bool operator ==(Object other) => identical(this, other) || other is Analyzer &&
      other.id == id &&
      other.isDefault == isDefault &&
      other.isDisabled == isDisabled &&
      other.name == name &&
      other.urlTemplate == urlTemplate;

    @override
    int get hashCode =>
        id.hashCode +
        isDefault.hashCode +
        isDisabled.hashCode +
        name.hashCode +
        urlTemplate.hashCode;

  factory Analyzer.fromJson(Map<String, dynamic> json) => _$AnalyzerFromJson(json);

  Map<String, dynamic> toJson() => _$AnalyzerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

