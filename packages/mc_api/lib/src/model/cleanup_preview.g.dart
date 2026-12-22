// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cleanup_preview.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CleanupPreviewCWProxy {
  CleanupPreview contacts(List<CleanupContact> contacts);

  CleanupPreview keptBack(CleanupKeptBack keptBack);

  CleanupPreview scope(String scope);

  CleanupPreview total(int total);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CleanupPreview(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CleanupPreview(...).copyWith(id: 12, name: "My name")
  /// ````
  CleanupPreview call({
    List<CleanupContact> contacts,
    CleanupKeptBack keptBack,
    String scope,
    int total,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCleanupPreview.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCleanupPreview.copyWith.fieldName(...)`
class _$CleanupPreviewCWProxyImpl implements _$CleanupPreviewCWProxy {
  const _$CleanupPreviewCWProxyImpl(this._value);

  final CleanupPreview _value;

  @override
  CleanupPreview contacts(List<CleanupContact> contacts) =>
      this(contacts: contacts);

  @override
  CleanupPreview keptBack(CleanupKeptBack keptBack) => this(keptBack: keptBack);

  @override
  CleanupPreview scope(String scope) => this(scope: scope);

  @override
  CleanupPreview total(int total) => this(total: total);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CleanupPreview(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CleanupPreview(...).copyWith(id: 12, name: "My name")
  /// ````
  CleanupPreview call({
    Object? contacts = const $CopyWithPlaceholder(),
    Object? keptBack = const $CopyWithPlaceholder(),
    Object? scope = const $CopyWithPlaceholder(),
    Object? total = const $CopyWithPlaceholder(),
  }) {
    return CleanupPreview(
      contacts: contacts == const $CopyWithPlaceholder()
          ? _value.contacts
          // ignore: cast_nullable_to_non_nullable
          : contacts as List<CleanupContact>,
      keptBack: keptBack == const $CopyWithPlaceholder()
          ? _value.keptBack
          // ignore: cast_nullable_to_non_nullable
          : keptBack as CleanupKeptBack,
      scope: scope == const $CopyWithPlaceholder()
          ? _value.scope
          // ignore: cast_nullable_to_non_nullable
          : scope as String,
      total: total == const $CopyWithPlaceholder()
          ? _value.total
          // ignore: cast_nullable_to_non_nullable
          : total as int,
    );
  }
}

extension $CleanupPreviewCopyWith on CleanupPreview {
  /// Returns a callable class that can be used as follows: `instanceOfCleanupPreview.copyWith(...)` or like so:`instanceOfCleanupPreview.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CleanupPreviewCWProxy get copyWith => _$CleanupPreviewCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CleanupPreview _$CleanupPreviewFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CleanupPreview', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['contacts', 'kept_back', 'scope', 'total'],
      );
      final val = CleanupPreview(
        contacts: $checkedConvert(
          'contacts',
          (v) => (v as List<dynamic>)
              .map((e) => CleanupContact.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        keptBack: $checkedConvert(
          'kept_back',
          (v) => CleanupKeptBack.fromJson(v as Map<String, dynamic>),
        ),
        scope: $checkedConvert('scope', (v) => v as String),
        total: $checkedConvert('total', (v) => (v as num).toInt()),
      );
      return val;
    }, fieldKeyMap: const {'keptBack': 'kept_back'});

Map<String, dynamic> _$CleanupPreviewToJson(CleanupPreview instance) =>
    <String, dynamic>{
      'contacts': instance.contacts.map((e) => e.toJson()).toList(),
      'kept_back': instance.keptBack.toJson(),
      'scope': instance.scope,
      'total': instance.total,
    };
