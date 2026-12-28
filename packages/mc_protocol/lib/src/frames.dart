// What the radio sends, as typed values. [RadioFrame.parse] never throws: a
// frame of an unknown code or a wrong length is an [UnknownFrame].
import 'dart:convert';
import 'dart:typed_data';

import 'codes.dart';
import 'hex.dart';
import 'packet.dart';

sealed class RadioFrame {
  const RadioFrame();

  static RadioFrame parse(Uint8List f, {bool cut = false}) {
    if (f.isEmpty) return const UnknownFrame(-1, 0);
    try {
      return _parse(f, cut) ?? UnknownFrame(f[0], f.length);
    } on RangeError {
      return UnknownFrame(f[0], f.length);
    }
  }

  static RadioFrame? _parse(Uint8List f, bool cut) {
    final b = ByteData.sublistView(f);
    int u32(int at) => b.getUint32(at, Endian.little);
    String key(int at) => toHex(f.sublist(at, at + 32));
    switch (f[0]) {
      case Resp.ok:
        return const OkReply();
      case Resp.err:
        return ErrReply(f.length > 1 ? f[1] : 0);
      case Resp.disabled:
        return const ErrReply(ErrCode.disabled);
      case Resp.privateKey:
        return PrivateKey(f.sublist(1, 65));
      case Resp.cliReply:
        return CliReply(_text(f, 1, cut: cut), cut: cut);
      case Resp.contactsStart:
        return ContactsStart(u32(1));
      case Resp.contact:
        return ContactFrame._(RadioContact._of(f, b));
      case Resp.endOfContacts:
        return EndOfContacts(u32(1));
      case Resp.selfInfo:
        return SelfInfo._(
          publicKey: key(4),
          txPower: b.getInt8(2),
          maxTxPower: b.getInt8(3),
          lat: b.getInt32(36, Endian.little) / 1e6,
          lon: b.getInt32(40, Endian.little) / 1e6,
          multiAcks: f[44],
          advertLocation: f[45],
          telemetry: f[46],
          manualAdd: f[47],
          freqKhz: u32(48),
          bwHz: u32(52),
          sf: f[56],
          cr: f[57],
          name: _text(f, 58),
        );
      case Resp.sent:
        return SentReply(flood: f[1] == 1, ack: u32(2), timeoutMs: u32(6));
      case Resp.contactMsgV3:
        return _direct(f, b, snr: b.getInt8(1) / 4, at: 4, cut: cut);
      case Resp.contactMsg:
        return _direct(f, b, snr: null, at: 1, cut: cut);
      case Resp.channelMsgV3:
        return _channel(f, b, snr: b.getInt8(1) / 4, at: 4, cut: cut);
      case Resp.channelMsg:
        return _channel(f, b, snr: null, at: 1, cut: cut);
      case Resp.channelData:
        return ChannelDataMessage(slot: f[4], dataType: f[6] | f[7] << 8);
      case Resp.noMoreMessages:
        return const NoMoreMessages();
      case Resp.currTime:
        return DeviceTime(u32(1));
      case Resp.battAndStorage:
        return BatteryInfo(b.getUint16(1, Endian.little),
            usedKb: f.length >= 11 ? u32(3) : null, totalKb: f.length >= 11 ? u32(7) : null);
      case Resp.deviceInfo:
        // Bytes 4 to 7 are the Bluetooth PIN: only whether there is one is kept.
        return DeviceInfo._(
          protocol: f[1],
          maxContacts: f.length > 2 ? f[2] * 2 : null,
          maxChannels: f.length > 3 ? f[3] : null,
          build: f.length >= 20 ? _cstr(f, 8, 12) : '',
          model: f.length >= 60 ? _cstr(f, 20, 40) : '',
          version: f.length >= 80 ? _cstr(f, 60, 20) : '',
          pathHashSize: f.length > 81 ? f[81] + 1 : 1,
          clientRepeat: f.length > 80 ? f[80] != 0 : null,
          hasOwnPin: f.length >= 8 ? f.sublist(4, 8).any((x) => x != 0) : null,
        );
      case Resp.channelInfo:
        return ChannelInfo(f[1], _cstr(f, 2, 32), Uint8List.fromList(f.sublist(34, 50)));
      case Resp.defaultFloodScope:
        if (f.length < 48) return const DefaultScope(null, []);
        return DefaultScope(_cstr(f, 1, 31), f.sublist(32, 48));
      case Resp.autoAddConfig:
        return AutoAddConfig(f[1], f.length > 2 ? f[2] : 0);
      case Resp.signStart:
        return const SignStarted();
      case Resp.signature:
        return Signature(f.sublist(1, 65));
      case Resp.stats when f[1] == 0:
        return CoreStats(
            batteryMv: b.getUint16(2, Endian.little),
            uptimeS: u32(4),
            errors: f.length >= 10 ? b.getUint16(8, Endian.little) : null,
            queue: f.length >= 11 ? f[10] : null);
      case Resp.stats when f[1] == 1:
        return RadioStats(
            noiseFloor: b.getInt16(2, Endian.little),
            lastRssi: b.getInt8(4),
            lastSnr: b.getInt8(5) / 4,
            txAirS: u32(6),
            rxAirS: u32(10));
      case Resp.stats when f[1] == 2:
        return PacketStats(
            received: u32(2),
            sent: u32(6),
            sentFlood: u32(10),
            sentDirect: u32(14),
            receivedFlood: u32(18),
            receivedDirect: u32(22),
            receiveErrors: f.length >= 30 ? u32(26) : null);
      case Push.advert:
        return AdvertPush(key(1));
      case Push.newAdvert:
        return NewAdvertPush(RadioContact._of(f, b));
      case Push.telemetry:
        return TelemetryPush(toHex(f.sublist(2, 8)), Uint8List.fromList(f.sublist(8)));
      case Push.traceData:
        final size = 1 << (f[3] & 3), hops = f[2] ~/ size, snrs = 12 + f[2];
        return TraceData(u32(4), [
          for (var i = 0; i < hops; i++) (hash: toHex(f.sublist(12 + i * size, 12 + (i + 1) * size)), snr: b.getInt8(snrs + i) / 4),
        ], b.getInt8(snrs + hops) / 4);
      case Push.binaryResponse:
        return BinaryReply(u32(2), Uint8List.fromList(f.sublist(6)));
      case Push.loginSuccess:
        // Older firmware tells less: 8 bytes, then with the time and the rights.
        return LoginReply(toHex(f.sublist(2, 8)),
            ok: true, legacy: f[1], serverTs: f.length >= 12 ? u32(8) : null, acl: f.length >= 13 ? f[12] : null, level: f.length >= 14 ? f[13] : null);
      case Push.loginFail:
        return LoginReply(toHex(f.sublist(2, 8)), ok: false);
      case Push.controlData:
        if (f[4] & 0xF0 != ControlType.discoverResponse) return null;
        // 8 bytes of the key, or all of it.
        final key = f.sublist(10, f.length >= 42 ? 42 : 18);
        return DiscoverReply(u32(6),
            type: f[4] & 0x0F, key: toHex(key), snr: b.getInt8(1) / 4, rssi: b.getInt8(2), snrThere: b.getInt8(5) / 4);
      case Push.pathUpdated:
        return PathUpdatedPush(key(1));
      case Push.sendConfirmed:
        return SendConfirmed(u32(1), u32(5));
      case Push.msgWaiting:
        return const MessageWaiting();
      case Push.logRx:
        if (f.length < 4) return null;
        return RxLog(b.getInt8(1) / 4, b.getInt8(2), Uint8List.fromList(f.sublist(3)), cut: cut);
      case Push.contactDeleted:
        return ContactDeletedPush(key(1));
      case Push.contactsFull:
        return const ContactsFullPush();
      default:
        return null;
    }
  }

