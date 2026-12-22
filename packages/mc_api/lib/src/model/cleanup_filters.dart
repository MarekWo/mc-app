//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'cleanup_filters.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CleanupFilters {
  /// Returns a new [CleanupFilters] instance.
  CleanupFilters({

     this.fartherThanKm,

     this.heardOneDay,

     this.nameContains,

     this.nameExcludes,

     this.noPosition,

     this.notHeardDays,

     this.sameName,

     this.types,
  });

      /// From the own position of the radio, above 0. Never matches a contact without a position
          // maximum: 20040
  @JsonKey(
    
    name: r'farther_than_km',
    required: false,
    includeIfNull: false,
  )


  final num? fartherThanKm;



      /// First and last heard on the same day (time zone of the server), and that day is over
  @JsonKey(
    
    name: r'heard_one_day',
    required: false,
    includeIfNull: false,
  )


  final bool? heardOneDay;



      /// Case ignored
  @JsonKey(
    
    name: r'name_contains',
    required: false,
    includeIfNull: false,
  )


  final String? nameContains;



      /// The name does not contain it, case ignored
  @JsonKey(
    
    name: r'name_excludes',
    required: false,
    includeIfNull: false,
  )


  final String? nameExcludes;



      /// Not together with farther_than_km
  @JsonKey(
    
    name: r'no_position',
    required: false,
    includeIfNull: false,
  )


  final bool? noPosition;



      /// last_seen (server clock) is longer ago. Never matches a contact without a usable date
          // minimum: 1
          // maximum: 36500
  @JsonKey(
    
    name: r'not_heard_days',
    required: false,
    includeIfNull: false,
  )


  final int? notHeardDays;



      /// Another contact of exactly this name was heard later
  @JsonKey(
    
    name: r'same_name',
    required: false,
    includeIfNull: false,
  )


  final bool? sameName;



      /// 1 chat, 2 repeater, 3 room, 4 sensor. All four leave out contacts of an unknown type only, and do not count as a filter
  @JsonKey(
    
    name: r'types',
    required: false,
    includeIfNull: false,
  unknownEnumValue: CleanupFiltersTypesEnum.unknownDefaultOpenApi,
  )


  final List<CleanupFiltersTypesEnum>? types;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CleanupFilters &&
      other.fartherThanKm == fartherThanKm &&
      other.heardOneDay == heardOneDay &&
      other.nameContains == nameContains &&
      other.nameExcludes == nameExcludes &&
      other.noPosition == noPosition &&
      other.notHeardDays == notHeardDays &&
      other.sameName == sameName &&
      other.types == types;

    @override
    int get hashCode =>
        (fartherThanKm == null ? 0 : fartherThanKm.hashCode) +
        (heardOneDay == null ? 0 : heardOneDay.hashCode) +
        (nameContains == null ? 0 : nameContains.hashCode) +
        (nameExcludes == null ? 0 : nameExcludes.hashCode) +
        (noPosition == null ? 0 : noPosition.hashCode) +
        (notHeardDays == null ? 0 : notHeardDays.hashCode) +
        (sameName == null ? 0 : sameName.hashCode) +
        (types == null ? 0 : types.hashCode);

  factory CleanupFilters.fromJson(Map<String, dynamic> json) => _$CleanupFiltersFromJson(json);

  Map<String, dynamic> toJson() => _$CleanupFiltersToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum CleanupFiltersTypesEnum {
@JsonValue(1)
number1('1'),
@JsonValue(2)
number2('2'),
@JsonValue(3)
number3('3'),
@JsonValue(4)
number4('4'),
@JsonValue(11184809)
unknownDefaultOpenApi('11184809');

const CleanupFiltersTypesEnum(this.value);

final String value;

@override
String toString() => value;
}


