// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'observer_preset.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ObserverPresetCWProxy {
  ObserverPreset approvalContact(String? approvalContact);

  ObserverPreset auth(String auth);

  ObserverPreset host(String host);

  ObserverPreset id(String id);

  ObserverPreset label(String label);

  ObserverPreset port(int? port);

  ObserverPreset requiresIata(bool requiresIata);

  ObserverPreset url(String? url);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ObserverPreset(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ObserverPreset(...).copyWith(id: 12, name: "My name")
  /// ````
  ObserverPreset call({
    String? approvalContact,
    String auth,
    String host,
    String id,
    String label,
    int? port,
    bool requiresIata,
    String? url,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfObserverPreset.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfObserverPreset.copyWith.fieldName(...)`
class _$ObserverPresetCWProxyImpl implements _$ObserverPresetCWProxy {
  const _$ObserverPresetCWProxyImpl(this._value);

  final ObserverPreset _value;

  @override
  ObserverPreset approvalContact(String? approvalContact) =>
      this(approvalContact: approvalContact);

  @override
  ObserverPreset auth(String auth) => this(auth: auth);

  @override
  ObserverPreset host(String host) => this(host: host);

  @override
  ObserverPreset id(String id) => this(id: id);

  @override
  ObserverPreset label(String label) => this(label: label);

  @override
  ObserverPreset port(int? port) => this(port: port);

  @override
  ObserverPreset requiresIata(bool requiresIata) =>
      this(requiresIata: requiresIata);

  @override
  ObserverPreset url(String? url) => this(url: url);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ObserverPreset(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ObserverPreset(...).copyWith(id: 12, name: "My name")
  /// ````
  ObserverPreset call({
    Object? approvalContact = const $CopyWithPlaceholder(),
    Object? auth = const $CopyWithPlaceholder(),
    Object? host = const $CopyWithPlaceholder(),
    Object? id = const $CopyWithPlaceholder(),
    Object? label = const $CopyWithPlaceholder(),
    Object? port = const $CopyWithPlaceholder(),
    Object? requiresIata = const $CopyWithPlaceholder(),
    Object? url = const $CopyWithPlaceholder(),
  }) {
    return ObserverPreset(
      approvalContact: approvalContact == const $CopyWithPlaceholder()
          ? _value.approvalContact
          // ignore: cast_nullable_to_non_nullable
          : approvalContact as String?,
      auth: auth == const $CopyWithPlaceholder()
          ? _value.auth
          // ignore: cast_nullable_to_non_nullable
          : auth as String,
      host: host == const $CopyWithPlaceholder()
          ? _value.host
          // ignore: cast_nullable_to_non_nullable
          : host as String,
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      label: label == const $CopyWithPlaceholder()
          ? _value.label
          // ignore: cast_nullable_to_non_nullable
          : label as String,
      port: port == const $CopyWithPlaceholder()
          ? _value.port
          // ignore: cast_nullable_to_non_nullable
          : port as int?,
      requiresIata: requiresIata == const $CopyWithPlaceholder()
          ? _value.requiresIata
          // ignore: cast_nullable_to_non_nullable
          : requiresIata as bool,
      url: url == const $CopyWithPlaceholder()
          ? _value.url
          // ignore: cast_nullable_to_non_nullable
          : url as String?,
    );
  }
}

extension $ObserverPresetCopyWith on ObserverPreset {
  /// Returns a callable class that can be used as follows: `instanceOfObserverPreset.copyWith(...)` or like so:`instanceOfObserverPreset.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ObserverPresetCWProxy get copyWith => _$ObserverPresetCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ObserverPreset _$ObserverPresetFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'ObserverPreset',
      json,
      ($checkedConvert) {
        $checkKeys(
          json,
          requiredKeys: const [
            'auth',
            'host',
            'id',
            'label',
            'port',
            'requires_iata',
            'url',
          ],
        );
        final val = ObserverPreset(
          approvalContact: $checkedConvert(
            'approval_contact',
            (v) => v as String?,
          ),
          auth: $checkedConvert('auth', (v) => v as String),
          host: $checkedConvert('host', (v) => v as String),
          id: $checkedConvert('id', (v) => v as String),
          label: $checkedConvert('label', (v) => v as String),
          port: $checkedConvert('port', (v) => (v as num?)?.toInt()),
          requiresIata: $checkedConvert('requires_iata', (v) => v as bool),
          url: $checkedConvert('url', (v) => v as String?),
        );
        return val;
      },
      fieldKeyMap: const {
        'approvalContact': 'approval_contact',
        'requiresIata': 'requires_iata',
      },
    );

Map<String, dynamic> _$ObserverPresetToJson(ObserverPreset instance) =>
    <String, dynamic>{
      'approval_contact': ?instance.approvalContact,
      'auth': instance.auth,
      'host': instance.host,
      'id': instance.id,
      'label': instance.label,
      'port': instance.port,
      'requires_iata': instance.requiresIata,
      'url': instance.url,
    };
