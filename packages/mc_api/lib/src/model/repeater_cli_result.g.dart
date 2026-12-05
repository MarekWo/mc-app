// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'repeater_cli_result.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RepeaterCliResultCWProxy {
  RepeaterCliResult elapsedMs(int elapsedMs);

  RepeaterCliResult reply(String reply);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RepeaterCliResult(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RepeaterCliResult(...).copyWith(id: 12, name: "My name")
  /// ````
  RepeaterCliResult call({int elapsedMs, String reply});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRepeaterCliResult.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRepeaterCliResult.copyWith.fieldName(...)`
class _$RepeaterCliResultCWProxyImpl implements _$RepeaterCliResultCWProxy {
  const _$RepeaterCliResultCWProxyImpl(this._value);

  final RepeaterCliResult _value;

  @override
  RepeaterCliResult elapsedMs(int elapsedMs) => this(elapsedMs: elapsedMs);

  @override
  RepeaterCliResult reply(String reply) => this(reply: reply);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RepeaterCliResult(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RepeaterCliResult(...).copyWith(id: 12, name: "My name")
  /// ````
  RepeaterCliResult call({
    Object? elapsedMs = const $CopyWithPlaceholder(),
    Object? reply = const $CopyWithPlaceholder(),
  }) {
    return RepeaterCliResult(
      elapsedMs: elapsedMs == const $CopyWithPlaceholder()
          ? _value.elapsedMs
          // ignore: cast_nullable_to_non_nullable
          : elapsedMs as int,
      reply: reply == const $CopyWithPlaceholder()
          ? _value.reply
          // ignore: cast_nullable_to_non_nullable
          : reply as String,
    );
  }
}

extension $RepeaterCliResultCopyWith on RepeaterCliResult {
  /// Returns a callable class that can be used as follows: `instanceOfRepeaterCliResult.copyWith(...)` or like so:`instanceOfRepeaterCliResult.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RepeaterCliResultCWProxy get copyWith =>
      _$RepeaterCliResultCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RepeaterCliResult _$RepeaterCliResultFromJson(Map<String, dynamic> json) =>
    $checkedCreate('RepeaterCliResult', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['elapsed_ms', 'reply']);
      final val = RepeaterCliResult(
        elapsedMs: $checkedConvert('elapsed_ms', (v) => (v as num).toInt()),
        reply: $checkedConvert('reply', (v) => v as String),
      );
      return val;
    }, fieldKeyMap: const {'elapsedMs': 'elapsed_ms'});

Map<String, dynamic> _$RepeaterCliResultToJson(RepeaterCliResult instance) =>
    <String, dynamic>{
      'elapsed_ms': instance.elapsedMs,
      'reply': instance.reply,
    };