  static DirectMessage _direct(Uint8List f, ByteData b, {required double? snr, required int at, required bool cut}) {
    final type = f[at + 7];
    final signed = type == TxtType.signedPlain;
    final text = at + 12 + (signed ? 4 : 0);
    return DirectMessage(
      senderPrefix: toHex(f.sublist(at, at + 6)),
      author: signed ? toHex(f.sublist(at + 12, at + 16)) : null,
      snr: snr,
      pathLen: PathLen.of(f[at + 6]),
      txtType: type,
      senderTs: b.getUint32(at + 8, Endian.little),
      text: _text(f, text, cut: cut),
      cut: cut,
    );
  }

  static ChannelMessage _channel(Uint8List f, ByteData b, {required double? snr, required int at, required bool cut}) =>
      ChannelMessage(
        slot: f[at],
        snr: snr,
        pathLen: PathLen.of(f[at + 1]),
        txtType: f[at + 2],
        senderTs: b.getUint32(at + 3, Endian.little),
        text: _text(f, at + 7, cut: cut),
        cut: cut,
      );
}

/// The firmware cuts long texts by bytes: half a character at the end goes.
String _text(Uint8List f, int from, {bool cut = false}) {
  var end = f.indexOf(0, from);
  if (end < 0) end = f.length;
  if (cut || end == maxFrameSize) {
    var start = end - 1;
    while (start > from && end - start < 4 && f[start] & 0xC0 == 0x80) {
      start--;
    }
    if (start >= from && f[start] >= 0xC0) {
      final need = f[start] >= 0xF0 ? 4 : (f[start] >= 0xE0 ? 3 : 2);
      if (end - start < need) end = start;
    }
  }
  return utf8.decode(f.sublist(from, end), allowMalformed: true);
}

