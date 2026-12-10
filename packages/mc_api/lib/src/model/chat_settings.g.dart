// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'chat_settings.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ChatSettingsCWProxy {
  ChatSettings pathPopupNoAutoclose(bool pathPopupNoAutoclose);

  ChatSettings pathPopupTimeoutSec(int pathPopupTimeoutSec);

  ChatSettings quoteMaxBytes(int quoteMaxBytes);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ChatSettings(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ChatSettings(...).copyWith(id: 12, name: "My name")
  /// ````
  ChatSettings call({
    bool pathPopupNoAutoclose,
    int pathPopupTimeoutSec,
    int quoteMaxBytes,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfChatSettings.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfChatSettings.copyWith.fieldName(...)`
class _$ChatSettingsCWProxyImpl implements _$ChatSettingsCWProxy {
  const _$ChatSettingsCWProxyImpl(this._value);

  final ChatSettings _value;

  @override
  ChatSettings pathPopupNoAutoclose(bool pathPopupNoAutoclose) =>
      this(pathPopupNoAutoclose: pathPopupNoAutoclose);

  @override
  ChatSettings pathPopupTimeoutSec(int pathPopupTimeoutSec) =>
      this(pathPopupTimeoutSec: pathPopupTimeoutSec);

  @override
  ChatSettings quoteMaxBytes(int quoteMaxBytes) =>
      this(quoteMaxBytes: quoteMaxBytes);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ChatSettings(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ChatSettings(...).copyWith(id: 12, name: "My name")
  /// ````
  ChatSettings call({
    Object? pathPopupNoAutoclose = const $CopyWithPlaceholder(),
    Object? pathPopupTimeoutSec = const $CopyWithPlaceholder(),
    Object? quoteMaxBytes = const $CopyWithPlaceholder(),
  }) {
    return ChatSettings(
      pathPopupNoAutoclose: pathPopupNoAutoclose == const $CopyWithPlaceholder()
          ? _value.pathPopupNoAutoclose
          // ignore: cast_nullable_to_non_nullable
          : pathPopupNoAutoclose as bool,
      pathPopupTimeoutSec: pathPopupTimeoutSec == const $CopyWithPlaceholder()
          ? _value.pathPopupTimeoutSec
          // ignore: cast_nullable_to_non_nullable
          : pathPopupTimeoutSec as int,
      quoteMaxBytes: quoteMaxBytes == const $CopyWithPlaceholder()
          ? _value.quoteMaxBytes
          // ignore: cast_nullable_to_non_nullable
          : quoteMaxBytes as int,
    );
  }
}

extension $ChatSettingsCopyWith on ChatSettings {
  /// Returns a callable class that can be used as follows: `instanceOfChatSettings.copyWith(...)` or like so:`instanceOfChatSettings.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ChatSettingsCWProxy get copyWith => _$ChatSettingsCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ChatSettings _$ChatSettingsFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'ChatSettings',
      json,
      ($checkedConvert) {
        $checkKeys(
          json,
          requiredKeys: const [
            'path_popup_no_autoclose',
            'path_popup_timeout_sec',
            'quote_max_bytes',
          ],
        );
        final val = ChatSettings(
          pathPopupNoAutoclose: $checkedConvert(
            'path_popup_no_autoclose',
            (v) => v as bool,
          ),
          pathPopupTimeoutSec: $checkedConvert(
            'path_popup_timeout_sec',
            (v) => (v as num).toInt(),
          ),
          quoteMaxBytes: $checkedConvert(
            'quote_max_bytes',
            (v) => (v as num).toInt(),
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

Map<String, dynamic> _$ChatSettingsToJson(ChatSettings instance) =>
    <String, dynamic>{
      'path_popup_no_autoclose': instance.pathPopupNoAutoclose,
      'path_popup_timeout_sec': instance.pathPopupTimeoutSec,
      'quote_max_bytes': instance.quoteMaxBytes,
    };
