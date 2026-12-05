// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'message_page.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MessagePageCWProxy {
  MessagePage hasMore(bool hasMore);

  MessagePage hasOlder(bool hasOlder);

  MessagePage messages(List<Message> messages);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MessagePage(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MessagePage(...).copyWith(id: 12, name: "My name")
  /// ````
  MessagePage call({bool hasMore, bool hasOlder, List<Message> messages});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfMessagePage.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfMessagePage.copyWith.fieldName(...)`
class _$MessagePageCWProxyImpl implements _$MessagePageCWProxy {
  const _$MessagePageCWProxyImpl(this._value);

  final MessagePage _value;

  @override
  MessagePage hasMore(bool hasMore) => this(hasMore: hasMore);

  @override
  MessagePage hasOlder(bool hasOlder) => this(hasOlder: hasOlder);

  @override
  MessagePage messages(List<Message> messages) => this(messages: messages);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MessagePage(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MessagePage(...).copyWith(id: 12, name: "My name")
  /// ````
  MessagePage call({
    Object? hasMore = const $CopyWithPlaceholder(),
    Object? hasOlder = const $CopyWithPlaceholder(),
    Object? messages = const $CopyWithPlaceholder(),
  }) {
    return MessagePage(
      hasMore: hasMore == const $CopyWithPlaceholder()
          ? _value.hasMore
          // ignore: cast_nullable_to_non_nullable
          : hasMore as bool,
      hasOlder: hasOlder == const $CopyWithPlaceholder()
          ? _value.hasOlder
          // ignore: cast_nullable_to_non_nullable
          : hasOlder as bool,
      messages: messages == const $CopyWithPlaceholder()
          ? _value.messages
          // ignore: cast_nullable_to_non_nullable
          : messages as List<Message>,
    );
  }
}

extension $MessagePageCopyWith on MessagePage {
  /// Returns a callable class that can be used as follows: `instanceOfMessagePage.copyWith(...)` or like so:`instanceOfMessagePage.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MessagePageCWProxy get copyWith => _$MessagePageCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MessagePage _$MessagePageFromJson(Map<String, dynamic> json) => $checkedCreate(
  'MessagePage',
  json,
  ($checkedConvert) {
    $checkKeys(json, requiredKeys: const ['has_more', 'has_older', 'messages']);
    final val = MessagePage(
      hasMore: $checkedConvert('has_more', (v) => v as bool),
      hasOlder: $checkedConvert('has_older', (v) => v as bool),
      messages: $checkedConvert(
        'messages',
        (v) => (v as List<dynamic>)
            .map((e) => Message.fromJson(e as Map<String, dynamic>))
            .toList(),
      ),
    );
    return val;
  },
  fieldKeyMap: const {'hasMore': 'has_more', 'hasOlder': 'has_older'},
);

Map<String, dynamic> _$MessagePageToJson(MessagePage instance) =>
    <String, dynamic>{
      'has_more': instance.hasMore,
      'has_older': instance.hasOlder,
      'messages': instance.messages.map((e) => e.toJson()).toList(),
    };
