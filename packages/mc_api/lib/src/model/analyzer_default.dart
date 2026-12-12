//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'analyzer_default.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AnalyzerDefault {
  /// Returns a new [AnalyzerDefault] instance.
  AnalyzerDefault({

    required  this.id,
  });

      /// The analyzer to make the default (the previous one stops being it)
  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final int id;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AnalyzerDefault &&
      other.id == id;

    @override
    int get hashCode =>
        id.hashCode;

  factory AnalyzerDefault.fromJson(Map<String, dynamic> json) => _$AnalyzerDefaultFromJson(json);

  Map<String, dynamic> toJson() => _$AnalyzerDefaultToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

