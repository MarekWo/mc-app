//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'analyzer_update.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AnalyzerUpdate {
  /// Returns a new [AnalyzerUpdate] instance.
  AnalyzerUpdate({

     this.isDisabled,

     this.name,

     this.urlTemplate,
  });

  @JsonKey(
    
    name: r'is_disabled',
    required: false,
    includeIfNull: false,
  )


  final bool? isDisabled;



  @JsonKey(
    
    name: r'name',
    required: false,
    includeIfNull: false,
  )


  final String? name;



  @JsonKey(
    
    name: r'url_template',
    required: false,
    includeIfNull: false,
  )


  final String? urlTemplate;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AnalyzerUpdate &&
      other.isDisabled == isDisabled &&
      other.name == name &&
      other.urlTemplate == urlTemplate;

    @override
    int get hashCode =>
        isDisabled.hashCode +
        name.hashCode +
        urlTemplate.hashCode;

  factory AnalyzerUpdate.fromJson(Map<String, dynamic> json) => _$AnalyzerUpdateFromJson(json);

  Map<String, dynamic> toJson() => _$AnalyzerUpdateToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

