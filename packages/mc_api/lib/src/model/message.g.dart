// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'message.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MessageCWProxy {
  Message author(MessageAuthor? author);

  Message autoResent(bool? autoResent);

  Message canResend(bool canResend);

  Message conversation(String? conversation);

  Message delivery(Delivery? delivery);

  Message echoState(MessageEchoStateEnum? echoState);

  Message echoes(int? echoes);

  Message hashSize(int? hashSize);

  Message hops(int? hops);

  Message id(String id);

  Message kind(MessageKindEnum kind);

  Message own(bool own);

  Message packetHash(String? packetHash);

  Message pathLen(int? pathLen);

  Message region(String? region);

  Message repeaters(List<String>? repeaters);

  Message rssi(int? rssi);

  Message sender(String? sender);

  Message senderPrefix(String? senderPrefix);

  Message senderTs(int? senderTs);

  Message snr(num? snr);

  Message text(String text);

  Message ts(int ts);

  Message txtType(int txtType);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Message(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Message(...).copyWith(id: 12, name: "My name")
  /// ````
  Message call({
    MessageAuthor? author,
    bool? autoResent,
    bool canResend,
    String? conversation,
    Delivery? delivery,
    MessageEchoStateEnum? echoState,
    int? echoes,
    int? hashSize,
    int? hops,
    String id,
    MessageKindEnum kind,
    bool own,
    String? packetHash,
    int? pathLen,
    String? region,
    List<String>? repeaters,
    int? rssi,
    String? sender,
    String? senderPrefix,
    int? senderTs,
    num? snr,
    String text,
    int ts,
    int txtType,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfMessage.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfMessage.copyWith.fieldName(...)`
class _$MessageCWProxyImpl implements _$MessageCWProxy {
  const _$MessageCWProxyImpl(this._value);

  final Message _value;

  @override
  Message author(MessageAuthor? author) => this(author: author);

  @override
  Message autoResent(bool? autoResent) => this(autoResent: autoResent);

  @override
  Message canResend(bool canResend) => this(canResend: canResend);

  @override
  Message conversation(String? conversation) =>
      this(conversation: conversation);

  @override
  Message delivery(Delivery? delivery) => this(delivery: delivery);

  @override
  Message echoState(MessageEchoStateEnum? echoState) =>
      this(echoState: echoState);

  @override
  Message echoes(int? echoes) => this(echoes: echoes);

  @override
  Message hashSize(int? hashSize) => this(hashSize: hashSize);

  @override
  Message hops(int? hops) => this(hops: hops);

  @override
  Message id(String id) => this(id: id);

  @override
  Message kind(MessageKindEnum kind) => this(kind: kind);

  @override
  Message own(bool own) => this(own: own);

  @override
  Message packetHash(String? packetHash) => this(packetHash: packetHash);

  @override
  Message pathLen(int? pathLen) => this(pathLen: pathLen);

  @override
  Message region(String? region) => this(region: region);

  @override
  Message repeaters(List<String>? repeaters) => this(repeaters: repeaters);

  @override
  Message rssi(int? rssi) => this(rssi: rssi);

  @override
  Message sender(String? sender) => this(sender: sender);

  @override
  Message senderPrefix(String? senderPrefix) =>
      this(senderPrefix: senderPrefix);

  @override
  Message senderTs(int? senderTs) => this(senderTs: senderTs);

  @override
  Message snr(num? snr) => this(snr: snr);

  @override
  Message text(String text) => this(text: text);

  @override
  Message ts(int ts) => this(ts: ts);

  @override
  Message txtType(int txtType) => this(txtType: txtType);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Message(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Message(...).copyWith(id: 12, name: "My name")
  /// ````
  Message call({
    Object? author = const $CopyWithPlaceholder(),
    Object? autoResent = const $CopyWithPlaceholder(),
    Object? canResend = const $CopyWithPlaceholder(),
    Object? conversation = const $CopyWithPlaceholder(),
    Object? delivery = const $CopyWithPlaceholder(),
    Object? echoState = const $CopyWithPlaceholder(),
    Object? echoes = const $CopyWithPlaceholder(),
    Object? hashSize = const $CopyWithPlaceholder(),
    Object? hops = const $CopyWithPlaceholder(),
    Object? id = const $CopyWithPlaceholder(),
    Object? kind = const $CopyWithPlaceholder(),
    Object? own = const $CopyWithPlaceholder(),
    Object? packetHash = const $CopyWithPlaceholder(),
    Object? pathLen = const $CopyWithPlaceholder(),
    Object? region = const $CopyWithPlaceholder(),
    Object? repeaters = const $CopyWithPlaceholder(),
    Object? rssi = const $CopyWithPlaceholder(),
    Object? sender = const $CopyWithPlaceholder(),
    Object? senderPrefix = const $CopyWithPlaceholder(),
    Object? senderTs = const $CopyWithPlaceholder(),
    Object? snr = const $CopyWithPlaceholder(),
    Object? text = const $CopyWithPlaceholder(),
    Object? ts = const $CopyWithPlaceholder(),
    Object? txtType = const $CopyWithPlaceholder(),
  }) {
    return Message(
      author: author == const $CopyWithPlaceholder()
          ? _value.author
          // ignore: cast_nullable_to_non_nullable
          : author as MessageAuthor?,
      autoResent: autoResent == const $CopyWithPlaceholder()
          ? _value.autoResent
          // ignore: cast_nullable_to_non_nullable
          : autoResent as bool?,
      canResend: canResend == const $CopyWithPlaceholder()
          ? _value.canResend
          // ignore: cast_nullable_to_non_nullable
          : canResend as bool,
      conversation: conversation == const $CopyWithPlaceholder()
          ? _value.conversation
          // ignore: cast_nullable_to_non_nullable
          : conversation as String?,
      delivery: delivery == const $CopyWithPlaceholder()
          ? _value.delivery
          // ignore: cast_nullable_to_non_nullable
          : delivery as Delivery?,
      echoState: echoState == const $CopyWithPlaceholder()
          ? _value.echoState
          // ignore: cast_nullable_to_non_nullable
          : echoState as MessageEchoStateEnum?,
      echoes: echoes == const $CopyWithPlaceholder()
          ? _value.echoes
          // ignore: cast_nullable_to_non_nullable
          : echoes as int?,
      hashSize: hashSize == const $CopyWithPlaceholder()
          ? _value.hashSize
          // ignore: cast_nullable_to_non_nullable
          : hashSize as int?,
      hops: hops == const $CopyWithPlaceholder()
          ? _value.hops
          // ignore: cast_nullable_to_non_nullable
          : hops as int?,
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      kind: kind == const $CopyWithPlaceholder()
          ? _value.kind
          // ignore: cast_nullable_to_non_nullable
          : kind as MessageKindEnum,
      own: own == const $CopyWithPlaceholder()
          ? _value.own
          // ignore: cast_nullable_to_non_nullable
          : own as bool,
      packetHash: packetHash == const $CopyWithPlaceholder()
          ? _value.packetHash
          // ignore: cast_nullable_to_non_nullable
          : packetHash as String?,
      pathLen: pathLen == const $CopyWithPlaceholder()
          ? _value.pathLen
          // ignore: cast_nullable_to_non_nullable
          : pathLen as int?,
      region: region == const $CopyWithPlaceholder()
          ? _value.region
          // ignore: cast_nullable_to_non_nullable
          : region as String?,
      repeaters: repeaters == const $CopyWithPlaceholder()
          ? _value.repeaters
          // ignore: cast_nullable_to_non_nullable
          : repeaters as List<String>?,
      rssi: rssi == const $CopyWithPlaceholder()
          ? _value.rssi
          // ignore: cast_nullable_to_non_nullable
          : rssi as int?,
      sender: sender == const $CopyWithPlaceholder()
          ? _value.sender
          // ignore: cast_nullable_to_non_nullable
          : sender as String?,
      senderPrefix: senderPrefix == const $CopyWithPlaceholder()
          ? _value.senderPrefix
          // ignore: cast_nullable_to_non_nullable
          : senderPrefix as String?,
      senderTs: senderTs == const $CopyWithPlaceholder()
          ? _value.senderTs
          // ignore: cast_nullable_to_non_nullable
          : senderTs as int?,
      snr: snr == const $CopyWithPlaceholder()
          ? _value.snr
          // ignore: cast_nullable_to_non_nullable
          : snr as num?,
      text: text == const $CopyWithPlaceholder()
          ? _value.text
          // ignore: cast_nullable_to_non_nullable
          : text as String,
      ts: ts == const $CopyWithPlaceholder()
          ? _value.ts
          // ignore: cast_nullable_to_non_nullable
          : ts as int,
      txtType: txtType == const $CopyWithPlaceholder()
          ? _value.txtType
          // ignore: cast_nullable_to_non_nullable
          : txtType as int,
    );
  }
}

extension $MessageCopyWith on Message {
  /// Returns a callable class that can be used as follows: `instanceOfMessage.copyWith(...)` or like so:`instanceOfMessage.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MessageCWProxy get copyWith => _$MessageCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Message _$MessageFromJson(Map<String, dynamic> json) => $checkedCreate(
  'Message',
  json,
  ($checkedConvert) {
    $checkKeys(
      json,
      requiredKeys: const [
        'author',
        'can_resend',
        'conversation',
        'delivery',
        'echoes',
        'hash_size',
        'hops',
        'id',
        'kind',
        'own',
        'packet_hash',
        'path_len',
        'region',
        'sender',
        'sender_prefix',
        'sender_ts',
        'snr',
        'text',
        'ts',
        'txt_type',
      ],
    );
    final val = Message(
      author: $checkedConvert(
        'author',
        (v) => v == null
            ? null
            : MessageAuthor.fromJson(v as Map<String, dynamic>),
      ),
      autoResent: $checkedConvert('auto_resent', (v) => v as bool?),
      canResend: $checkedConvert('can_resend', (v) => v as bool),
      conversation: $checkedConvert('conversation', (v) => v as String?),
      delivery: $checkedConvert(
        'delivery',
        (v) => v == null ? null : Delivery.fromJson(v as Map<String, dynamic>),
      ),
      echoState: $checkedConvert(
        'echo_state',
        (v) => $enumDecodeNullable(
          _$MessageEchoStateEnumEnumMap,
          v,
          unknownValue: MessageEchoStateEnum.unknownDefaultOpenApi,
        ),
      ),
      echoes: $checkedConvert('echoes', (v) => (v as num?)?.toInt()),
      hashSize: $checkedConvert('hash_size', (v) => (v as num?)?.toInt()),
      hops: $checkedConvert('hops', (v) => (v as num?)?.toInt()),
      id: $checkedConvert('id', (v) => v as String),
      kind: $checkedConvert(
        'kind',
        (v) => $enumDecode(
          _$MessageKindEnumEnumMap,
          v,
          unknownValue: MessageKindEnum.unknownDefaultOpenApi,
        ),
      ),
      own: $checkedConvert('own', (v) => v as bool),
      packetHash: $checkedConvert('packet_hash', (v) => v as String?),
      pathLen: $checkedConvert('path_len', (v) => (v as num?)?.toInt()),
      region: $checkedConvert('region', (v) => v as String?),
      repeaters: $checkedConvert(
        'repeaters',
        (v) => (v as List<dynamic>?)?.map((e) => e as String).toList(),
      ),
      rssi: $checkedConvert('rssi', (v) => (v as num?)?.toInt()),
      sender: $checkedConvert('sender', (v) => v as String?),
      senderPrefix: $checkedConvert('sender_prefix', (v) => v as String?),
      senderTs: $checkedConvert('sender_ts', (v) => (v as num?)?.toInt()),
      snr: $checkedConvert('snr', (v) => v as num?),
      text: $checkedConvert('text', (v) => v as String),
      ts: $checkedConvert('ts', (v) => (v as num).toInt()),
      txtType: $checkedConvert('txt_type', (v) => (v as num).toInt()),
    );
    return val;
  },
  fieldKeyMap: const {
    'autoResent': 'auto_resent',
    'canResend': 'can_resend',
    'echoState': 'echo_state',
    'hashSize': 'hash_size',
    'packetHash': 'packet_hash',
    'pathLen': 'path_len',
    'senderPrefix': 'sender_prefix',
    'senderTs': 'sender_ts',
    'txtType': 'txt_type',
  },
);

Map<String, dynamic> _$MessageToJson(Message instance) => <String, dynamic>{
  'author': instance.author?.toJson(),
  'auto_resent': ?instance.autoResent,
  'can_resend': instance.canResend,
  'conversation': instance.conversation,
  'delivery': instance.delivery?.toJson(),
  'echo_state': ?_$MessageEchoStateEnumEnumMap[instance.echoState],
  'echoes': instance.echoes,
  'hash_size': instance.hashSize,
  'hops': instance.hops,
  'id': instance.id,
  'kind': _$MessageKindEnumEnumMap[instance.kind]!,
  'own': instance.own,
  'packet_hash': instance.packetHash,
  'path_len': instance.pathLen,
  'region': instance.region,
  'repeaters': ?instance.repeaters,
  'rssi': ?instance.rssi,
  'sender': instance.sender,
  'sender_prefix': instance.senderPrefix,
  'sender_ts': instance.senderTs,
  'snr': instance.snr,
  'text': instance.text,
  'ts': instance.ts,
  'txt_type': instance.txtType,
};

const _$MessageEchoStateEnumEnumMap = {
  MessageEchoStateEnum.waiting: 'waiting',
  MessageEchoStateEnum.resent: 'resent',
  MessageEchoStateEnum.heard: 'heard',
  MessageEchoStateEnum.failed: 'failed',
  MessageEchoStateEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};

const _$MessageKindEnumEnumMap = {
  MessageKindEnum.channel: 'channel',
  MessageKindEnum.direct: 'direct',
  MessageKindEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
