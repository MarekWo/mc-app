//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:mc_api/src/model/radio_stats.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'radio_stats_envelope.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RadioStatsEnvelope {
  /// Returns a new [RadioStatsEnvelope] instance.
  RadioStatsEnvelope({

    required  this.stats,
  });

  @JsonKey(
    
    name: r'stats',
    required: true,
    includeIfNull: false,
  )


  final RadioStats stats;





    @override
    bool operator ==(Object other) => identical(this, other) || other is RadioStatsEnvelope &&
      other.stats == stats;

    @override
    int get hashCode =>
        stats.hashCode;

  factory RadioStatsEnvelope.fromJson(Map<String, dynamic> json) => _$RadioStatsEnvelopeFromJson(json);

  Map<String, dynamic> toJson() => _$RadioStatsEnvelopeToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

