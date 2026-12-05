// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pairing_code_issued.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PairingCodeIssuedCWProxy {
  PairingCodeIssued code(String code);

  PairingCodeIssued deviceName(String? deviceName);

  PairingCodeIssued expiresAt(int expiresAt);

  PairingCodeIssued qrPayload(String qrPayload);

  PairingCodeIssued qrPng(String qrPng);

  PairingCodeIssued role(PairingCodeIssuedRoleEnum role);

  PairingCodeIssued serverUrl(String serverUrl);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PairingCodeIssued(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PairingCodeIssued(...).copyWith(id: 12, name: "My name")
  /// ````
  PairingCodeIssued call({
    String code,
    String? deviceName,
    int expiresAt,
    String qrPayload,
    String qrPng,
    PairingCodeIssuedRoleEnum role,
    String serverUrl,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfPairingCodeIssued.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfPairingCodeIssued.copyWith.fieldName(...)`
class _$PairingCodeIssuedCWProxyImpl implements _$PairingCodeIssuedCWProxy {
  const _$PairingCodeIssuedCWProxyImpl(this._value);

  final PairingCodeIssued _value;

  @override
  PairingCodeIssued code(String code) => this(code: code);

  @override
  PairingCodeIssued deviceName(String? deviceName) =>
      this(deviceName: deviceName);

  @override
  PairingCodeIssued expiresAt(int expiresAt) => this(expiresAt: expiresAt);

  @override
  PairingCodeIssued qrPayload(String qrPayload) => this(qrPayload: qrPayload);

  @override
  PairingCodeIssued qrPng(String qrPng) => this(qrPng: qrPng);

  @override
  PairingCodeIssued role(PairingCodeIssuedRoleEnum role) => this(role: role);

  @override
  PairingCodeIssued serverUrl(String serverUrl) => this(serverUrl: serverUrl);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PairingCodeIssued(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PairingCodeIssued(...).copyWith(id: 12, name: "My name")
  /// ````
  PairingCodeIssued call({
    Object? code = const $CopyWithPlaceholder(),
    Object? deviceName = const $CopyWithPlaceholder(),
    Object? expiresAt = const $CopyWithPlaceholder(),
    Object? qrPayload = const $CopyWithPlaceholder(),
    Object? qrPng = const $CopyWithPlaceholder(),
    Object? role = const $CopyWithPlaceholder(),
    Object? serverUrl = const $CopyWithPlaceholder(),
  }) {
    return PairingCodeIssued(
      code: code == const $CopyWithPlaceholder()
          ? _value.code
          // ignore: cast_nullable_to_non_nullable
          : code as String,
      deviceName: deviceName == const $CopyWithPlaceholder()
          ? _value.deviceName
          // ignore: cast_nullable_to_non_nullable
          : deviceName as String?,
      expiresAt: expiresAt == const $CopyWithPlaceholder()
          ? _value.expiresAt
          // ignore: cast_nullable_to_non_nullable
          : expiresAt as int,
      qrPayload: qrPayload == const $CopyWithPlaceholder()
          ? _value.qrPayload
          // ignore: cast_nullable_to_non_nullable
          : qrPayload as String,
      qrPng: qrPng == const $CopyWithPlaceholder()
          ? _value.qrPng
          // ignore: cast_nullable_to_non_nullable
          : qrPng as String,
      role: role == const $CopyWithPlaceholder()
          ? _value.role
          // ignore: cast_nullable_to_non_nullable
          : role as PairingCodeIssuedRoleEnum,
      serverUrl: serverUrl == const $CopyWithPlaceholder()
          ? _value.serverUrl
          // ignore: cast_nullable_to_non_nullable
          : serverUrl as String,
    );
  }
}

extension $PairingCodeIssuedCopyWith on PairingCodeIssued {
  /// Returns a callable class that can be used as follows: `instanceOfPairingCodeIssued.copyWith(...)` or like so:`instanceOfPairingCodeIssued.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PairingCodeIssuedCWProxy get copyWith =>
      _$PairingCodeIssuedCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PairingCodeIssued _$PairingCodeIssuedFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'PairingCodeIssued',
      json,
      ($checkedConvert) {
        $checkKeys(
          json,
          requiredKeys: const [
            'code',
            'device_name',
            'expires_at',
            'qr_payload',
            'qr_png',
            'role',
            'server_url',
          ],
        );
        final val = PairingCodeIssued(
          code: $checkedConvert('code', (v) => v as String),
          deviceName: $checkedConvert('device_name', (v) => v as String?),
          expiresAt: $checkedConvert('expires_at', (v) => (v as num).toInt()),
          qrPayload: $checkedConvert('qr_payload', (v) => v as String),
          qrPng: $checkedConvert('qr_png', (v) => v as String),
          role: $checkedConvert(
            'role',
            (v) => $enumDecode(
              _$PairingCodeIssuedRoleEnumEnumMap,
              v,
              unknownValue: PairingCodeIssuedRoleEnum.unknownDefaultOpenApi,
            ),
          ),
          serverUrl: $checkedConvert('server_url', (v) => v as String),
        );
        return val;
      },
      fieldKeyMap: const {
        'deviceName': 'device_name',
        'expiresAt': 'expires_at',
        'qrPayload': 'qr_payload',
        'qrPng': 'qr_png',
        'serverUrl': 'server_url',
      },
    );

Map<String, dynamic> _$PairingCodeIssuedToJson(PairingCodeIssued instance) =>
    <String, dynamic>{
      'code': instance.code,
      'device_name': instance.deviceName,
      'expires_at': instance.expiresAt,
      'qr_payload': instance.qrPayload,
      'qr_png': instance.qrPng,
      'role': _$PairingCodeIssuedRoleEnumEnumMap[instance.role]!,
      'server_url': instance.serverUrl,
    };

const _$PairingCodeIssuedRoleEnumEnumMap = {
  PairingCodeIssuedRoleEnum.owner: 'owner',
  PairingCodeIssuedRoleEnum.viewer: 'viewer',
  PairingCodeIssuedRoleEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
