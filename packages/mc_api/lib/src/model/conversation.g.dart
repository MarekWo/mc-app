// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'conversation.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ConversationCWProxy {
  Conversation attentionCount(int attentionCount);

  Conversation channel(String? channel);

  Conversation contact(String? contact);

  Conversation contactPrefix(String? contactPrefix);

  Conversation favorite(bool favorite);

  Conversation id(String id);

  Conversation kind(ConversationKindEnum kind);

  Conversation lastMessage(Message? lastMessage);

  Conversation muted(bool muted);

  Conversation name(String name);

  Conversation notifyProfile(String? notifyProfile);

  Conversation readTs(int readTs);

  Conversation room(ConversationRoom? room);

  Conversation unreadCount(int unreadCount);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Conversation(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Conversation(...).copyWith(id: 12, name: "My name")
  /// ````
  Conversation call({
    int attentionCount,
    String? channel,
    String? contact,
    String? contactPrefix,
    bool favorite,
    String id,
    ConversationKindEnum kind,
    Message? lastMessage,
    bool muted,
    String name,
    String? notifyProfile,
    int readTs,
    ConversationRoom? room,
    int unreadCount,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfConversation.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfConversation.copyWith.fieldName(...)`
class _$ConversationCWProxyImpl implements _$ConversationCWProxy {
  const _$ConversationCWProxyImpl(this._value);

  final Conversation _value;

  @override
  Conversation attentionCount(int attentionCount) =>
      this(attentionCount: attentionCount);

  @override
  Conversation channel(String? channel) => this(channel: channel);

  @override
  Conversation contact(String? contact) => this(contact: contact);

  @override
  Conversation contactPrefix(String? contactPrefix) =>
      this(contactPrefix: contactPrefix);

  @override
  Conversation favorite(bool favorite) => this(favorite: favorite);

  @override
  Conversation id(String id) => this(id: id);

  @override
  Conversation kind(ConversationKindEnum kind) => this(kind: kind);

  @override
  Conversation lastMessage(Message? lastMessage) =>
      this(lastMessage: lastMessage);

  @override
  Conversation muted(bool muted) => this(muted: muted);

  @override
  Conversation name(String name) => this(name: name);

  @override
  Conversation notifyProfile(String? notifyProfile) =>
      this(notifyProfile: notifyProfile);

  @override
  Conversation readTs(int readTs) => this(readTs: readTs);

  @override
  Conversation room(ConversationRoom? room) => this(room: room);

  @override
  Conversation unreadCount(int unreadCount) => this(unreadCount: unreadCount);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Conversation(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Conversation(...).copyWith(id: 12, name: "My name")
  /// ````
  Conversation call({
    Object? attentionCount = const $CopyWithPlaceholder(),
    Object? channel = const $CopyWithPlaceholder(),
    Object? contact = const $CopyWithPlaceholder(),
    Object? contactPrefix = const $CopyWithPlaceholder(),
    Object? favorite = const $CopyWithPlaceholder(),
    Object? id = const $CopyWithPlaceholder(),
    Object? kind = const $CopyWithPlaceholder(),
    Object? lastMessage = const $CopyWithPlaceholder(),
    Object? muted = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? notifyProfile = const $CopyWithPlaceholder(),
    Object? readTs = const $CopyWithPlaceholder(),
    Object? room = const $CopyWithPlaceholder(),
    Object? unreadCount = const $CopyWithPlaceholder(),
  }) {
    return Conversation(
      attentionCount: attentionCount == const $CopyWithPlaceholder()
          ? _value.attentionCount
          // ignore: cast_nullable_to_non_nullable
          : attentionCount as int,
      channel: channel == const $CopyWithPlaceholder()
          ? _value.channel
          // ignore: cast_nullable_to_non_nullable
          : channel as String?,
      contact: contact == const $CopyWithPlaceholder()
          ? _value.contact
          // ignore: cast_nullable_to_non_nullable
          : contact as String?,
      contactPrefix: contactPrefix == const $CopyWithPlaceholder()
          ? _value.contactPrefix
          // ignore: cast_nullable_to_non_nullable
          : contactPrefix as String?,
      favorite: favorite == const $CopyWithPlaceholder()
          ? _value.favorite
          // ignore: cast_nullable_to_non_nullable
          : favorite as bool,
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      kind: kind == const $CopyWithPlaceholder()
          ? _value.kind
          // ignore: cast_nullable_to_non_nullable
          : kind as ConversationKindEnum,
      lastMessage: lastMessage == const $CopyWithPlaceholder()
          ? _value.lastMessage
          // ignore: cast_nullable_to_non_nullable
          : lastMessage as Message?,
      muted: muted == const $CopyWithPlaceholder()
          ? _value.muted
          // ignore: cast_nullable_to_non_nullable
          : muted as bool,
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
      notifyProfile: notifyProfile == const $CopyWithPlaceholder()
          ? _value.notifyProfile
          // ignore: cast_nullable_to_non_nullable
          : notifyProfile as String?,
      readTs: readTs == const $CopyWithPlaceholder()
          ? _value.readTs
          // ignore: cast_nullable_to_non_nullable
          : readTs as int,
      room: room == const $CopyWithPlaceholder()
          ? _value.room
          // ignore: cast_nullable_to_non_nullable
          : room as ConversationRoom?,
      unreadCount: unreadCount == const $CopyWithPlaceholder()
          ? _value.unreadCount
          // ignore: cast_nullable_to_non_nullable
          : unreadCount as int,
    );
  }
}

extension $ConversationCopyWith on Conversation {
  /// Returns a callable class that can be used as follows: `instanceOfConversation.copyWith(...)` or like so:`instanceOfConversation.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ConversationCWProxy get copyWith => _$ConversationCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Conversation _$ConversationFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'Conversation',
      json,
      ($checkedConvert) {
        $checkKeys(
          json,
          requiredKeys: const [
            'attention_count',
            'channel',
            'contact',
            'contact_prefix',
            'favorite',
            'id',
            'kind',
            'last_message',
            'muted',
            'name',
            'notify_profile',
            'read_ts',
            'room',
            'unread_count',
          ],
        );
        final val = Conversation(
          attentionCount: $checkedConvert(
            'attention_count',
            (v) => (v as num).toInt(),
          ),
          channel: $checkedConvert('channel', (v) => v as String?),
          contact: $checkedConvert('contact', (v) => v as String?),
          contactPrefix: $checkedConvert('contact_prefix', (v) => v as String?),
          favorite: $checkedConvert('favorite', (v) => v as bool),
          id: $checkedConvert('id', (v) => v as String),
          kind: $checkedConvert(
            'kind',
            (v) => $enumDecode(
              _$ConversationKindEnumEnumMap,
              v,
              unknownValue: ConversationKindEnum.unknownDefaultOpenApi,
            ),
          ),
          lastMessage: $checkedConvert(
            'last_message',
            (v) =>
                v == null ? null : Message.fromJson(v as Map<String, dynamic>),
          ),
          muted: $checkedConvert('muted', (v) => v as bool),
          name: $checkedConvert('name', (v) => v as String),
          notifyProfile: $checkedConvert('notify_profile', (v) => v as String?),
          readTs: $checkedConvert('read_ts', (v) => (v as num).toInt()),
          room: $checkedConvert(
            'room',
            (v) => v == null
                ? null
                : ConversationRoom.fromJson(v as Map<String, dynamic>),
          ),
          unreadCount: $checkedConvert(
            'unread_count',
            (v) => (v as num).toInt(),
          ),
        );
        return val;
      },
      fieldKeyMap: const {
        'attentionCount': 'attention_count',
        'contactPrefix': 'contact_prefix',
        'lastMessage': 'last_message',
        'notifyProfile': 'notify_profile',
        'readTs': 'read_ts',
        'unreadCount': 'unread_count',
      },
    );

Map<String, dynamic> _$ConversationToJson(Conversation instance) =>
    <String, dynamic>{
      'attention_count': instance.attentionCount,
      'channel': instance.channel,
      'contact': instance.contact,
      'contact_prefix': instance.contactPrefix,
      'favorite': instance.favorite,
      'id': instance.id,
      'kind': _$ConversationKindEnumEnumMap[instance.kind]!,
      'last_message': instance.lastMessage?.toJson(),
      'muted': instance.muted,
      'name': instance.name,
      'notify_profile': instance.notifyProfile,
      'read_ts': instance.readTs,
      'room': instance.room?.toJson(),
      'unread_count': instance.unreadCount,
    };

const _$ConversationKindEnumEnumMap = {
  ConversationKindEnum.channel: 'channel',
  ConversationKindEnum.direct: 'direct',
  ConversationKindEnum.room: 'room',
  ConversationKindEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