String _cstr(Uint8List f, int from, int len) {
  final part = f.sublist(from, from + len);
  final z = part.indexOf(0);
  return utf8.decode(z < 0 ? part : part.sublist(0, z), allowMalformed: true);
}

class UnknownFrame extends RadioFrame {
  const UnknownFrame(this.code, this.length);
  final int code, length;
}

class OkReply extends RadioFrame {
  const OkReply();
}

class ErrReply extends RadioFrame {
  const ErrReply(this.code);

  /// See [ErrCode]; 0 when the radio gave none.
  final int code;
}

class SelfInfo extends RadioFrame {
  const SelfInfo._({
    required this.publicKey,
    required this.txPower,
    required this.maxTxPower,
    required this.lat,
    required this.lon,
    required this.multiAcks,
    required this.advertLocation,
    required this.telemetry,
    required this.manualAdd,
    required this.freqKhz,
    required this.bwHz,
    required this.sf,
    required this.cr,
    required this.name,
  });

  /// 64 hex, lower case.
  final String publicKey;
  final String name;
  final int txPower, maxTxPower, freqKhz, bwHz, sf, cr;
  final double lat, lon;

  /// Whether adverts carry the position: 0 no, 1 yes.
  final int advertLocation;

  /// Who may ask for telemetry, two bits each from the lowest: base, location,
  /// environment. 0 nobody, 1 contacts with the flag, 2 everyone.
  final int telemetry;
  final int multiAcks;

  /// Bit 0: new nodes wait for approval, except the types of the auto-add
  /// byte. The other bits are not ours.
  final int manualAdd;
}

class DeviceInfo extends RadioFrame {
  const DeviceInfo._({
    required this.protocol,
    required this.maxContacts,
    required this.maxChannels,
    required this.build,
    required this.model,
    required this.version,
    required this.pathHashSize,
    required this.clientRepeat,
    required this.hasOwnPin,
  });

  final int protocol;
  final int? maxContacts, maxChannels;
  final String build, model, version;

  /// Bytes per hop in the radio's own floods, 1 to 3.
  final int pathHashSize;

  /// Null: firmware that does not have it.
  final bool? clientRepeat;

  /// A Bluetooth PIN was set. The PIN itself never leaves the frame.
  final bool? hasOwnPin;
}

