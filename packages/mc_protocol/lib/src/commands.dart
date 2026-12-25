import 'dart:convert';
import 'dart:typed_data';

import 'codes.dart';
import 'frames.dart';
import 'hex.dart';

/// One command and the replies that end it. An error reply always ends it.
class RadioCommand<T extends RadioFrame> {
  const RadioCommand(this.name, this.bytes, {this.timeout, this.barrier = true, this.sharesContactReply = false});

  /// For logs: never holds content.
  final String name;
  final Uint8List bytes;

  /// Null: the client's default.
  final Duration? timeout;

  /// Whether a timeout is followed by a barrier (see [RadioClient]).
  final bool barrier;

  /// Its reply is a contact frame: it cannot run while contacts are listed.
  final bool sharesContactReply;

  bool accepts(RadioFrame f) => f is T;
}

Uint8List _frame(int size, void Function(ByteData b) fill, [List<int> tail = const []]) {
  final head = ByteData(size);
  fill(head);
  return Uint8List.fromList([...head.buffer.asUint8List(), ...tail]);
}

abstract final class Commands {
  /// The first command of a session. Lost while the link is being encrypted,
  /// so it is repeated soon.
  static RadioCommand<SelfInfo> appStart(String appName) => RadioCommand(
      'app_start', _frame(8, (b) => b.setUint8(0, Cmd.appStart), utf8.encode(appName)),
      timeout: const Duration(seconds: 3), barrier: false);

  static RadioCommand<DeviceInfo> deviceQuery() =>
      RadioCommand('device_query', Uint8List.fromList([Cmd.deviceQuery, appProtocolVersion]));

  static RadioCommand<DeviceTime> getTime() => RadioCommand('get_time', Uint8List.fromList([Cmd.getDeviceTime]));

  static RadioCommand<QueueReply> syncNext() =>
      RadioCommand('sync_next', Uint8List.fromList([Cmd.syncNextMessage]));

  static RadioCommand<ChannelInfo> getChannel(int slot) =>
      RadioCommand('get_channel', Uint8List.fromList([Cmd.getChannel, slot]));

  /// [since] 0: every contact.
  static Uint8List getContacts(int since) => since == 0
      ? Uint8List.fromList([Cmd.getContacts])
      : _frame(5, (b) => b
          ..setUint8(0, Cmd.getContacts)
          ..setUint32(1, since, Endian.little));

  static RadioCommand<ContactFrame> getContact(String publicKey) => RadioCommand(
      'get_contact', Uint8List.fromList([Cmd.getContactByKey, ...fromHex(publicKey)]),
      sharesContactReply: true);

  static RadioCommand<CoreStats> coreStats() => RadioCommand('core_stats', Uint8List.fromList([Cmd.getStats, 0]));

  static RadioCommand<BatteryInfo> battery() => RadioCommand('battery', Uint8List.fromList([Cmd.getBattAndStorage]));

  /// Drops a region set before (it stays in the radio until it is changed),
  /// so sends use the radio's own default.
  static RadioCommand<OkReply> clearFloodScope() =>
      RadioCommand('clear_scope', Uint8List.fromList([Cmd.setFloodScope, 0]));

  /// [recipient]: the contact's public key; the radio must know it.
  static RadioCommand<SentReply> sendDirect(String recipient, int timestamp, String text, {int attempt = 0}) =>
      RadioCommand(
          'send_dm',
          _frame(7, (b) => b
            ..setUint8(0, Cmd.sendTxtMsg)
            ..setUint8(1, TxtType.plain)
            ..setUint8(2, attempt)
            ..setUint32(3, timestamp, Endian.little), [...fromHex(recipient).take(6), ...utf8.encode(text)]));

  static RadioCommand<OkReply> sendChannel(int slot, int timestamp, String text) => RadioCommand(
      'send_channel',
      _frame(7, (b) => b
        ..setUint8(0, Cmd.sendChannelTxtMsg)
        ..setUint8(1, TxtType.plain)
        ..setUint8(2, slot)
        ..setUint32(3, timestamp, Endian.little), utf8.encode(text)));
}
