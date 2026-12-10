// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'repeater_session_list.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RepeaterSessionListCWProxy {
  RepeaterSessionList sessions(List<RepeaterSessionInfo> sessions);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RepeaterSessionList(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RepeaterSessionList(...).copyWith(id: 12, name: "My name")
  /// ````
  RepeaterSessionList call({List<RepeaterSessionInfo> sessions});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRepeaterSessionList.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRepeaterSessionList.copyWith.fieldName(...)`
class _$RepeaterSessionListCWProxyImpl implements _$RepeaterSessionListCWProxy {
  const _$RepeaterSessionListCWProxyImpl(this._value);

  final RepeaterSessionList _value;

  @override
  RepeaterSessionList sessions(List<RepeaterSessionInfo> sessions) =>
      this(sessions: sessions);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RepeaterSessionList(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RepeaterSessionList(...).copyWith(id: 12, name: "My name")
  /// ````
  RepeaterSessionList call({Object? sessions = const $CopyWithPlaceholder()}) {
    return RepeaterSessionList(
      sessions: sessions == const $CopyWithPlaceholder()
          ? _value.sessions
          // ignore: cast_nullable_to_non_nullable
          : sessions as List<RepeaterSessionInfo>,
    );
  }
}

extension $RepeaterSessionListCopyWith on RepeaterSessionList {
  /// Returns a callable class that can be used as follows: `instanceOfRepeaterSessionList.copyWith(...)` or like so:`instanceOfRepeaterSessionList.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RepeaterSessionListCWProxy get copyWith =>
      _$RepeaterSessionListCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RepeaterSessionList _$RepeaterSessionListFromJson(Map<String, dynamic> json) =>
    $checkedCreate('RepeaterSessionList', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['sessions']);
      final val = RepeaterSessionList(
        sessions: $checkedConvert(
          'sessions',
          (v) => (v as List<dynamic>)
              .map(
                (e) => RepeaterSessionInfo.fromJson(e as Map<String, dynamic>),
              )
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$RepeaterSessionListToJson(
  RepeaterSessionList instance,
) => <String, dynamic>{
  'sessions': instance.sessions.map((e) => e.toJson()).toList(),
};