class DeviceTime extends RadioFrame {
  const DeviceTime(this.seconds);
  final int seconds;
}

class BatteryInfo extends RadioFrame {
  const BatteryInfo(this.millivolts, {this.usedKb, this.totalKb});
  final int millivolts;

  /// The radio's storage.
  final int? usedKb, totalKb;
}

class CoreStats extends RadioFrame {
  const CoreStats({required this.batteryMv, required this.uptimeS, this.errors, this.queue});
  final int batteryMv, uptimeS;

  /// Error flags, and packets waiting to be sent.
  final int? errors, queue;
}

class RadioStats extends RadioFrame {
  const RadioStats(
      {required this.noiseFloor, required this.lastRssi, required this.lastSnr, required this.txAirS, required this.rxAirS});
  final int noiseFloor, lastRssi, txAirS, rxAirS;
  final double lastSnr;
}

/// Counted since the radio started.
class PacketStats extends RadioFrame {
  const PacketStats({
    required this.received,
    required this.sent,
    required this.sentFlood,
    required this.sentDirect,
    required this.receivedFlood,
    required this.receivedDirect,
    this.receiveErrors,
  });
  final int received, sent, sentFlood, sentDirect, receivedFlood, receivedDirect;
  final int? receiveErrors;
}

class TelemetryPush extends RadioFrame {
  const TelemetryPush(this.keyPrefix, this.lpp);

  /// 12 hex: whose it is.
  final String keyPrefix;

  /// See [decodeLpp].
  final Uint8List lpp;
}

/// The answer to a trace: how well each hop heard the packet, and how well this
/// radio heard it come back.
class TraceData extends RadioFrame {
  const TraceData(this.tag, this.hops, this.snr);
  final int tag;
  final List<({String hash, double snr})> hops;
  final double snr;
}

/// The answer of another node to [Commands.ask]. Also one nobody asked for.
class BinaryReply extends RadioFrame {
  const BinaryReply(this.tag, this.data);
  final int tag;

  /// Padded with zeros by the encryption.
  final Uint8List data;
}

/// What the user may do on a node, in the words of mc-webui.
abstract final class NodeRole {
  static const admin = 'admin', readWrite = 'read_write', readOnly = 'read_only', guest = 'guest';

  /// A room drops a guest's post without a word, and takes all others.
  static bool canPost(String? role) => role == admin || role == readWrite || role == readOnly;
}

/// The answer of a node to [Commands.login].
class LoginReply extends RadioFrame {
  const LoginReply(this.keyPrefix, {required this.ok, this.legacy = 0, this.serverTs, this.acl, this.level});

  /// 12 hex: whose it is.
  final String keyPrefix;

  /// False: refused. Most nodes just do not answer then.
  final bool ok;

  /// 1 admin, 2 a room's guest, 0 anything else.
  final int legacy;

  /// The node's clock.
  final int? serverTs;

  /// Its rights byte; the lower two bits are the role. Null: older firmware.
  final int? acl;

  /// What the node's firmware can do (FIRMWARE_VER_LEVEL).
  final int? level;

  /// As mc-webui's `repeater_role`.
  String get repeaterRole => acl == null ? (legacy == 1 ? NodeRole.admin : NodeRole.guest) : roomRole;

  /// As mc-webui's `role_from_login`. Old firmware cannot tell read-only from
  /// read-write.
  String get roomRole => switch (acl) {
        final a? => const [NodeRole.guest, NodeRole.readOnly, NodeRole.readWrite, NodeRole.admin][a & 3],
        null => switch (legacy) { 1 => NodeRole.admin, 2 => NodeRole.guest, _ => NodeRole.readWrite },
      };
}

/// A node in direct range, found by [Commands.discover].
class DiscoverReply extends RadioFrame {
  const DiscoverReply(this.tag,
      {required this.type, required this.key, required this.snr, required this.rssi, required this.snrThere});
  final int tag, type;

  /// Hex: the first 8 bytes, or the whole key.
  final String key;

