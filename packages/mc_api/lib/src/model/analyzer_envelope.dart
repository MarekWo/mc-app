//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:mc_api/src/model/analyzer.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'analyzer_envelope.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AnalyzerEnvelope {
  /// Returns a new [AnalyzerEnvelope] instance.
  AnalyzerEnvelope({

    required  this.analyzer,
  });

  @JsonKey(
    
    name: r'analyzer',
    required: true,
    includeIfNull: false,
  )


  final Analyzer analyzer;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AnalyzerEnvelope &&
      other.analyzer == analyzer;

    @override
    int get hashCode =>
        analyzer.hashCode;

  factory AnalyzerEnvelope.fromJson(Map<String, dynamic> json) => _$AnalyzerEnvelopeFromJson(json);

  Map<String, dynamic> toJson() => _$AnalyzerEnvelopeToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

