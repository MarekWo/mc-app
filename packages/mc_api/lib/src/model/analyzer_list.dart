//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:mc_api/src/model/analyzer.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'analyzer_list.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AnalyzerList {
  /// Returns a new [AnalyzerList] instance.
  AnalyzerList({

    required  this.analyzers,
  });

      /// The enabled ones, sorted by name (case ignored)
  @JsonKey(
    
    name: r'analyzers',
    required: true,
    includeIfNull: false,
  )


  final List<Analyzer> analyzers;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AnalyzerList &&
      other.analyzers == analyzers;

    @override
    int get hashCode =>
        analyzers.hashCode;

  factory AnalyzerList.fromJson(Map<String, dynamic> json) => _$AnalyzerListFromJson(json);

  Map<String, dynamic> toJson() => _$AnalyzerListToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

