// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'message_envelope.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MessageEnvelopeCWProxy {
  MessageEnvelope message(Message message);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MessageEnvelope(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MessageEnvelope(...).copyWith(id: 12, name: "My name")
  /// ````
  MessageEnvelope call({Message message});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfMessageEnvelope.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfMessageEnvelope.copyWith.fieldName(...)`
class _$MessageEnvelopeCWProxyImpl implements _$MessageEnvelopeCWProxy {
  const _$MessageEnvelopeCWProxyImpl(this._value);

  final MessageEnvelope _value;

  @override
  MessageEnvelope message(Message message) => this(message: message);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MessageEnvelope(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MessageEnvelope(...).copyWith(id: 12, name: "My name")
  /// ````
  MessageEnvelope call({Object? message = const $CopyWithPlaceholder()}) {
    return MessageEnvelope(
      message: message == const $CopyWithPlaceholder()
          ? _value.message
          // ignore: cast_nullable_to_non_nullable
          : message as Message,
    );
  }
}

extension $MessageEnvelopeCopyWith on MessageEnvelope {
  /// Returns a callable class that can be used as follows: `instanceOfMessageEnvelope.copyWith(...)` or like so:`instanceOfMessageEnvelope.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MessageEnvelopeCWProxy get copyWith => _$MessageEnvelopeCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MessageEnvelope _$MessageEnvelopeFromJson(Map<String, dynamic> json) =>
    $checkedCreate('MessageEnvelope', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['message']);
      final val = MessageEnvelope(
        message: $checkedConvert(
          'message',
          (v) => Message.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$MessageEnvelopeToJson(MessageEnvelope instance) =>
    <String, dynamic>{'message': instance.message.toJson()};
