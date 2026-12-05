// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'repeater_session.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RepeaterSessionCWProxy {
  RepeaterSession isAdmin(bool isAdmin);

  RepeaterSession loggedIn(bool loggedIn);

  RepeaterSession loggedInAt(num? loggedInAt);

  RepeaterSession permissions(int? permissions);

  RepeaterSession stale(bool stale);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RepeaterSession(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RepeaterSession(...).copyWith(id: 12, name: "My name")
  /// ````
  RepeaterSession call({
    bool isAdmin,
    bool loggedIn,
    num? loggedInAt,
    int? permissions,
    bool stale,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRepeaterSession.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRepeaterSession.copyWith.fieldName(...)`
class _$RepeaterSessionCWProxyImpl implements _$RepeaterSessionCWProxy {
  const _$RepeaterSessionCWProxyImpl(this._value);

  final RepeaterSession _value;

  @override
  RepeaterSession isAdmin(bool isAdmin) => this(isAdmin: isAdmin);

  @override
  RepeaterSession loggedIn(bool loggedIn) => this(loggedIn: loggedIn);

  @override
  RepeaterSession loggedInAt(num? loggedInAt) => this(loggedInAt: loggedInAt);

  @override
  RepeaterSession permissions(int? permissions) =>
      this(permissions: permissions);

  @override
  RepeaterSession stale(bool stale) => this(stale: stale);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RepeaterSession(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RepeaterSession(...).copyWith(id: 12, name: "My name")
  /// ````
  RepeaterSession call({
    Object? isAdmin = const $CopyWithPlaceholder(),
    Object? loggedIn = const $CopyWithPlaceholder(),
    Object? loggedInAt = const $CopyWithPlaceholder(),
    Object? permissions = const $CopyWithPlaceholder(),
    Object? stale = const $CopyWithPlaceholder(),
  }) {
    return RepeaterSession(
      isAdmin: isAdmin == const $CopyWithPlaceholder()
          ? _value.isAdmin
          // ignore: cast_nullable_to_non_nullable
          : isAdmin as bool,
      loggedIn: loggedIn == const $CopyWithPlaceholder()
          ? _value.loggedIn
          // ignore: cast_nullable_to_non_nullable
          : loggedIn as bool,
      loggedInAt: loggedInAt == const $CopyWithPlaceholder()
          ? _value.loggedInAt
          // ignore: cast_nullable_to_non_nullable
          : loggedInAt as num?,
      permissions: permissions == const $CopyWithPlaceholder()
          ? _value.permissions
          // ignore: cast_nullable_to_non_nullable
          : permissions as int?,
      stale: stale == const $CopyWithPlaceholder()
          ? _value.stale
          // ignore: cast_nullable_to_non_nullable
          : stale as bool,
    );
  }
}

extension $RepeaterSessionCopyWith on RepeaterSession {
  /// Returns a callable class that can be used as follows: `instanceOfRepeaterSession.copyWith(...)` or like so:`instanceOfRepeaterSession.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RepeaterSessionCWProxy get copyWith => _$RepeaterSessionCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RepeaterSession _$RepeaterSessionFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'RepeaterSession',
      json,
      ($checkedConvert) {
        $checkKeys(
          json,
          requiredKeys: const [
            'is_admin',
            'logged_in',
            'logged_in_at',
            'permissions',
            'stale',
          ],
        );
        final val = RepeaterSession(
          isAdmin: $checkedConvert('is_admin', (v) => v as bool),
          loggedIn: $checkedConvert('logged_in', (v) => v as bool),
          loggedInAt: $checkedConvert('logged_in_at', (v) => v as num?),
          permissions: $checkedConvert(
            'permissions',
            (v) => (v as num?)?.toInt(),
          ),
          stale: $checkedConvert('stale', (v) => v as bool),
        );
        return val;
      },
      fieldKeyMap: const {
        'isAdmin': 'is_admin',
        'loggedIn': 'logged_in',
        'loggedInAt': 'logged_in_at',
      },
    );

Map<String, dynamic> _$RepeaterSessionToJson(RepeaterSession instance) =>
    <String, dynamic>{
      'is_admin': instance.isAdmin,
      'logged_in': instance.loggedIn,
      'logged_in_at': instance.loggedInAt,
      'permissions': instance.permissions,
      'stale': instance.stale,
    };
