// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'contact_outcomes.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ContactOutcomesCWProxy {
  ContactOutcomes outcomes(List<ContactOutcome> outcomes);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ContactOutcomes(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ContactOutcomes(...).copyWith(id: 12, name: "My name")
  /// ````
  ContactOutcomes call({List<ContactOutcome> outcomes});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfContactOutcomes.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfContactOutcomes.copyWith.fieldName(...)`
class _$ContactOutcomesCWProxyImpl implements _$ContactOutcomesCWProxy {
  const _$ContactOutcomesCWProxyImpl(this._value);

  final ContactOutcomes _value;

  @override
  ContactOutcomes outcomes(List<ContactOutcome> outcomes) =>
      this(outcomes: outcomes);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ContactOutcomes(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ContactOutcomes(...).copyWith(id: 12, name: "My name")
  /// ````
  ContactOutcomes call({Object? outcomes = const $CopyWithPlaceholder()}) {
    return ContactOutcomes(
      outcomes: outcomes == const $CopyWithPlaceholder()
          ? _value.outcomes
          // ignore: cast_nullable_to_non_nullable
          : outcomes as List<ContactOutcome>,
    );
  }
}

extension $ContactOutcomesCopyWith on ContactOutcomes {
  /// Returns a callable class that can be used as follows: `instanceOfContactOutcomes.copyWith(...)` or like so:`instanceOfContactOutcomes.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ContactOutcomesCWProxy get copyWith => _$ContactOutcomesCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ContactOutcomes _$ContactOutcomesFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ContactOutcomes', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['outcomes']);
      final val = ContactOutcomes(
        outcomes: $checkedConvert(
          'outcomes',
          (v) => (v as List<dynamic>)
              .map((e) => ContactOutcome.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$ContactOutcomesToJson(ContactOutcomes instance) =>
    <String, dynamic>{
      'outcomes': instance.outcomes.map((e) => e.toJson()).toList(),
    };
