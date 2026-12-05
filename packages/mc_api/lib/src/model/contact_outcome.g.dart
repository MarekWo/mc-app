// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'contact_outcome.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ContactOutcomeCWProxy {
  ContactOutcome outcome(String outcome);

  ContactOutcome publicKey(String publicKey);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ContactOutcome(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ContactOutcome(...).copyWith(id: 12, name: "My name")
  /// ````
  ContactOutcome call({String outcome, String publicKey});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfContactOutcome.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfContactOutcome.copyWith.fieldName(...)`
class _$ContactOutcomeCWProxyImpl implements _$ContactOutcomeCWProxy {
  const _$ContactOutcomeCWProxyImpl(this._value);

  final ContactOutcome _value;

  @override
  ContactOutcome outcome(String outcome) => this(outcome: outcome);

  @override
  ContactOutcome publicKey(String publicKey) => this(publicKey: publicKey);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ContactOutcome(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ContactOutcome(...).copyWith(id: 12, name: "My name")
  /// ````
  ContactOutcome call({
    Object? outcome = const $CopyWithPlaceholder(),
    Object? publicKey = const $CopyWithPlaceholder(),
  }) {
    return ContactOutcome(
      outcome: outcome == const $CopyWithPlaceholder()
          ? _value.outcome
          // ignore: cast_nullable_to_non_nullable
          : outcome as String,
      publicKey: publicKey == const $CopyWithPlaceholder()
          ? _value.publicKey
          // ignore: cast_nullable_to_non_nullable
          : publicKey as String,
    );
  }
}

extension $ContactOutcomeCopyWith on ContactOutcome {
  /// Returns a callable class that can be used as follows: `instanceOfContactOutcome.copyWith(...)` or like so:`instanceOfContactOutcome.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ContactOutcomeCWProxy get copyWith => _$ContactOutcomeCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ContactOutcome _$ContactOutcomeFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ContactOutcome', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['outcome', 'public_key']);
      final val = ContactOutcome(
        outcome: $checkedConvert('outcome', (v) => v as String),
        publicKey: $checkedConvert('public_key', (v) => v as String),
      );
      return val;
    }, fieldKeyMap: const {'publicKey': 'public_key'});

Map<String, dynamic> _$ContactOutcomeToJson(ContactOutcome instance) =>
    <String, dynamic>{
      'outcome': instance.outcome,
      'public_key': instance.publicKey,
    };
