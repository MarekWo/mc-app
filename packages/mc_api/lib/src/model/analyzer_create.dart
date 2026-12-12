//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'analyzer_create.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AnalyzerCreate {
  /// Returns a new [AnalyzerCreate] instance.
  AnalyzerCreate({

     this.isDisabled,

    required  this.name,

    required  this.urlTemplate,
  });

      /// Default false
  @JsonKey(
    
    name: r'is_disabled',
    required: false,
    includeIfNull: false,
  )


  final bool? isDisabled;



      /// Unique (case ignored); trimmed, not empty
  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: false,
  )


  final String name;



      /// http:// or https://, with the {packetHash} placeholder
  @JsonKey(
    
    name: r'url_template',
    required: true,
    includeIfNull: false,
  )


  final String urlTemplate;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AnalyzerCreate &&
      other.isDisabled == isDisabled &&
      other.name == name &&
      other.urlTemplate == urlTemplate;

    @override
    int get hashCode =>
        isDisabled.hashCode +
        name.hashCode +
        urlTemplate.hashCode;

  factory AnalyzerCreate.fromJson(Map<String, dynamic> json) => _$AnalyzerCreateFromJson(json);

  Map<String, dynamic> toJson() => _$AnalyzerCreateToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

