// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'radio_limits.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RadioLimitsCWProxy {
  RadioLimits channelTextMax(int? channelTextMax);

  RadioLimits channelsMax(int? channelsMax);

  RadioLimits channelsUsed(int? channelsUsed);

  RadioLimits contactsMax(int? contactsMax);

  RadioLimits contactsUsed(int? contactsUsed);

  RadioLimits dmTextMax(int? dmTextMax);

  RadioLimits textMaxBytes(int? textMaxBytes);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RadioLimits(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RadioLimits(...).copyWith(id: 12, name: "My name")
  /// ````
  RadioLimits call({
    int? channelTextMax,
    int? channelsMax,
    int? channelsUsed,
    int? contactsMax,
    int? contactsUsed,
    int? dmTextMax,
    int? textMaxBytes,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRadioLimits.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRadioLimits.copyWith.fieldName(...)`
class _$RadioLimitsCWProxyImpl implements _$RadioLimitsCWProxy {
  const _$RadioLimitsCWProxyImpl(this._value);

  final RadioLimits _value;

  @override
  RadioLimits channelTextMax(int? channelTextMax) =>
      this(channelTextMax: channelTextMax);

  @override
  RadioLimits channelsMax(int? channelsMax) => this(channelsMax: channelsMax);

  @override
  RadioLimits channelsUsed(int? channelsUsed) =>
      this(channelsUsed: channelsUsed);

  @override
  RadioLimits contactsMax(int? contactsMax) => this(contactsMax: contactsMax);

  @override
  RadioLimits contactsUsed(int? contactsUsed) =>
      this(contactsUsed: contactsUsed);

  @override
  RadioLimits dmTextMax(int? dmTextMax) => this(dmTextMax: dmTextMax);

  @override
  RadioLimits textMaxBytes(int? textMaxBytes) =>
      this(textMaxBytes: textMaxBytes);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RadioLimits(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RadioLimits(...).copyWith(id: 12, name: "My name")
  /// ````
  RadioLimits call({
    Object? channelTextMax = const $CopyWithPlaceholder(),
    Object? channelsMax = const $CopyWithPlaceholder(),
    Object? channelsUsed = const $CopyWithPlaceholder(),
    Object? contactsMax = const $CopyWithPlaceholder(),
    Object? contactsUsed = const $CopyWithPlaceholder(),
    Object? dmTextMax = const $CopyWithPlaceholder(),
    Object? textMaxBytes = const $CopyWithPlaceholder(),
  }) {
    return RadioLimits(
      channelTextMax: channelTextMax == const $CopyWithPlaceholder()
          ? _value.channelTextMax
          // ignore: cast_nullable_to_non_nullable
          : channelTextMax as int?,
      channelsMax: channelsMax == const $CopyWithPlaceholder()
          ? _value.channelsMax
          // ignore: cast_nullable_to_non_nullable
          : channelsMax as int?,
      channelsUsed: channelsUsed == const $CopyWithPlaceholder()
          ? _value.channelsUsed
          // ignore: cast_nullable_to_non_nullable
          : channelsUsed as int?,
      contactsMax: contactsMax == const $CopyWithPlaceholder()
          ? _value.contactsMax
          // ignore: cast_nullable_to_non_nullable
          : contactsMax as int?,
      contactsUsed: contactsUsed == const $CopyWithPlaceholder()
          ? _value.contactsUsed
          // ignore: cast_nullable_to_non_nullable
          : contactsUsed as int?,
      dmTextMax: dmTextMax == const $CopyWithPlaceholder()
          ? _value.dmTextMax
          // ignore: cast_nullable_to_non_nullable
          : dmTextMax as int?,
      textMaxBytes: textMaxBytes == const $CopyWithPlaceholder()
          ? _value.textMaxBytes
          // ignore: cast_nullable_to_non_nullable
          : textMaxBytes as int?,
    );
  }
}

extension $RadioLimitsCopyWith on RadioLimits {
  /// Returns a callable class that can be used as follows: `instanceOfRadioLimits.copyWith(...)` or like so:`instanceOfRadioLimits.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RadioLimitsCWProxy get copyWith => _$RadioLimitsCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RadioLimits _$RadioLimitsFromJson(Map<String, dynamic> json) => $checkedCreate(
  'RadioLimits',
  json,
  ($checkedConvert) {
    $checkKeys(
      json,
      requiredKeys: const [
        'channel_text_max',
        'channels_max',
        'channels_used',
        'contacts_max',
        'contacts_used',
        'dm_text_max',
        'text_max_bytes',
      ],
    );
    final val = RadioLimits(
      channelTextMax: $checkedConvert(
        'channel_text_max',
        (v) => (v as num?)?.toInt(),
      ),
      channelsMax: $checkedConvert('channels_max', (v) => (v as num?)?.toInt()),
      channelsUsed: $checkedConvert(
        'channels_used',
        (v) => (v as num?)?.toInt(),
      ),
      contactsMax: $checkedConvert('contacts_max', (v) => (v as num?)?.toInt()),
      contactsUsed: $checkedConvert(
        'contacts_used',
        (v) => (v as num?)?.toInt(),
      ),
      dmTextMax: $checkedConvert('dm_text_max', (v) => (v as num?)?.toInt()),
      textMaxBytes: $checkedConvert(
        'text_max_bytes',
        (v) => (v as num?)?.toInt(),
      ),
    );
    return val;
  },
  fieldKeyMap: const {
    'channelTextMax': 'channel_text_max',
    'channelsMax': 'channels_max',
    'channelsUsed': 'channels_used',
    'contactsMax': 'contacts_max',
    'contactsUsed': 'contacts_used',
    'dmTextMax': 'dm_text_max',
    'textMaxBytes': 'text_max_bytes',
  },
);

Map<String, dynamic> _$RadioLimitsToJson(RadioLimits instance) =>
    <String, dynamic>{
      'channel_text_max': instance.channelTextMax,
      'channels_max': instance.channelsMax,
      'channels_used': instance.channelsUsed,
      'contacts_max': instance.contactsMax,
      'contacts_used': instance.contactsUsed,
      'dm_text_max': instance.dmTextMax,
      'text_max_bytes': instance.textMaxBytes,
    };
