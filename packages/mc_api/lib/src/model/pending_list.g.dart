// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pending_list.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PendingListCWProxy {
  PendingList contacts(List<PendingContact> contacts);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PendingList(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PendingList(...).copyWith(id: 12, name: "My name")
  /// ````
  PendingList call({List<PendingContact> contacts});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfPendingList.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfPendingList.copyWith.fieldName(...)`
class _$PendingListCWProxyImpl implements _$PendingListCWProxy {
  const _$PendingListCWProxyImpl(this._value);

  final PendingList _value;

  @override
  PendingList contacts(List<PendingContact> contacts) =>
      this(contacts: contacts);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PendingList(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PendingList(...).copyWith(id: 12, name: "My name")
  /// ````
  PendingList call({Object? contacts = const $CopyWithPlaceholder()}) {
    return PendingList(
      contacts: contacts == const $CopyWithPlaceholder()
          ? _value.contacts
          // ignore: cast_nullable_to_non_nullable
          : contacts as List<PendingContact>,
    );
  }
}

extension $PendingListCopyWith on PendingList {
  /// Returns a callable class that can be used as follows: `instanceOfPendingList.copyWith(...)` or like so:`instanceOfPendingList.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PendingListCWProxy get copyWith => _$PendingListCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PendingList _$PendingListFromJson(Map<String, dynamic> json) =>
    $checkedCreate('PendingList', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['contacts']);
      final val = PendingList(
        contacts: $checkedConvert(
          'contacts',
          (v) => (v as List<dynamic>)
              .map((e) => PendingContact.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$PendingListToJson(PendingList instance) =>
    <String, dynamic>{
      'contacts': instance.contacts.map((e) => e.toJson()).toList(),
    };
