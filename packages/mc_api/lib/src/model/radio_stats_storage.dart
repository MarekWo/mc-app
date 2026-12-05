//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'radio_stats_storage.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RadioStatsStorage {
  /// Returns a new [RadioStatsStorage] instance.
  RadioStatsStorage({

    required  this.totalKb,

    required  this.usedKb,
  });

  @JsonKey(
    
    name: r'total_kb',
    required: true,
    includeIfNull: true,
  )


  final num? totalKb;



  @JsonKey(
    
    name: r'used_kb',
    required: true,
    includeIfNull: true,
  )


  final num? usedKb;





    @override
    bool operator ==(Object other) => identical(this, other) || other is RadioStatsStorage &&
      other.totalKb == totalKb &&
      other.usedKb == usedKb;

    @override
    int get hashCode =>
        (totalKb == null ? 0 : totalKb.hashCode) +
        (usedKb == null ? 0 : usedKb.hashCode);

  factory RadioStatsStorage.fromJson(Map<String, dynamic> json) => _$RadioStatsStorageFromJson(json);

  Map<String, dynamic> toJson() => _$RadioStatsStorageToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

