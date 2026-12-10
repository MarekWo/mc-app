// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'chat_settings_update.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ChatSettingsUpdateCWProxy {
  ChatSettingsUpdate pathPopupNoAutoclose(bool? pathPopupNoAutoclose);

  ChatSettingsUpdate pathPopupTimeoutSec(int? pathPopupTimeoutSec);

  ChatSettingsUpdate quoteMaxBytes(int? quoteMaxBytes);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ChatSettingsUpdate(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ChatSettingsUpdate(...).copyWith(id: 12, name: "My name")
  /// ````
  ChatSettingsUpdate call({
    bool? pathPopupNoAutoclose,
    int? pathPopupTimeoutSec,
    int? quoteMaxBytes,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfChatSettingsUpdate.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfChatSettingsUpdate.copyWith.fieldName(...)`
class _$ChatSettingsUpdateCWProxyImpl implements _$ChatSettingsUpdateCWProxy {
  const _$ChatSettingsUpdateCWProxyImpl(this._value);

  final ChatSettingsUpdate _value;

  @override
  ChatSettingsUpdate pathPopupNoAutoclose(bool? pathPopupNoAutoclose) =>
      this(pathPopupNoAutoclose: pathPopupNoAutoclose);

  @override
  ChatSettingsUpdate pathPopupTimeoutSec(int? pathPopupTimeoutSec) =>
      this(pathPopupTimeoutSec: pathPopupTimeoutSec);

  @override
  ChatSettingsUpdate quoteMaxBytes(int? quoteMaxBytes) =>
      this(quoteMaxBytes: quoteMaxBytes);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ChatSettingsUpdate(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ChatSettingsUpdate(...).copyWith(id: 12, name: "My name")
  /// ````
  ChatSettingsUpdate call({
    Object? pathPopupNoAutoclose = const $CopyWithPlaceholder(),
    Object? pathPopupTimeoutSec = const $CopyWithPlaceholder(),
    Object? quoteMaxBytes = const $CopyWithPlaceholder(),
  }) {
    return ChatSettingsUpdate(
      pathPopupNoAutoclose: pathPopupNoAutoclose == const $CopyWithPlaceholder()
          ? _value.pathPopupNoAutoclose
          // ignore: cast_nullable_to_non_nullable
          : pathPopupNoAutoclose as bool?,
      pathPopupTimeoutSec: pathPopupTimeoutSec == const $CopyWithPlaceholder()
          ? _value.pathPopupTimeoutSec
          // ignore: cast_nullable_to_non_nullable
          : pathPopupTimeoutSec as int?,
      quoteMaxBytes: quoteMaxBytes == const $CopyWithPlaceholder()
          ? _value.quoteMaxBytes
          // ignore: cast_nullable_to_non_nullable
          : quoteMaxBytes as int?,
    );
  }
}

extension $ChatSettingsUpdateCopyWith on ChatSettingsUpdate {
  /// Returns a callable class that can be used as follows: `instanceOfChatSettingsUpdate.copyWith(...)` or like so:`instanceOfChatSettingsUpdate.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ChatSettingsUpdateCWProxy get copyWith =>
      _$ChatSettingsUpdateCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ChatSettingsUpdate _$ChatSettingsUpdateFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'ChatSettingsUpdate',
      json,
      ($checkedConvert) {
        final val = ChatSettingsUpdate(
          pathPopupNoAutoclose: $checkedConvert(
            'path_popup_no_autoclose',
            (v) => v as bool?,
          ),
          pathPopupTimeoutSec: $checkedConvert(
            'path_popup_timeout_sec',
            (v) => (v as num?)?.toInt(),
          ),
          quoteMaxBytes: $checkedConvert(
            'quote_max_bytes',
            (v) => (v as num?)?.toInt(),
          ),
        );
        return val;
      },
      fieldKeyMap: const {
        'pathPopupNoAutoclose': 'path_popup_no_autoclose',
        'pathPopupTimeoutSec': 'path_popup_timeout_sec',
        'quoteMaxBytes': 'quote_max_bytes',
      },
    );

Map<String, dynamic> _$ChatSettingsUpdateToJson(ChatSettingsUpdate instance) =>
    <String, dynamic>{
      'path_popup_no_autoclose': ?instance.pathPopupNoAutoclose,
      'path_popup_timeout_sec': ?instance.pathPopupTimeoutSec,
      'quote_max_bytes': ?instance.quoteMaxBytes,
    };
