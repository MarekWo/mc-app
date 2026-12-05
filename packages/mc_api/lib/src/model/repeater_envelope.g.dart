// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'repeater_envelope.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RepeaterEnvelopeCWProxy {
  RepeaterEnvelope repeater(Repeater repeater);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RepeaterEnvelope(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RepeaterEnvelope(...).copyWith(id: 12, name: "My name")
  /// ````
  RepeaterEnvelope call({Repeater repeater});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRepeaterEnvelope.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRepeaterEnvelope.copyWith.fieldName(...)`
class _$RepeaterEnvelopeCWProxyImpl implements _$RepeaterEnvelopeCWProxy {
  const _$RepeaterEnvelopeCWProxyImpl(this._value);

  final RepeaterEnvelope _value;

  @override
  RepeaterEnvelope repeater(Repeater repeater) => this(repeater: repeater);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RepeaterEnvelope(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RepeaterEnvelope(...).copyWith(id: 12, name: "My name")
  /// ````
  RepeaterEnvelope call({Object? repeater = const $CopyWithPlaceholder()}) {
    return RepeaterEnvelope(
      repeater: repeater == const $CopyWithPlaceholder()
          ? _value.repeater
          // ignore: cast_nullable_to_non_nullable
          : repeater as Repeater,
    );
  }
}

extension $RepeaterEnvelopeCopyWith on RepeaterEnvelope {
  /// Returns a callable class that can be used as follows: `instanceOfRepeaterEnvelope.copyWith(...)` or like so:`instanceOfRepeaterEnvelope.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RepeaterEnvelopeCWProxy get copyWith => _$RepeaterEnvelopeCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RepeaterEnvelope _$RepeaterEnvelopeFromJson(Map<String, dynamic> json) =>
    $checkedCreate('RepeaterEnvelope', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['repeater']);
      final val = RepeaterEnvelope(
        repeater: $checkedConvert(
          'repeater',
          (v) => Repeater.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$RepeaterEnvelopeToJson(RepeaterEnvelope instance) =>
    <String, dynamic>{'repeater': instance.repeater.toJson()};
