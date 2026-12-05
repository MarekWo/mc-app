// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ended.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$EndedCWProxy {
  Ended ended(int ended);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Ended(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Ended(...).copyWith(id: 12, name: "My name")
  /// ````
  Ended call({int ended});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfEnded.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfEnded.copyWith.fieldName(...)`
class _$EndedCWProxyImpl implements _$EndedCWProxy {
  const _$EndedCWProxyImpl(this._value);

  final Ended _value;

  @override
  Ended ended(int ended) => this(ended: ended);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Ended(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Ended(...).copyWith(id: 12, name: "My name")
  /// ````
  Ended call({Object? ended = const $CopyWithPlaceholder()}) {
    return Ended(
      ended: ended == const $CopyWithPlaceholder()
          ? _value.ended
          // ignore: cast_nullable_to_non_nullable
          : ended as int,
    );
  }
}

extension $EndedCopyWith on Ended {
  /// Returns a callable class that can be used as follows: `instanceOfEnded.copyWith(...)` or like so:`instanceOfEnded.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$EndedCWProxy get copyWith => _$EndedCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Ended _$EndedFromJson(Map<String, dynamic> json) =>
    $checkedCreate('Ended', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['ended']);
      final val = Ended(
        ended: $checkedConvert('ended', (v) => (v as num).toInt()),
      );
      return val;
    });

Map<String, dynamic> _$EndedToJson(Ended instance) => <String, dynamic>{
  'ended': instance.ended,
};