  /// How well we heard it, and it us.
  final double snr, snrThere;
  final int rssi;
}

class ChannelInfo extends RadioFrame {
  const ChannelInfo(this.slot, this.name, this.secret);
  final int slot;
  final String name;

  /// 16 bytes. Goes to secure storage only.
  final Uint8List secret;

  /// An empty slot is all zeros.
  bool get isEmpty => name.isEmpty && secret.every((b) => b == 0);

  @override
  String toString() => 'ChannelInfo($slot, <redacted>)';
}

/// The region of what has none of its own.
class DefaultScope extends RadioFrame {
  const DefaultScope(this.name, this.key);

  /// Null: none.
  final String? name;
  final List<int> key;

  @override
  String toString() => 'DefaultScope(<redacted>)';
}

class AutoAddConfig extends RadioFrame {
  const AutoAddConfig(this.config, this.maxHops);

  /// See [AutoAddBit].
  final int config;

  /// 0 no limit, n up to n - 1 hops.
  final int maxHops;
}

/// The radio takes data to sign.
class SignStarted extends RadioFrame {
  const SignStarted();
}

class Signature extends RadioFrame {
  const Signature(this.bytes);

  /// 64 bytes, Ed25519.
  final Uint8List bytes;

  @override
  String toString() => 'Signature(<redacted>)';
}

/// The radio's identity.
class PrivateKey extends RadioFrame {
  const PrivateKey(this.bytes);

  /// 64 bytes, as the firmware keeps it.
  final Uint8List bytes;

  @override
  String toString() => 'PrivateKey(<redacted>)';
}

/// What the radio's own console says to a line.
class CliReply extends RadioFrame {
  const CliReply(this.text, {this.cut = false});
  final String text;

  /// The end was lost on the way to the app.
  final bool cut;

  @override
  String toString() => 'CliReply(<redacted>)';
}

class SentReply extends RadioFrame {
  const SentReply({required this.flood, required this.ack, required this.timeoutMs});
  final bool flood;

  /// The code the receiver will answer with; 0: no answer is expected.
  final int ack;

  /// The radio's estimate of how long the answer may take.
  final int timeoutMs;
}

/// A contact as the radio stores it.
class RadioContact {
  const RadioContact({
    required this.publicKey,
    required this.name,
    required this.type,
    this.flags = 0,
    this.outPathLen,
    this.path = '',
    this.lastAdvert = 0,
    this.lat = 0,
    this.lon = 0,
    this.lastMod = 0,
  });

  factory RadioContact._of(Uint8List f, ByteData b) {
    final raw = f[35];
    // 0xFF: no path known, the radio floods. Reserved sizes are taken as none.
    final len = raw == 0xFF || raw >> 6 == 3 ? null : PathLen.of(raw);
    return RadioContact(
      publicKey: toHex(f.sublist(1, 33)),
      type: f[33],
      flags: f[34],
      outPathLen: len,
      path: len == null ? '' : toHex(f.sublist(36, 36 + len.byteLength)),
      name: _cstr(f, 100, 32),
      lastAdvert: b.getUint32(132, Endian.little),
      lat: b.getInt32(136, Endian.little) / 1e6,
      lon: b.getInt32(140, Endian.little) / 1e6,
      lastMod: b.getUint32(144, Endian.little),
    );
  }

  RadioContact copyWith({String? name, int? type, int? flags, PathLen? outPathLen, String? path, bool noPath = false}) =>
      RadioContact(
        publicKey: publicKey,
        name: name ?? this.name,
        type: type ?? this.type,
        flags: flags ?? this.flags,
        outPathLen: noPath ? null : (outPathLen ?? this.outPathLen),
        path: noPath ? '' : (path ?? this.path),
        lastAdvert: lastAdvert,
        lat: lat,
        lon: lon,
        lastMod: lastMod,
      );

  final String publicKey, name;
  final int type, flags;

  /// Null: no path, the radio floods.
  final PathLen? outPathLen;

