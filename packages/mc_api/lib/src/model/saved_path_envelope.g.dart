// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'saved_path_envelope.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$SavedPathEnvelopeCWProxy {
  SavedPathEnvelope path(SavedPath path);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SavedPathEnvelope(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SavedPathEnvelope(...).copyWith(id: 12, name: "My name")
  /// ````
  SavedPathEnvelope call({SavedPath path});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfSavedPathEnvelope.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfSavedPathEnvelope.copyWith.fieldName(...)`
class _$SavedPathEnvelopeCWProxyImpl implements _$SavedPathEnvelopeCWProxy {
  const _$SavedPathEnvelopeCWProxyImpl(this._value);

  final SavedPathEnvelope _value;

  @override
  SavedPathEnvelope path(SavedPath path) => this(path: path);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SavedPathEnvelope(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SavedPathEnvelope(...).copyWith(id: 12, name: "My name")
  /// ````
  SavedPathEnvelope call({Object? path = const $CopyWithPlaceholder()}) {
    return SavedPathEnvelope(
      path: path == const $CopyWithPlaceholder()
          ? _value.path
          // ignore: cast_nullable_to_non_nullable
          : path as SavedPath,
    );
  }
}

extension $SavedPathEnvelopeCopyWith on SavedPathEnvelope {
  /// Returns a callable class that can be used as follows: `instanceOfSavedPathEnvelope.copyWith(...)` or like so:`instanceOfSavedPathEnvelope.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$SavedPathEnvelopeCWProxy get copyWith =>
      _$SavedPathEnvelopeCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SavedPathEnvelope _$SavedPathEnvelopeFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SavedPathEnvelope', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['path']);
      final val = SavedPathEnvelope(
        path: $checkedConvert(
          'path',
          (v) => SavedPath.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$SavedPathEnvelopeToJson(SavedPathEnvelope instance) =>
    <String, dynamic>{'path': instance.path.toJson()};
