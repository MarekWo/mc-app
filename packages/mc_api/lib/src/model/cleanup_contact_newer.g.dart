// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cleanup_contact_newer.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CleanupContactNewerCWProxy {
  CleanupContactNewer lastSeen(int lastSeen);

  CleanupContactNewer publicKey(String publicKey);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CleanupContactNewer(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CleanupContactNewer(...).copyWith(id: 12, name: "My name")
  /// ````
  CleanupContactNewer call({int lastSeen, String publicKey});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCleanupContactNewer.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCleanupContactNewer.copyWith.fieldName(...)`
class _$CleanupContactNewerCWProxyImpl implements _$CleanupContactNewerCWProxy {
  const _$CleanupContactNewerCWProxyImpl(this._value);

  final CleanupContactNewer _value;

  @override
  CleanupContactNewer lastSeen(int lastSeen) => this(lastSeen: lastSeen);

  @override
  CleanupContactNewer publicKey(String publicKey) => this(publicKey: publicKey);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CleanupContactNewer(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CleanupContactNewer(...).copyWith(id: 12, name: "My name")
  /// ````
  CleanupContactNewer call({
    Object? lastSeen = const $CopyWithPlaceholder(),
    Object? publicKey = const $CopyWithPlaceholder(),
  }) {
    return CleanupContactNewer(
      lastSeen: lastSeen == const $CopyWithPlaceholder()
          ? _value.lastSeen
          // ignore: cast_nullable_to_non_nullable
          : lastSeen as int,
      publicKey: publicKey == const $CopyWithPlaceholder()
          ? _value.publicKey
          // ignore: cast_nullable_to_non_nullable
          : publicKey as String,
    );
  }
}

extension $CleanupContactNewerCopyWith on CleanupContactNewer {
  /// Returns a callable class that can be used as follows: `instanceOfCleanupContactNewer.copyWith(...)` or like so:`instanceOfCleanupContactNewer.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CleanupContactNewerCWProxy get copyWith =>
      _$CleanupContactNewerCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CleanupContactNewer _$CleanupContactNewerFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'CleanupContactNewer',
      json,
      ($checkedConvert) {
        $checkKeys(json, requiredKeys: const ['last_seen', 'public_key']);
        final val = CleanupContactNewer(
          lastSeen: $checkedConvert('last_seen', (v) => (v as num).toInt()),
          publicKey: $checkedConvert('public_key', (v) => v as String),
        );
        return val;
      },
      fieldKeyMap: const {'lastSeen': 'last_seen', 'publicKey': 'public_key'},
    );

Map<String, dynamic> _$CleanupContactNewerToJson(
  CleanupContactNewer instance,
) => <String, dynamic>{
  'last_seen': instance.lastSeen,
  'public_key': instance.publicKey,
};
