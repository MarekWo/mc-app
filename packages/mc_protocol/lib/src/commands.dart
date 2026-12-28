import 'dart:convert';
import 'dart:typed_data';

import 'codes.dart';
import 'frames.dart';
import 'hex.dart';
import 'packet.dart';
import 'regions.dart';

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

/// [s] in at most [max] bytes, without half a character at the end.
Uint8List cutUtf8(String s, int max) {
  final b = utf8.encode(s);
  if (b.length <= max) return b;
  var end = max;
  while (end > 0 && b[end] & 0xC0 == 0x80) {
    end--;
  }
  return b.sublist(0, end);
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

  /// Adds a contact or replaces everything the radio has of it, so start from
  /// the radio's own record. The radio sets the change time itself.
  static RadioCommand<OkReply> putContact(RadioContact c) => RadioCommand(
      'put_contact',
      _frame(144, (b) {
        final f = b.buffer.asUint8List();
        f[0] = Cmd.addUpdateContact;
        f.setAll(1, fromHex(c.publicKey));
        f[33] = c.type;
        f[34] = c.flags;
        f[35] = c.outPathLen?.raw ?? 0xFF;
        f.setAll(36, fromHex(c.path));
        f.setAll(100, cutUtf8(c.name, 31));
        b
          ..setUint32(132, c.lastAdvert, Endian.little)
          ..setInt32(136, (c.lat * 1e6).round(), Endian.little)
          ..setInt32(140, (c.lon * 1e6).round(), Endian.little);
      }));

  /// Waits for a listing under way: the radio closes the gap in its table, and
  /// the listing would step over a contact.
  static RadioCommand<OkReply> removeContact(String publicKey) => RadioCommand(
      'remove_contact', Uint8List.fromList([Cmd.removeContact, ...fromHex(publicKey)]),
      sharesContactReply: true);

  /// The radio floods to this contact until it learns a path again.
  static RadioCommand<OkReply> resetPath(String publicKey) =>
      RadioCommand('reset_path', Uint8List.fromList([Cmd.resetPath, ...fromHex(publicKey)]));

  /// Sends the contact's last advert to direct neighbours.
  static RadioCommand<OkReply> shareContact(String publicKey) =>
      RadioCommand('share_contact', Uint8List.fromList([Cmd.shareContact, ...fromHex(publicKey)]));

  /// A signed advert, taken as if just heard: the radio checks the signature
  /// and follows its auto-add rules. `OK` only says that it is being looked at.
  static RadioCommand<OkReply> importContact(List<int> advert) =>
      RadioCommand('import_contact', Uint8List.fromList([Cmd.importContact, ...advert]));

  /// An empty [name] and a key of zeros free the slot.
  static RadioCommand<OkReply> setChannel(int slot, String name, List<int> secret) => RadioCommand(
      'set_channel',
      _frame(50, (b) => b.buffer.asUint8List()
        ..[0] = Cmd.setChannel
        ..[1] = slot
        ..setAll(2, cutUtf8(name, 31))
        ..setAll(34, secret)));

  static RadioCommand<AutoAddConfig> getAutoAdd() =>
      RadioCommand('get_auto_add', Uint8List.fromList([Cmd.getAutoAdd]));

  /// [maxHops]: 0 no limit, n up to n - 1 hops.
  static RadioCommand<OkReply> setAutoAdd(int config, int maxHops) =>
      RadioCommand('set_auto_add', Uint8List.fromList([Cmd.setAutoAdd, config, maxHops]));

  /// Only the first of the "other" parameters; the radio keeps the rest.
  static RadioCommand<OkReply> setManualAdd(int value) =>
      RadioCommand('set_manual_add', Uint8List.fromList([Cmd.setOtherParams, value]));

  // ---- the radio's own settings

  /// All of the "other" parameters at once, so start from what the radio has.
  /// [telemetry]: two bits each for base, location and environment.
  static RadioCommand<OkReply> setOther(
          {required int manualAdd, required int telemetry, required int advertLocation, required int multiAcks}) =>
      RadioCommand('set_other',
          Uint8List.fromList([Cmd.setOtherParams, manualAdd, telemetry & 0x3F, advertLocation, multiAcks]));

  static RadioCommand<OkReply> setName(String name) =>
      RadioCommand('set_name', Uint8List.fromList([Cmd.setAdvertName, ...cutUtf8(name, 31)]));

  static RadioCommand<OkReply> setPosition(double lat, double lon) => RadioCommand(
      'set_position',
      _frame(9, (b) => b
        ..setUint8(0, Cmd.setAdvertPosition)
        ..setInt32(1, (lat * 1e6).round(), Endian.little)
        ..setInt32(5, (lon * 1e6).round(), Endian.little)));

  /// In effect at once. The firmware switches client repeat off when [repeat]
  /// is left out: null only for firmware that does not know it.
  static RadioCommand<OkReply> setRadioParams(
          {required int freqKhz, required int bwHz, required int sf, required int cr, bool? repeat}) =>
      RadioCommand(
          'set_radio',
          _frame(11, (b) => b
            ..setUint8(0, Cmd.setRadioParams)
            ..setUint32(1, freqKhz, Endian.little)
            ..setUint32(5, bwHz, Endian.little)
            ..setUint8(9, sf)
            ..setUint8(10, cr), [if (repeat != null) repeat ? 1 : 0]));

  static RadioCommand<OkReply> setTxPower(int dbm) =>
      RadioCommand('set_tx_power', Uint8List.fromList([Cmd.setTxPower, dbm & 0xFF]));

  /// Bytes per hop, 1 to 3.
  static RadioCommand<OkReply> setPathHashSize(int bytes) =>
      RadioCommand('set_hash_size', Uint8List.fromList([Cmd.setPathHashMode, 0, bytes - 1]));

  /// The clock only goes forward: an earlier time is refused.
  static RadioCommand<OkReply> setTime(int seconds) => RadioCommand(
      'set_time',
      _frame(5, (b) => b
        ..setUint8(0, Cmd.setDeviceTime)
        ..setUint32(1, seconds, Endian.little)));

  /// 0: the radio's own (fixed, or a new one on its screen at every start);
  /// else six digits. Counts from the next start of the radio.
  static RadioCommand<OkReply> setPin(int pin) => RadioCommand(
      'set_pin',
      _frame(5, (b) => b
        ..setUint8(0, Cmd.setDevicePin)
        ..setUint32(1, pin, Endian.little)));

  static RadioCommand<OkReply> sendAdvert({required bool flood}) =>
      RadioCommand('advert', Uint8List.fromList([Cmd.sendSelfAdvert, flood ? 1 : 0]));

  /// Never answered: the link goes, or the command times out.
  static RadioCommand<OkReply> reboot() => RadioCommand(
      'reboot', Uint8List.fromList([Cmd.reboot, ...ascii.encode('reboot')]),
      timeout: const Duration(seconds: 2));

  /// A line for the radio's own console ([consoleProtocol]); at least two bytes.
  /// [silent]: it acts at once and says nothing (`reboot`, `poweroff`).
  static RadioCommand<CliReply> cliLine(String line, {bool silent = false}) =>
      RadioCommand('cli_line', Uint8List.fromList([Cmd.runCli, ...utf8.encode(line)]),
          timeout: silent ? const Duration(seconds: 2) : null);

  static RadioCommand<PrivateKey> exportKey() =>
      RadioCommand('export_key', Uint8List.fromList([Cmd.exportPrivateKey]));

  /// Another identity, in effect at once. [key]: 64 bytes, see [PrivateKey].
  static RadioCommand<OkReply> importKey(List<int> key) =>
      // It reads all its contacts again before the next command.
      RadioCommand('import_key', Uint8List.fromList([Cmd.importPrivateKey, ...key]), timeout: const Duration(seconds: 10));

  /// Wipes the radio and starts it anew. It shuts its interfaces first, so no answer
  /// comes, and only over Bluetooth does the link go at once.
  static RadioCommand<OkReply> factoryReset() =>
      RadioCommand('factory_reset', Uint8List.fromList([Cmd.factoryReset, ...ascii.encode('reset')]));

  static RadioCommand<TelemetryPush> ownTelemetry() =>
      RadioCommand('own_telemetry', Uint8List.fromList([Cmd.sendTelemetryReq, 0, 0, 0]));

  static RadioCommand<RadioStats> radioStats() => RadioCommand('radio_stats', Uint8List.fromList([Cmd.getStats, 1]));

  static RadioCommand<PacketStats> packetStats() =>
      RadioCommand('packet_stats', Uint8List.fromList([Cmd.getStats, 2]));

  static RadioCommand<CoreStats> coreStats() => RadioCommand('core_stats', Uint8List.fromList([Cmd.getStats, 0]));

  static RadioCommand<BatteryInfo> battery() => RadioCommand('battery', Uint8List.fromList([Cmd.getBattAndStorage]));

  /// Drops a region set before (it stays in the radio until it is changed),
  /// so sends use the radio's own default.
  static RadioCommand<OkReply> clearFloodScope() =>
      RadioCommand('clear_scope', Uint8List.fromList([Cmd.setFloodScope, 0]));

  /// Everything flooded from now on goes into the region of [key] (16 bytes),
  /// also what the radio sends by itself, until it is changed.
  static RadioCommand<OkReply> setFloodScope(List<int> key) =>
      RadioCommand('set_scope', Uint8List.fromList([Cmd.setFloodScope, 0, ...key]));

  static RadioCommand<DefaultScope> getDefaultScope() =>
      RadioCommand('get_default_scope', Uint8List.fromList([Cmd.getDefaultFloodScope]));

  /// The region of what has none of its own, kept by the radio. [name] null:
  /// none.
  static RadioCommand<OkReply> setDefaultScope(String? name, [List<int> key = const []]) => RadioCommand(
      'set_default_scope',
      name == null
          ? Uint8List.fromList([Cmd.setDefaultFloodScope])
          : _frame(48, (b) => b.buffer.asUint8List()
            ..[0] = Cmd.setDefaultFloodScope
            ..setAll(1, cutUtf8(name, maxRegionNameBytes))
            ..setAll(32, key)));

  /// Puts a packet on air as it is ([maxRawPacket] bytes at most).
  static RadioCommand<OkReply> sendRaw(List<int> packet) =>
      RadioCommand('send_raw', Uint8List.fromList([Cmd.sendRawPacket, 0, ...packet]));

  /// Signs [data] with the radio's own key: start, data in parts, finish. For
  /// [RadioClient.runUnit]; the last reply is the [Signature].
  static List<RadioCommand> sign(List<int> data) => [
        RadioCommand<SignStarted>('sign_start', Uint8List.fromList([Cmd.signStart])),
        for (var i = 0; i < data.length; i += _signPart)
          RadioCommand<OkReply>('sign_data', Uint8List.fromList([Cmd.signData, ...data.skip(i).take(_signPart)])),
        // As long as meshcore_py waits.
        RadioCommand<Signature>('sign_finish', Uint8List.fromList([Cmd.signFinish]),
            timeout: const Duration(seconds: 15)),
      ];

  /// As in meshcore_py: fits one write over BLE.
  static const _signPart = 120;

  /// [recipient]: the contact's public key; the radio must know it.
  static RadioCommand<SentReply> sendDirect(String recipient, int timestamp, String text, {int attempt = 0}) =>
      RadioCommand(
          'send_dm',
          _frame(7, (b) => b
            ..setUint8(0, Cmd.sendTxtMsg)
            ..setUint8(1, TxtType.plain)
            ..setUint8(2, attempt)
            ..setUint32(3, timestamp, Endian.little), [...fromHex(recipient).take(6), ...utf8.encode(text)]));

  // ---- questions to the mesh. The reply only says that it went out; the answer
  // comes on its own.

  /// Sends a packet along [path], hops of [hashSize] bytes (1, 2, 4 or 8), each
  /// of which notes how well it heard it: see [traceFits]. The answer is a
  /// [TraceData] with [tag].
  static RadioCommand<SentReply> trace(int tag, List<int> path, {int hashSize = 1}) => RadioCommand(
      'trace',
      _frame(10, (b) => b
        ..setUint8(0, Cmd.sendTracePath)
        ..setUint32(1, tag, Endian.little)
        ..setUint8(9, const {1: 0, 2: 1, 4: 2, 8: 3}[hashSize]!), path));

  /// Whether such a trace can come back: nodes drop one with 64 notes in it, and
  /// the radio an answer too long for a frame, both without a word.
  static bool traceFits(int hops, int hashSize) => hops < 64 && 12 + hops * (hashSize + 1) + 1 <= maxFrameSize;

  /// Asks the nodes in direct range who they are. [types]: a bit for each type
  /// of node (1 << type). The answers are [DiscoverReply]s with [tag].
  static RadioCommand<OkReply> discover(int tag, {int types = 0xFF}) => RadioCommand(
      'discover',
      _frame(7, (b) => b
        ..setUint8(0, Cmd.sendControlData)
        // 1: the first 8 bytes of the key are enough.
        ..setUint8(1, ControlType.discoverRequest | 1)
        ..setUint8(2, types)
        ..setUint32(3, tag, Endian.little)));

  /// Asks a contact of the radio. The answer is a [BinaryReply] with the tag of
  /// the reply ([SentReply.ack]). The radio has one open question at a time.
  static RadioCommand<SentReply> ask(String publicKey, List<int> request) =>
      RadioCommand('ask', Uint8List.fromList([Cmd.sendBinaryReq, ...fromHex(publicKey), ...request]));

  /// What it measures, as far as it lets us. [random]: four bytes that make the
  /// packet unlike any before it. The four before them are reserved, and the first
  /// takes permissions away: none.
  static RadioCommand<SentReply> askTelemetry(String publicKey, List<int> random) =>
      ask(publicKey, [ReqType.telemetry, 0, 0, 0, 0, ...random]);

  /// The firmware sends no more of a password than this.
  static const maxPasswordBytes = 15;

  /// Logs in to a room or a repeater. The answer is a [LoginReply] with the
  /// node's key; a wrong password gets none. '' resumes what the node remembers of
  /// this radio. The radio has one open question at a time, this one included.
  static RadioCommand<SentReply> login(String publicKey, String password) => RadioCommand('login',
      Uint8List.fromList([Cmd.sendLogin, ...fromHex(publicKey), ...utf8.encode(password).take(maxPasswordBytes)]));

  /// Only the radio forgets the login; nothing is sent.
  static RadioCommand<OkReply> logout(String publicKey) =>
      RadioCommand('logout', Uint8List.fromList([Cmd.logout, ...fromHex(publicKey)]));

  /// [type] with nothing more to say. [random]: as for [askTelemetry].
  static RadioCommand<SentReply> askPlain(String publicKey, int type, List<int> random) =>
      ask(publicKey, [type, 0, 0, 0, 0, ...random]);

  /// Bytes of a neighbour's key in the answer: enough to tell nodes apart, and
  /// 14 of them fit in one.
  static const neighbourKeyBytes = 4;

  /// The neighbours of a repeater from [offset] on, the one heard last first. The
  /// answer holds what fits: see `decodeNeighbours`.
  static RadioCommand<SentReply> askNeighbours(String publicKey, int offset, List<int> random) => ask(publicKey,
      [ReqType.neighbours, 0, 0xFF, offset & 0xFF, offset >> 8 & 0xFF, 0, neighbourKeyBytes, ...random]);

  /// A line for a node's console; only an admin's is run. The answer is a
  /// [DirectMessage] of the type [TxtType.cliData] that says nothing of the
  /// command. No timestamp: the radio puts in its own.
  static RadioCommand<SentReply> consoleLine(String recipient, String text) => RadioCommand(
      'console_line',
      Uint8List.fromList([Cmd.sendTxtMsg, TxtType.cliData, 0, 0, 0, 0, 0, ...fromHex(recipient).take(6), ...utf8.encode(text)]));

  /// A question without a login ([AnonType]). The answer is a [BinaryReply] with
  /// the tag of the reply. [path]: from this radio to the node (hex), known to the
  /// radio too; the answer comes back along it. The radio must have the contact:
  /// it would add one of its own.
  static RadioCommand<SentReply> askAnonymous(String publicKey, int type, PathLen len, String path) {
    final hops = fromHex(path), size = len.hashSize;
    return RadioCommand('ask_anonymous', Uint8List.fromList([
      Cmd.sendAnonReq, ...fromHex(publicKey), type, len.raw,
      for (var i = hops.length - size; i >= 0; i -= size) ...hops.sublist(i, i + size),
    ]));
  }

  static RadioCommand<OkReply> sendChannel(int slot, int timestamp, String text) => RadioCommand(
      'send_channel',
      _frame(7, (b) => b
        ..setUint8(0, Cmd.sendChannelTxtMsg)
        ..setUint8(1, TxtType.plain)
        ..setUint8(2, slot)
        ..setUint32(3, timestamp, Endian.little), utf8.encode(text)));
}
