// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'repeater_session_info.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RepeaterSessionInfoCWProxy {
  RepeaterSessionInfo name(String name);

  RepeaterSessionInfo publicKey(String publicKey);

  RepeaterSessionInfo saved(bool saved);

  RepeaterSessionInfo session(RepeaterSession session);

  RepeaterSessionInfo type(RepeaterSessionInfoTypeEnum type);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RepeaterSessionInfo(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RepeaterSessionInfo(...).copyWith(id: 12, name: "My name")
  /// ````
  RepeaterSessionInfo call({
    String name,
    String publicKey,
    bool saved,
    RepeaterSession session,
    RepeaterSessionInfoTypeEnum type,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRepeaterSessionInfo.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRepeaterSessionInfo.copyWith.fieldName(...)`
class _$RepeaterSessionInfoCWProxyImpl implements _$RepeaterSessionInfoCWProxy {
  const _$RepeaterSessionInfoCWProxyImpl(this._value);

  final RepeaterSessionInfo _value;

  @override
  RepeaterSessionInfo name(String name) => this(name: name);

  @override
  RepeaterSessionInfo publicKey(String publicKey) => this(publicKey: publicKey);

  @override
  RepeaterSessionInfo saved(bool saved) => this(saved: saved);

  @override
  RepeaterSessionInfo session(RepeaterSession session) =>
      this(session: session);

  @override
  RepeaterSessionInfo type(RepeaterSessionInfoTypeEnum type) =>
      this(type: type);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RepeaterSessionInfo(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RepeaterSessionInfo(...).copyWith(id: 12, name: "My name")
  /// ````
  RepeaterSessionInfo call({
    Object? name = const $CopyWithPlaceholder(),
    Object? publicKey = const $CopyWithPlaceholder(),
    Object? saved = const $CopyWithPlaceholder(),
    Object? session = const $CopyWithPlaceholder(),
    Object? type = const $CopyWithPlaceholder(),
  }) {
    return RepeaterSessionInfo(
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
      publicKey: publicKey == const $CopyWithPlaceholder()
          ? _value.publicKey
          // ignore: cast_nullable_to_non_nullable
          : publicKey as String,
      saved: saved == const $CopyWithPlaceholder()
          ? _value.saved
          // ignore: cast_nullable_to_non_nullable
          : saved as bool,
      session: session == const $CopyWithPlaceholder()
          ? _value.session
          // ignore: cast_nullable_to_non_nullable
          : session as RepeaterSession,
      type: type == const $CopyWithPlaceholder()
          ? _value.type
          // ignore: cast_nullable_to_non_nullable
          : type as RepeaterSessionInfoTypeEnum,
    );
  }
}

extension $RepeaterSessionInfoCopyWith on RepeaterSessionInfo {
  /// Returns a callable class that can be used as follows: `instanceOfRepeaterSessionInfo.copyWith(...)` or like so:`instanceOfRepeaterSessionInfo.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RepeaterSessionInfoCWProxy get copyWith =>
      _$RepeaterSessionInfoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RepeaterSessionInfo _$RepeaterSessionInfoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('RepeaterSessionInfo', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['name', 'public_key', 'saved', 'session', 'type'],
      );
      final val = RepeaterSessionInfo(
        name: $checkedConvert('name', (v) => v as String),
        publicKey: $checkedConvert('public_key', (v) => v as String),
        saved: $checkedConvert('saved', (v) => v as bool),
        session: $checkedConvert(
          'session',
          (v) => RepeaterSession.fromJson(v as Map<String, dynamic>),
        ),
        type: $checkedConvert(
          'type',
          (v) => $enumDecode(
            _$RepeaterSessionInfoTypeEnumEnumMap,
            v,
            unknownValue: RepeaterSessionInfoTypeEnum.unknownDefaultOpenApi,
          ),
        ),
      );
      return val;
    }, fieldKeyMap: const {'publicKey': 'public_key'});

Map<String, dynamic> _$RepeaterSessionInfoToJson(
  RepeaterSessionInfo instance,
) => <String, dynamic>{
  'name': instance.name,
  'public_key': instance.publicKey,
  'saved': instance.saved,
  'session': instance.session.toJson(),
  'type': _$RepeaterSessionInfoTypeEnumEnumMap[instance.type]!,
};

const _$RepeaterSessionInfoTypeEnumEnumMap = {
  RepeaterSessionInfoTypeEnum.number2: 2,
  RepeaterSessionInfoTypeEnum.number3: 3,
  RepeaterSessionInfoTypeEnum.unknownDefaultOpenApi: 11184809,
};
