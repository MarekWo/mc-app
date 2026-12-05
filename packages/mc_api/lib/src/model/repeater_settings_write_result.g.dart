// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'repeater_settings_write_result.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RepeaterSettingsWriteResultCWProxy {
  RepeaterSettingsWriteResult fields(
    Map<String, RepeaterSettingWritten> fields,
  );

  RepeaterSettingsWriteResult roomPassword(
    RepeaterSettingsWriteResultRoomPasswordEnum? roomPassword,
  );

  RepeaterSettingsWriteResult savedPassword(
    RepeaterSettingsWriteResultSavedPasswordEnum? savedPassword,
  );

  RepeaterSettingsWriteResult warning(
    RepeaterSettingsWriteResultWarningEnum? warning,
  );

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RepeaterSettingsWriteResult(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RepeaterSettingsWriteResult(...).copyWith(id: 12, name: "My name")
  /// ````
  RepeaterSettingsWriteResult call({
    Map<String, RepeaterSettingWritten> fields,
    RepeaterSettingsWriteResultRoomPasswordEnum? roomPassword,
    RepeaterSettingsWriteResultSavedPasswordEnum? savedPassword,
    RepeaterSettingsWriteResultWarningEnum? warning,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRepeaterSettingsWriteResult.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRepeaterSettingsWriteResult.copyWith.fieldName(...)`
class _$RepeaterSettingsWriteResultCWProxyImpl
    implements _$RepeaterSettingsWriteResultCWProxy {
  const _$RepeaterSettingsWriteResultCWProxyImpl(this._value);

  final RepeaterSettingsWriteResult _value;

  @override
  RepeaterSettingsWriteResult fields(
    Map<String, RepeaterSettingWritten> fields,
  ) => this(fields: fields);

  @override
  RepeaterSettingsWriteResult roomPassword(
    RepeaterSettingsWriteResultRoomPasswordEnum? roomPassword,
  ) => this(roomPassword: roomPassword);

  @override
  RepeaterSettingsWriteResult savedPassword(
    RepeaterSettingsWriteResultSavedPasswordEnum? savedPassword,
  ) => this(savedPassword: savedPassword);

  @override
  RepeaterSettingsWriteResult warning(
    RepeaterSettingsWriteResultWarningEnum? warning,
  ) => this(warning: warning);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RepeaterSettingsWriteResult(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RepeaterSettingsWriteResult(...).copyWith(id: 12, name: "My name")
  /// ````
  RepeaterSettingsWriteResult call({
    Object? fields = const $CopyWithPlaceholder(),
    Object? roomPassword = const $CopyWithPlaceholder(),
    Object? savedPassword = const $CopyWithPlaceholder(),
    Object? warning = const $CopyWithPlaceholder(),
  }) {
    return RepeaterSettingsWriteResult(
      fields: fields == const $CopyWithPlaceholder()
          ? _value.fields
          // ignore: cast_nullable_to_non_nullable
          : fields as Map<String, RepeaterSettingWritten>,
      roomPassword: roomPassword == const $CopyWithPlaceholder()
          ? _value.roomPassword
          // ignore: cast_nullable_to_non_nullable
          : roomPassword as RepeaterSettingsWriteResultRoomPasswordEnum?,
      savedPassword: savedPassword == const $CopyWithPlaceholder()
          ? _value.savedPassword
          // ignore: cast_nullable_to_non_nullable
          : savedPassword as RepeaterSettingsWriteResultSavedPasswordEnum?,
      warning: warning == const $CopyWithPlaceholder()
          ? _value.warning
          // ignore: cast_nullable_to_non_nullable
          : warning as RepeaterSettingsWriteResultWarningEnum?,
    );
  }
}

extension $RepeaterSettingsWriteResultCopyWith on RepeaterSettingsWriteResult {
  /// Returns a callable class that can be used as follows: `instanceOfRepeaterSettingsWriteResult.copyWith(...)` or like so:`instanceOfRepeaterSettingsWriteResult.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RepeaterSettingsWriteResultCWProxy get copyWith =>
      _$RepeaterSettingsWriteResultCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RepeaterSettingsWriteResult _$RepeaterSettingsWriteResultFromJson(
  Map<String, dynamic> json,
) => $checkedCreate(
  'RepeaterSettingsWriteResult',
  json,
  ($checkedConvert) {
    $checkKeys(
      json,
      requiredKeys: const [
        'fields',
        'room_password',
        'saved_password',
        'warning',
      ],
    );
    final val = RepeaterSettingsWriteResult(
      fields: $checkedConvert(
        'fields',
        (v) => (v as Map<String, dynamic>).map(
          (k, e) => MapEntry(
            k,
            RepeaterSettingWritten.fromJson(e as Map<String, dynamic>),
          ),
        ),
      ),
      roomPassword: $checkedConvert(
        'room_password',
        (v) => $enumDecodeNullable(
          _$RepeaterSettingsWriteResultRoomPasswordEnumEnumMap,
          v,
          unknownValue:
              RepeaterSettingsWriteResultRoomPasswordEnum.unknownDefaultOpenApi,
        ),
      ),
      savedPassword: $checkedConvert(
        'saved_password',
        (v) => $enumDecodeNullable(
          _$RepeaterSettingsWriteResultSavedPasswordEnumEnumMap,
          v,
          unknownValue: RepeaterSettingsWriteResultSavedPasswordEnum
              .unknownDefaultOpenApi,
        ),
      ),
      warning: $checkedConvert(
        'warning',
        (v) => $enumDecodeNullable(
          _$RepeaterSettingsWriteResultWarningEnumEnumMap,
          v,
          unknownValue:
              RepeaterSettingsWriteResultWarningEnum.unknownDefaultOpenApi,
        ),
      ),
    );
    return val;
  },
  fieldKeyMap: const {
    'roomPassword': 'room_password',
    'savedPassword': 'saved_password',
  },
);

Map<String, dynamic> _$RepeaterSettingsWriteResultToJson(
  RepeaterSettingsWriteResult instance,
) => <String, dynamic>{
  'fields': instance.fields.map((k, e) => MapEntry(k, e.toJson())),
  'room_password':
      _$RepeaterSettingsWriteResultRoomPasswordEnumEnumMap[instance
          .roomPassword],
  'saved_password':
      _$RepeaterSettingsWriteResultSavedPasswordEnumEnumMap[instance
          .savedPassword],
  'warning': _$RepeaterSettingsWriteResultWarningEnumEnumMap[instance.warning],
};

const _$RepeaterSettingsWriteResultRoomPasswordEnumEnumMap = {
  RepeaterSettingsWriteResultRoomPasswordEnum.updated: 'updated',
  RepeaterSettingsWriteResultRoomPasswordEnum.notStored: 'not_stored',
  RepeaterSettingsWriteResultRoomPasswordEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};

const _$RepeaterSettingsWriteResultSavedPasswordEnumEnumMap = {
  RepeaterSettingsWriteResultSavedPasswordEnum.updated: 'updated',
  RepeaterSettingsWriteResultSavedPasswordEnum.notStored: 'not_stored',
  RepeaterSettingsWriteResultSavedPasswordEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};

const _$RepeaterSettingsWriteResultWarningEnumEnumMap = {
  RepeaterSettingsWriteResultWarningEnum.autoLoginOff: 'auto_login_off',
  RepeaterSettingsWriteResultWarningEnum.autoLoginLeftOn: 'auto_login_left_on',
  RepeaterSettingsWriteResultWarningEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