  /// Hex; '' for a direct neighbour and when there is no path.
  final String path;

  /// The contact's own clock.
  final int lastAdvert;
  final double lat, lon;

  /// The radio's clock at the last change.
  final int lastMod;
}

class ContactsStart extends RadioFrame {
  const ContactsStart(this.total);

  /// Every contact on the radio, also when only changes were asked for.
  final int total;
}

class ContactFrame extends RadioFrame {
  const ContactFrame._(this.contact);
  final RadioContact contact;
}

class EndOfContacts extends RadioFrame {
  const EndOfContacts(this.lastMod);

  /// The newest change sent; 0 when there was none.
  final int lastMod;
}

/// What SYNC_NEXT_MESSAGE is answered with.
sealed class QueueReply extends RadioFrame {
  const QueueReply();
}

class NoMoreMessages extends QueueReply {
  const NoMoreMessages();
}

/// A message taken out of the radio's queue: this app has the only copy.
sealed class QueuedMessage extends QueueReply {
  const QueuedMessage();
}

/// The common part of [DirectMessage] and [ChannelMessage].
sealed class TextMessage extends QueuedMessage {
  const TextMessage({
    required this.snr,
    required this.pathLen,
    required this.txtType,
    required this.senderTs,
    required this.text,
    required this.cut,
  });

  /// Null in the format from before DEVICE_QUERY (a rebooted radio).
  final double? snr;
  final PathLen pathLen;
  final int txtType, senderTs;
  final String text;

  /// The end of the text is missing.
  final bool cut;
}

class DirectMessage extends TextMessage {
  const DirectMessage({
    required this.senderPrefix,
    this.author,
    required super.snr,
    required super.pathLen,
    required super.txtType,
    required super.senderTs,
    required super.text,
    super.cut = false,
  });

  /// 12 hex.
  final String senderPrefix;

  /// The first 8 hex of a room post's author.
  final String? author;
}

class ChannelMessage extends TextMessage {
  const ChannelMessage({
    required this.slot,
    required super.snr,
    required super.pathLen,
    required super.txtType,
    required super.senderTs,
    required super.text,
    super.cut = false,
  });

  final int slot;

  /// "sender: message", split as mc-webui does it. No colon: no sender.
  (String?, String) get senderAndText {
    final i = text.indexOf(':');
    if (i < 0) return (null, text);
    return (text.substring(0, i).trim(), text.substring(i + 1).trim());
  }
}

/// Binary data in a channel; the app has no use for it yet.
class ChannelDataMessage extends QueuedMessage {
  const ChannelDataMessage({required this.slot, required this.dataType});
  final int slot, dataType;
}

// ---- sent by the radio on its own

class MessageWaiting extends RadioFrame {
  const MessageWaiting();
}

class SendConfirmed extends RadioFrame {
  const SendConfirmed(this.ack, this.tripMs);
  final int ack, tripMs;
}

class AdvertPush extends RadioFrame {
  const AdvertPush(this.publicKey);
  final String publicKey;
}

/// A node heard for the first time. It may not be on the radio (manual
/// approval).
class NewAdvertPush extends RadioFrame {
  const NewAdvertPush(this.contact);
  final RadioContact contact;
}

class PathUpdatedPush extends RadioFrame {
  const PathUpdatedPush(this.publicKey);
  final String publicKey;
}

/// The radio made room by dropping this contact.
class ContactDeletedPush extends RadioFrame {
  const ContactDeletedPush(this.publicKey);
  final String publicKey;
}

class ContactsFullPush extends RadioFrame {
  const ContactsFullPush();
}

/// A packet as it was heard, before the radio did anything with it. Packets
/// over [maxLoggedPacket] bytes are never reported.
class RxLog extends RadioFrame {
  const RxLog(this.snr, this.rssi, this.raw, {this.cut = false});
  final double snr;
  final int rssi;
  final Uint8List raw;

  /// The end was lost on the way to the app: its hash is wrong.
  final bool cut;
}
