// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'contact_update.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ContactUpdateCWProxy {
  ContactUpdate blocked(bool? blocked);

  ContactUpdate ignored(bool? ignored);

  ContactUpdate noAutoFlood(bool? noAutoFlood);

  ContactUpdate protected(bool? protected);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ContactUpdate(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ContactUpdate(...).copyWith(id: 12, name: "My name")
  /// ````
  ContactUpdate call({
    bool? blocked,
    bool? ignored,
    bool? noAutoFlood,
    bool? protected,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfContactUpdate.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfContactUpdate.copyWith.fieldName(...)`
class _$ContactUpdateCWProxyImpl implements _$ContactUpdateCWProxy {
  const _$ContactUpdateCWProxyImpl(this._value);

  final ContactUpdate _value;

  @override
  ContactUpdate blocked(bool? blocked) => this(blocked: blocked);

  @override
  ContactUpdate ignored(bool? ignored) => this(ignored: ignored);

  @override
  ContactUpdate noAutoFlood(bool? noAutoFlood) =>
      this(noAutoFlood: noAutoFlood);

  @override
  ContactUpdate protected(bool? protected) => this(protected: protected);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ContactUpdate(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ContactUpdate(...).copyWith(id: 12, name: "My name")
  /// ````
  ContactUpdate call({
    Object? blocked = const $CopyWithPlaceholder(),
    Object? ignored = const $CopyWithPlaceholder(),
    Object? noAutoFlood = const $CopyWithPlaceholder(),
    Object? protected = const $CopyWithPlaceholder(),
  }) {
    return ContactUpdate(
      blocked: blocked == const $CopyWithPlaceholder()
          ? _value.blocked
          // ignore: cast_nullable_to_non_nullable
          : blocked as bool?,
      ignored: ignored == const $CopyWithPlaceholder()
          ? _value.ignored
          // ignore: cast_nullable_to_non_nullable
          : ignored as bool?,
      noAutoFlood: noAutoFlood == const $CopyWithPlaceholder()
          ? _value.noAutoFlood
          // ignore: cast_nullable_to_non_nullable
          : noAutoFlood as bool?,
      protected: protected == const $CopyWithPlaceholder()
          ? _value.protected
          // ignore: cast_nullable_to_non_nullable
          : protected as bool?,
    );
  }
}

extension $ContactUpdateCopyWith on ContactUpdate {
  /// Returns a callable class that can be used as follows: `instanceOfContactUpdate.copyWith(...)` or like so:`instanceOfContactUpdate.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ContactUpdateCWProxy get copyWith => _$ContactUpdateCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ContactUpdate _$ContactUpdateFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ContactUpdate', json, ($checkedConvert) {
      final val = ContactUpdate(
        blocked: $checkedConvert('blocked', (v) => v as bool?),
        ignored: $checkedConvert('ignored', (v) => v as bool?),
        noAutoFlood: $checkedConvert('no_auto_flood', (v) => v as bool?),
        protected: $checkedConvert('protected', (v) => v as bool?),
      );
      return val;
    }, fieldKeyMap: const {'noAutoFlood': 'no_auto_flood'});

Map<String, dynamic> _$ContactUpdateToJson(ContactUpdate instance) =>
    <String, dynamic>{
      'blocked': ?instance.blocked,
      'ignored': ?instance.ignored,
      'no_auto_flood': ?instance.noAutoFlood,
      'protected': ?instance.protected,
    };
