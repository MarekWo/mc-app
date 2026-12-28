// A radio that behaves like firmware 1.19 as far as this package uses it:
// the message queue with its size and drop rule, both message formats, one
// client, contact listing, lost replies, a reboot, cut BLE frames.
import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' show sha512;

import 'codes.dart';
import 'crypto.dart';
import 'cut_frames.dart';
import 'frames.dart';
import 'hex.dart';
import 'packet.dart';
import 'regions.dart';
import 'transport.dart';

/// Something the radio put on air.
class SimSent {
  const SimSent({this.slot, this.recipient, required this.timestamp, this.attempt = 0, required this.text, this.ack = 0, this.scope});

  /// Set for a channel message.
  final int? slot;

  /// The contact's public key, for a direct message.
  final String? recipient;
  final int timestamp, attempt;
  final String text;
  final int ack;

  /// The key of the region it went into; null: none.
  final Uint8List? scope;
}

/// A node the radio can ask, or that hears it directly.
class SimNode {
  SimNode(this.key, {this.type = 2, this.snr = 5, this.snrThere = 6, this.answer});
  final String key;
  final int type;
  final double snr, snrThere;

  /// Its answer to a request; null: silence.
  List<int>? Function(Uint8List request)? answer;
}

/// A repeater that lets in with a password and then answers requests.
class SimRepeater extends SimNode {
  SimRepeater(super.key, {this.password = 'admin', this.guestPassword = '', super.answer}) : super(type: 2);
  String password, guestPassword;
  int? acl;
  int lastTimestamp = 0;
  bool silent = false;

  /// What an admin's console line gets; null: nothing.
  String? Function(String line)? console;

  /// Every line that came, also those not run.
  final lines = <String>[];

  /// Its answer to a question without a login: the type and the way back (its
  /// length byte, then the hops).
  List<int>? Function(int type, List<int> path)? anonymous;

  bool login(String given, int timestamp) {
    if (silent) return false;
    if (given.isEmpty && acl != null) return true;
    final rights = given == password ? 3 : (given == guestPassword ? 0 : null);
    if (rights == null || timestamp <= lastTimestamp) return false;
    acl = rights;
    lastTimestamp = timestamp;
    return true;
  }
}

/// A room server with the rules of simple_room_server for one client, the radio.
class SimRoom extends SimNode {
  SimRoom(super.key, {this.password = 'admin', this.guestPassword = 'room', this.allowReadOnly = false, this.clock})
      : super(type: 3);
  String password, guestPassword;
  bool allowReadOnly;

  /// Unix seconds; null: the same as the radio's.
  int Function()? clock;

  /// Switched off or out of range.
  bool silent = false;

  /// The rights it remembers; null: it does not know the radio.
  int? acl;

  /// The newest time the radio gave it: nothing older is taken.
  int lastTimestamp = 0;
  final posts = <String>[];

  /// False: no answer.
  bool login(String given, int timestamp) {
    if (silent) return false;
    if (given.isEmpty && acl != null) return true;
    final rights = given == password ? 3 : (given == guestPassword ? 2 : (allowReadOnly ? 0 : null));
    if (rights == null || timestamp <= lastTimestamp) return false;
    acl = rights;
    lastTimestamp = timestamp;
    return true;
  }

  /// Whether it acknowledges the post.
  bool post(String text, int timestamp) {
    final rights = acl;
    if (silent || rights == null || timestamp < lastTimestamp) return false;
    final repeat = timestamp == lastTimestamp;
    lastTimestamp = timestamp;
    if (rights & 3 == 0) return false;
    if (!repeat) posts.add(text);
    return true;
  }
}

class SimRadio {
  SimRadio({
    String? publicKey,
    this.name = 'Sim',
    this.queueSize = 256,
    this.maxChannels = 8,
    this.maxContacts = 350,
    int Function()? clock,
  })  : publicKey = publicKey ?? 'ab' * 32,
        privateKey = Uint8List.fromList([...List.filled(32, 0x5e), ...fromHex(publicKey ?? 'ab' * 32)]),
        clock = clock ?? (() => DateTime.now().millisecondsSinceEpoch ~/ 1000);

  String publicKey;
  String name;

  /// No real one: its second half is the public key.
  Uint8List privateKey;

  /// Whether this build gives its key out and takes another.
  bool keyEnabled = true;

  /// What the console says to a line it does not know itself; null: nothing to
  /// add to `ver`, the name, `reboot`, `poweroff` and the Wi-Fi.
  String? Function(String line)? cli;

  /// Lines given to its console.
  final cliLines = <String>[];

  /// Its Wi-Fi: network, password, on. Null: a build without.
  (String, String, bool)? wifi;
  bool poweredOff = false;
  int factoryResets = 0;

  /// A reset over Wi-Fi: the link stays, and nobody is at its other end.
  bool resetKeepsLink = false;
  bool _gone = false;

  /// The version it says it speaks.
  int protocol = 14;

  /// OFFLINE_QUEUE_SIZE of the build: 256, 128 or 16.
  final int queueSize;
  final int maxChannels, maxContacts;

  /// The radio's clock, unix seconds.
  int Function() clock;

  /// Must never appear in a log.
  static const blePin = 246813;

  final channels = <int, (String, Uint8List)>{};
  final contacts = <String, RadioContact>{};
  final queue = <Uint8List>[];
  final sent = <SimSent>[];
  final commands = <int>[];

  /// Packets sent as they were given (SEND_RAW_PACKET).
  final rawSent = <Uint8List>[];

  /// The region set for the next sends, and the radio's default.
  Uint8List? scope;
  (String, Uint8List)? defaultScope;

  /// Commands an older firmware does not know.
  final unsupported = <int>{};

  /// Queued messages given up for newer ones.
  int droppedFromQueue = 0;

  /// Whether the receiver answers direct messages.
  bool answers = true;
  Duration answerAfter = const Duration(milliseconds: 20);

  /// Time between two contacts of a listing (60 ms over BLE on an ESP32).
  Duration contactEvery = Duration.zero;

  /// Reports SENT with this estimate.
  int sentTimeoutMs = 4000;

  /// Out of range or switched off: no link comes up.
  bool reachable = true;

  /// What the phone says while no link comes up.
  LinkTrouble? trouble;

  /// Returns true for a frame that gets lost on its way to the app.
  bool Function(Uint8List frame)? lose;

  /// Returns true for a command the radio never answers or carries out.
  bool Function(Uint8List frame)? ignore;

  /// manual_add_contacts, the auto-add byte and its hop limit.
  int manualAdd = 0, autoAdd = 0, autoAddMaxHops = 0;

  /// The radio's own settings, as SELF_INFO and DEVICE_INFO tell them.
  int lat = 50100000, lon = 19900000;
  int multiAcks = 0, advertLocation = 0, telemetryModes = 0;
  int freqKhz = 869618, bwHz = 62500, sf = 8, cr = 8, txPower = 22;
  bool clientRepeat = false;
  int hashMode = 0, pin = blePin;

  /// Own adverts put on air; true: a flood.
  final adverts = <bool>[];
  int reboots = 0;

  /// The answer to a request for its own telemetry: 4.1 V, 21.5 degrees.
  List<int> ownLpp = [1, 116, 0x01, 0x9A, 1, 103, 0, 215];

  /// Whether the signature of an imported advert is right; a wrong one is
  /// dropped without a word, as in the firmware.
  bool signatureOk = true;

  /// Contacts whose last advert was sent on (SHARE_CONTACT).
  final shared = <String>[];

  /// Signs with the radio's key. The default is no real signature.
  List<int> Function(Uint8List data) signer = (data) => sha512.convert(data).bytes;

  /// Nodes that answer questions, by public key.
  final nodes = <String, SimNode>{};
  void addNode(SimNode n) => nodes[n.key] = n;

  /// Questions sent to other nodes: whose key, what, and the region they went into.
  final asked = <(String, Uint8List, Uint8List?)>[];

  /// Logins sent: whose key, the password, and the region they went into.
  final logins = <(String, String, Uint8List?)>[];

  /// Contacts it was told to log out of.
  final logouts = <String>[];

  /// Added to the time since it started.
  Duration upFor = Duration.zero;

  /// Paths of traces (hex), and whether they come back.
  final traces = <String>[];
  bool traceComesBack = true;

  /// The tag of the last trace, discovery or question.
  int lastTag = 0;
  int _nextTag = 0x01020304;

  /// Null: nothing to sign was started.
  List<int>? _toSign;

  int _appVersion = 0;
  SimTransport? _client;
  bool _listing = false;
  DateTime _bootedAt = DateTime.now();

  bool get connected => _client != null;

  /// What the app said in DEVICE_QUERY since the last reboot.
  int get appVersion => _appVersion;

  void addChannel(int slot, String name, [Uint8List? secret]) =>
      channels[slot] = (name, secret ?? hashtagChannelKey(name));

  void addContact(RadioContact c) => contacts[c.publicKey] = c;

  /// The queue, the app's version and open listings are gone.
  void reboot() {
    queue.clear();
    _appVersion = 0;
    _toSign = null;
    _bootedAt = DateTime.now();
    upFor = Duration.zero;
    dropLink('reboot');
  }

  void dropLink([String why = 'lost']) => _client?._drop(why);

  // ---- received from the mesh

  /// [text] is "sender: message". Also reports the packet as heard.
  void receiveChannel(int slot, String text, {int? senderTs, int pathLen = 0x02, double snr = 5}) {
    final ts = senderTs ?? clock();
    if (pathLen != 0xFF) {
      hearPacket(PayloadType.grpTxt, channelTextPayload(channels[slot]!.$2, ts, text), snr: snr, path: [
        for (var i = 0; i < PathLen.of(pathLen).byteLength; i++) 0xA0 + i,
      ], hashSize: PathLen.of(pathLen).hashSize);
    }
    _enqueue([
      if (_appVersion >= 3) ...[Resp.channelMsgV3, (snr * 4).round() & 0xFF, 0, 0] else Resp.channelMsg,
      slot,
      pathLen,
      TxtType.plain,
      ..._u32(ts),
      ...utf8.encode(text),
    ]);
  }

  /// [packet]: its payload on air, reported as heard first (the real one is
  /// encrypted for the two sides). Null: not reported.
  void receiveDirect(String senderKey, String text,
      {int? senderTs, int pathLen = 0xFF, double snr = 5, String? author, List<int>? packet}) {
    if (packet != null) {
      final len = PathLen.of(pathLen);
      hearPacket(PayloadType.txtMsg, packet,
          snr: snr, path: [for (var i = 0; i < len.byteLength; i++) 0xA0 + i], hashSize: len.hashSize, direct: len.direct);
    }
    _enqueue([
      if (_appVersion >= 3) ...[Resp.contactMsgV3, (snr * 4).round() & 0xFF, 0, 0] else Resp.contactMsg,
      ...fromHex(senderKey).take(6),
      pathLen,
      author == null ? TxtType.plain : TxtType.signedPlain,
      ..._u32(senderTs ?? clock()),
      if (author != null) ...fromHex(author).take(4),
      ...utf8.encode(text),
    ]);
  }

  /// A packet heard, reported in the RX log; also one the radio drops as a
  /// repeat or cannot read. [scope]: the four bytes of a region.
  void hearPacket(int type, List<int> payload,
      {List<int> path = const [], int hashSize = 1, double snr = 5, int rssi = -90, bool direct = false, List<int>? scope}) {
    final raw = [
      (type << 2) |
          (direct
              ? RouteType.direct
              : scope == null
                  ? RouteType.flood
                  : RouteType.transportFlood),
      ...?scope,
      PathLen(path.length ~/ hashSize, hashSize).raw,
      ...path,
      ...payload,
    ];
    if (raw.length > maxLoggedPacket) return;
    _write([Push.logRx, (snr * 4).round() & 0xFF, rssi & 0xFF, ...raw]);
  }

  /// The last channel message of the app comes back from a repeater.
  void echoOwn({required List<int> path, int hashSize = 1, double snr = 5}) {
    final m = sent.lastWhere((s) => s.slot != null);
    final payload = channelTextPayload(channels[m.slot]!.$2, m.timestamp, '$name: ${m.text}');
    final scope = m.scope;
    hearPacket(PayloadType.grpTxt, payload,
        path: path,
        hashSize: hashSize,
        snr: snr,
        scope: scope == null ? null : [...transportCode(scope, PayloadType.grpTxt, payload), 0, 0]);
  }

  void _enqueue(List<int> frame) {
    final f = Uint8List.fromList(frame.take(maxFrameSize).toList());
    if (queue.length >= queueSize) {
      // The oldest channel message makes room; with none the new one is lost.
      final i = queue.indexWhere((q) => const {Resp.channelMsg, Resp.channelMsgV3, Resp.channelData}.contains(q[0]));
      droppedFromQueue++;
      if (i < 0) return;
      queue.removeAt(i);
    }
    queue.add(f);
    _write([Push.msgWaiting]);
  }

  /// A push of any code, also one no app knows.
  void push(List<int> frame) => _write(frame);

  // ---- the companion interface

  void _write(List<int> frame) {
    final f = Uint8List.fromList(frame);
    if (lose?.call(f) ?? false) return;
    _client?._fromRadio(f);
  }

  void _err(int code) => _write([Resp.err, code]);

  void _handle(Uint8List f) {
    commands.add(f[0]);
    if (_gone || (ignore?.call(f) ?? false)) return;
    if (unsupported.contains(f[0])) return _err(ErrCode.unsupportedCmd);
    final b = ByteData.sublistView(f);
    switch (f[0]) {
      case Cmd.appStart when f.length >= 8:
        _listing = false;
        _write([
          Resp.selfInfo, 1, txPower & 0xFF, 22,
          ...fromHex(publicKey),
          ..._i32(lat), ..._i32(lon),
          multiAcks, advertLocation, telemetryModes, manualAdd,
          ..._u32(freqKhz), ..._u32(bwHz), sf, cr,
          ...utf8.encode(name),
        ]);
      case Cmd.deviceQuery when f.length >= 2:
        _appVersion = f[1];
        _write([
          Resp.deviceInfo, protocol, maxContacts ~/ 2, maxChannels,
          ..._u32(pin),
          ..._pad('01 Dec 2026', 12), ..._pad('Simulated', 40), ..._pad('v1.19.0', 20),
          clientRepeat ? 1 : 0, hashMode,
        ]);
      case Cmd.getDeviceTime:
        _write([Resp.currTime, ..._u32(clock())]);
      case Cmd.getBattAndStorage:
        _write([Resp.battAndStorage, 0x10, 0x10, ..._u32(1), ..._u32(100)]);
      case Cmd.getStats when f[1] == 0:
        _write([
          Resp.stats, 0, 0x10, 0x10,
          ..._u32((DateTime.now().difference(_bootedAt) + upFor).inSeconds), 0, 0, 0,
        ]);
      case Cmd.getStats when f[1] == 1:
        _write([Resp.stats, 1, -110 & 0xFF, 0xFF, -90 & 0xFF, 22, ..._u32(60), ..._u32(300)]);
      case Cmd.getStats when f[1] == 2:
        _write([Resp.stats, 2, for (var i = 1; i <= 7; i++) ..._u32(i * 10)]);
      case Cmd.setDeviceTime when f.length >= 5:
        final to = b.getUint32(1, Endian.little), from = clock();
        if (to < from) return _err(ErrCode.illegalArg);
        final was = clock;
        clock = () => was() + to - from;
        _write([Resp.ok]);
      case Cmd.sendSelfAdvert:
        adverts.add(f.length > 1 && f[1] == 1);
        _write([Resp.ok]);
      case Cmd.setAdvertName when f.length >= 2:
        name = utf8.decode(f.sublist(1).take(31).toList(), allowMalformed: true);
        _write([Resp.ok]);
      case Cmd.setAdvertPosition when f.length >= 9:
        final la = b.getInt32(1, Endian.little), lo = b.getInt32(5, Endian.little);
        if (la.abs() > 90000000 || lo.abs() > 180000000) return _err(ErrCode.illegalArg);
        lat = la;
        lon = lo;
        _write([Resp.ok]);
      case Cmd.setRadioParams when f.length >= 11:
        final khz = b.getUint32(1, Endian.little), hz = b.getUint32(5, Endian.little);
        final repeat = f.length > 11 && f[11] != 0;
        if ((repeat && !const {433000, 869495, 918000}.contains(khz)) ||
            khz < 150000 || khz > 2500000 || hz < 7000 || hz > 500000 ||
            f[9] < 5 || f[9] > 12 || f[10] < 5 || f[10] > 8) {
          return _err(ErrCode.illegalArg);
        }
        freqKhz = khz;
        bwHz = hz;
        sf = f[9];
        cr = f[10];
        clientRepeat = repeat;
        _write([Resp.ok]);
      case Cmd.setTxPower:
        final p = b.getInt8(1);
        if (p < -9 || p > 22) return _err(ErrCode.illegalArg);
        txPower = p;
        _write([Resp.ok]);
      case Cmd.setPathHashMode when f.length >= 3 && f[1] == 0:
        if (f[2] >= 3) return _err(ErrCode.illegalArg);
        hashMode = f[2];
        _write([Resp.ok]);
      case Cmd.setDevicePin when f.length >= 5:
        final p = b.getUint32(1, Endian.little);
        if (p != 0 && (p < 100000 || p > 999999)) return _err(ErrCode.illegalArg);
        pin = p;
        _write([Resp.ok]);
      case Cmd.sendTelemetryReq when f.length == 4:
        _write([Push.telemetry, 0, ...fromHex(publicKey).take(6), ...ownLpp]);
      case Cmd.reboot when f.length == 7:
        reboots++;
        reboot();
      case Cmd.runCli when f.length >= 3 && protocol >= consoleProtocol:
        final line = utf8.decode(f.sublist(1), allowMalformed: true);
        cliLines.add(line);
        final said = _console(line);
        if (said != null) _write([Resp.cliReply, ...utf8.encode(said)]);
      case Cmd.exportPrivateKey:
        _write(keyEnabled ? [Resp.privateKey, ...privateKey] : [Resp.disabled]);
      case Cmd.importPrivateKey when f.length >= 65:
        if (!keyEnabled) return _write([Resp.disabled]);
        if (f[33] == 0 || f[33] == 0xFF) return _err(ErrCode.illegalArg);
        privateKey = f.sublist(1, 65);
        publicKey = toHex(f.sublist(33, 65));
        _write([Resp.ok]);
      case Cmd.factoryReset when f.length >= 6 && utf8.decode(f.sublist(1, 6)) == 'reset':
        factoryResets++;
        channels.clear();
        contacts.clear();
        publicKey = 'cd' * 32;
        name = 'cdcdcdcd';
        resetKeepsLink ? _gone = true : reboot();
      case Cmd.syncNextMessage:
        // Out of the queue before anyone knows whether the frame arrives.
        _write(queue.isEmpty ? [Resp.noMoreMessages] : queue.removeAt(0));
      case Cmd.getChannel:
        if (f[1] >= maxChannels) return _err(ErrCode.notFound);
        final c = channels[f[1]] ?? ('', Uint8List(16));
        _write([Resp.channelInfo, f[1], ..._pad(c.$1, 32), ...c.$2]);
      case Cmd.setChannel when f.length >= 50:
        if (f[1] >= maxChannels) return _err(ErrCode.notFound);
        final name = utf8.decode(f.sublist(2, 34).takeWhile((b) => b != 0).toList());
        name.isEmpty ? channels.remove(f[1]) : channels[f[1]] = (name, Uint8List.fromList(f.sublist(34, 50)));
        _write([Resp.ok]);
      case Cmd.addUpdateContact when f.length >= 144:
        final c = _contactFrom(f, b);
        if (!contacts.containsKey(c.publicKey) && contacts.length >= maxContacts) return _err(ErrCode.tableFull);
        contacts[c.publicKey] = c;
        _write([Resp.ok]);
      case Cmd.removeContact when f.length >= 33:
        contacts.remove(toHex(f.sublist(1, 33))) == null ? _err(ErrCode.notFound) : _write([Resp.ok]);
      case Cmd.resetPath when f.length >= 33:
        final c = contacts[toHex(f.sublist(1, 33))];
        if (c == null) return _err(ErrCode.notFound);
        contacts[c.publicKey] = c.copyWith(noPath: true);
        _write([Resp.ok]);
      case Cmd.shareContact when f.length >= 33:
        final key = toHex(f.sublist(1, 33));
        if (!contacts.containsKey(key)) return _err(ErrCode.notFound);
        shared.add(key);
        _write([Resp.ok]);
      case Cmd.importContact when f.length > 98:
        final a = AdvertInfo.parse(Uint8List.sublistView(f, 1));
        if (a == null) return _err(ErrCode.illegalArg);
        _write([Resp.ok]);
        // As if heard over the radio, a moment later.
        if (!signatureOk) return;
        Timer.run(() => hear(RadioContact(
            publicKey: a.publicKey, name: a.name, type: a.type, lastAdvert: a.timestamp, lat: a.lat, lon: a.lon)));
      case Cmd.getAutoAdd:
        _write([Resp.autoAddConfig, autoAdd, autoAddMaxHops]);
      case Cmd.setAutoAdd:
        autoAdd = f[1];
        if (f.length > 2) autoAddMaxHops = f[2];
        _write([Resp.ok]);
      case Cmd.setOtherParams:
        manualAdd = f[1];
        if (f.length >= 3) telemetryModes = f[2] & 0x3F;
        if (f.length >= 4) advertLocation = f[3];
        if (f.length >= 5) multiAcks = f[4];
        _write([Resp.ok]);
      case Cmd.getContactByKey:
        final c = contacts[toHex(f.sublist(1, 33))];
        c == null ? _err(ErrCode.notFound) : _write(_contact(Resp.contact, c));
      case Cmd.getContacts:
        if (_listing) return _err(ErrCode.badState);
        _listing = true;
        _write([Resp.contactsStart, ..._u32(contacts.length)]);
        unawaited(_list(f.length >= 5 ? b.getUint32(1, Endian.little) : 0, _client));
      case Cmd.setFloodScope when f.length >= 2 && f[1] == 0:
        final key = f.length >= 18 ? f.sublist(2, 18) : null;
        scope = key == null || key.every((b) => b == 0) ? null : key;
        _write([Resp.ok]);
      case Cmd.setDefaultFloodScope:
        if (f.length >= 48) {
          final name = utf8.decode(f.sublist(1, 32).takeWhile((b) => b != 0).toList());
          if (name.isEmpty) return _err(ErrCode.illegalArg);
          defaultScope = (name, f.sublist(32, 48));
        } else {
          defaultScope = null;
        }
        _write([Resp.ok]);
      case Cmd.getDefaultFloodScope:
        final d = defaultScope;
        _write([Resp.defaultFloodScope, if (d != null) ...[..._pad(d.$1, 31), ...d.$2]]);
      case Cmd.sendRawPacket when f.length >= 4:
        final raw = f.sublist(2);
        if (f.length > maxFrameSize || MeshPacket.parse(raw) == null) return _err(ErrCode.illegalArg);
        rawSent.add(raw);
        _write([Resp.ok]);
      case Cmd.signStart:
        _toSign = [];
        _write([Resp.signStart, 0, ..._u32(maxSignData)]);
      case Cmd.signData when f.length > 1:
        final d = _toSign;
        if (d == null) return _err(ErrCode.badState);
        if (d.length + f.length - 1 > maxSignData) return _err(ErrCode.tableFull);
        d.addAll(f.skip(1));
        _write([Resp.ok]);
      case Cmd.signFinish:
        final d = _toSign;
        if (d == null) return _err(ErrCode.badState);
        _toSign = null;
        _write([Resp.signature, ...signer(Uint8List.fromList(d))]);
      case Cmd.sendTxtMsg when f.length >= 14:
        final prefix = toHex(f.sublist(7, 13));
        final to = contacts.keys.where((k) => k.startsWith(prefix)).firstOrNull;
        if (to == null) return _err(ErrCode.notFound);
        final text = utf8.decode(f.sublist(13));
        if (f.length - 13 > maxTextBytes) return _err(ErrCode.tableFull);
        if (f[1] == TxtType.cliData) {
          _write([Resp.sent, contacts[to]!.outPathLen == null ? 1 : 0, ..._u32(0), ..._u32(sentTimeoutMs)]);
          final node = nodes[to];
          if (node is! SimRepeater) return;
          node.lines.add(text);
          final reply = node.silent || node.acl != 3 ? null : node.console?.call(text);
          if (reply != null) Timer(answerAfter, () => receiveCli(to, reply));
          return;
        }
        final ts = b.getUint32(3, Endian.little);
        final ack = expectedAck(fromHex(publicKey), ts, f[2], text);
        sent.add(SimSent(recipient: to, timestamp: ts, attempt: f[2], text: text, ack: ack, scope: scope ?? defaultScope?.$2));
        _write([Resp.sent, contacts[to]!.outPathLen == null ? 1 : 0, ..._u32(ack), ..._u32(sentTimeoutMs)]);
        final node = nodes[to];
        if (node is SimRoom ? node.post(text, ts) : answers) Timer(answerAfter, () => confirm(ack));
      case Cmd.sendChannelTxtMsg when f.length >= 7:
        // An empty slot is no error: it goes out with a key of zeros.
        if (f[2] >= maxChannels) return _err(ErrCode.notFound);
        sent.add(SimSent(slot: f[2], timestamp: b.getUint32(3, Endian.little), text: utf8.decode(f.sublist(7), allowMalformed: true), scope: scope ?? defaultScope?.$2));
        _write([Resp.ok]);
      case Cmd.sendTracePath when f.length > 10:
        final path = f.sublist(10), size = 1 << (f[9] & 3);
        if (path.length % size != 0 || path.length ~/ size > 64) return _err(ErrCode.illegalArg);
        lastTag = b.getUint32(1, Endian.little);
        traces.add(toHex(path));
        _write([Resp.sent, 0, ...f.sublist(1, 5), ..._u32(sentTimeoutMs)]);
        if (traceComesBack) Timer(answerAfter, () => traced(lastTag, path, size));
      case Cmd.sendControlData when f.length >= 7 && f[1] & 0x80 != 0:
        _write([Resp.ok]);
        final tag = lastTag = b.getUint32(3, Endian.little);
        for (final (i, n) in nodes.values.indexed) {
          if (f[2] & (1 << n.type) != 0) Timer(answerAfter * (i + 1), () => discovered(n, tag));
        }
      case Cmd.sendLogin when f.length >= 33:
        final key = toHex(f.sublist(1, 33)), password = utf8.decode(f.sublist(33), allowMalformed: true);
        if (!contacts.containsKey(key)) return _err(ErrCode.notFound);
        logins.add((key, password, scope ?? defaultScope?.$2));
        _write([Resp.sent, contacts[key]!.outPathLen == null ? 1 : 0, ...f.sublist(1, 5), ..._u32(sentTimeoutMs)]);
        final node = nodes[key];
        if (node is SimRoom && node.login(password, clock())) Timer(answerAfter, () => loggedIn(node));
        if (node is SimRepeater && node.login(password, clock())) Timer(answerAfter, () => _loggedIn(key, node.acl!, clock()));
      case Cmd.sendAnonReq when f.length >= 35:
        final key = toHex(f.sublist(1, 33)), node = nodes[key], tag = lastTag = _nextTag++;
        // The firmware adds a contact of its own for a key it does not know.
        if (!contacts.containsKey(key)) contacts[key] = RadioContact(publicKey: key, name: '', type: 0);
        asked.add((key, f.sublist(33), scope ?? defaultScope?.$2));
        final direct = contacts[key]!.outPathLen != null;
        _write([Resp.sent, direct ? 0 : 1, ..._u32(tag), ..._u32(sentTimeoutMs)]);
        final answer = direct && node is SimRepeater ? node.anonymous?.call(f[33], f.sublist(34)) : null;
        if (answer != null) Timer(answerAfter, () => answered(tag, answer));
      case Cmd.logout when f.length >= 33:
        logouts.add(toHex(f.sublist(1, 33)));
        _write([Resp.ok]);
      case Cmd.sendBinaryReq when f.length >= 34:
        final key = toHex(f.sublist(1, 33)), request = f.sublist(33);
        if (!contacts.containsKey(key)) return _err(ErrCode.notFound);
        final tag = lastTag = _nextTag++;
        asked.add((key, request, scope ?? defaultScope?.$2));
        _write([Resp.sent, contacts[key]!.outPathLen == null ? 1 : 0, ..._u32(tag), ..._u32(sentTimeoutMs)]);
        final answer = nodes[key]?.answer?.call(request);
        if (answer != null) Timer(answerAfter, () => answered(tag, answer));
      default:
        _err(ErrCode.unsupportedCmd);
    }
  }

  /// As `MyMesh::handleCommand`; null: it never answers.
  String? _console(String line) {
    if (line == 'reboot') {
      reboots++;
      reboot();
      return null;
    }
    if (line == 'poweroff' || line == 'shutdown') {
      poweredOff = true;
      reachable = false;
      reboot();
      return null;
    }
    if (line == 'ver') return 'v1.19.0 (Build: 01 Dec 2026)';
    if (line == 'get name') return '> $name';
    if (line.startsWith('set name ')) {
      name = line.substring(9);
      return 'OK';
    }
    final w = wifi;
    if (w != null) {
      if (line == 'get wifi.ssid') return '> ${w.$1.isEmpty ? '(not set)' : w.$1}';
      if (line == 'get wifi.pwd') return '> ${w.$2}';
      if (line == 'get wifi.enabled') return '> ${w.$3 ? 1 : 0}';
      if (line == 'get wifi.status') return '> disconnected';
      if (line == 'get wifi.ip') return '> (not connected)';
      if (line.startsWith('set wifi.ssid ')) {
        wifi = (line.substring(14), w.$2, w.$3);
        return '> wifi.ssid is now ${line.substring(14)} (set wifi.pwd too, then reboot)';
      }
      if (line.startsWith('set wifi.pwd ')) {
        wifi = (w.$1, line.substring(13), w.$3);
        return '> wifi.pwd updated (reboot to apply)';
      }
      if (line.startsWith('set wifi.enabled ')) {
        final on = line.substring(17) == '1';
        wifi = (w.$1, w.$2, on);
        return '> wifi.enabled is now ${on ? 1 : 0} (reboot to apply)';
      }
    }
    return cli?.call(line) ?? 'Unknown command';
  }

  /// The answer to a login.
  void loggedIn(SimRoom n) => _loggedIn(n.key, n.acl!, (n.clock ?? clock)(), room: true);

  void _loggedIn(String key, int rights, int time, {bool room = false}) => _write([
        Push.loginSuccess, rights & 3 == 3 ? 1 : (rights == 0 && room ? 2 : 0), ...fromHex(key).take(6),
        ..._u32(time), rights, 2,
      ]);

  /// The answer of a node. The firmware also passes on one it has given up.
  void answered(int tag, List<int> data) => _write([Push.binaryResponse, 0, ..._u32(tag), ...data]);

  void traced(int tag, List<int> path, int size) {
    final hops = path.length ~/ size;
    final f = [
      Push.traceData, 0, path.length, const {1: 0, 2: 1, 4: 2, 8: 3}[size]!, ..._u32(tag), ..._u32(0),
      ...path, for (var i = 0; i < hops; i++) (20 - i * 6) & 0xFF, 18,
    ];
    if (f.length <= maxFrameSize) _write(f);
  }

  void discovered(SimNode n, int tag, {bool wholeKey = false}) => _write([
        Push.controlData, (n.snr * 4).round() & 0xFF, -90 & 0xFF, 0,
        ControlType.discoverResponse | n.type, (n.snrThere * 4).round() & 0xFF, ..._u32(tag),
        ...fromHex(n.key).take(wholeKey ? 32 : 8),
      ]);

  /// A text that is no message: the answer of a node to a command.
  void receiveCli(String senderKey, String text) => _enqueue([
        if (_appVersion >= 3) ...[Resp.contactMsgV3, 20, 0, 0] else Resp.contactMsg,
        ...fromHex(senderKey).take(6), 0xFF, TxtType.cliData, ..._u32(clock()), ...utf8.encode(text),
      ]);

  void confirm(int ack) => _write([Push.sendConfirmed, ..._u32(ack), ..._u32(answerAfter.inMilliseconds)]);

  Future<void> _list(int since, SimTransport? to) async {
    var last = 0;
    for (final c in contacts.values.toList()) {
      await Future<void>.delayed(contactEvery);
      if (!_listing || !identical(to, _client)) return;
      if (c.lastMod <= since) continue; // also a contact with 0 in a full listing
      _write(_contact(Resp.contact, c));
      if (c.lastMod > last) last = c.lastMod;
    }
    _listing = false;
    _write([Resp.endOfContacts, ..._u32(last)]);
  }

  RadioContact _contactFrom(Uint8List f, ByteData b) {
    final len = f[35] == 0xFF ? null : PathLen.of(f[35]);
    return RadioContact(
      publicKey: toHex(f.sublist(1, 33)),
      type: f[33],
      flags: f[34],
      outPathLen: len,
      path: len == null ? '' : toHex(f.sublist(36, 36 + len.byteLength)),
      name: utf8.decode(f.sublist(100, 132).takeWhile((b) => b != 0).toList()),
      lastAdvert: b.getUint32(132, Endian.little),
      lat: b.getInt32(136, Endian.little) / 1e6,
      lon: b.getInt32(140, Endian.little) / 1e6,
      lastMod: clock(),
    );
  }

  /// An advert from the mesh, with the firmware's rules for new nodes.
  void hear(RadioContact c, {int hops = 0}) {
    final old = contacts[c.publicKey];
    if (old == null) {
      final bit = switch (c.type) {
        1 => AutoAddBit.chat,
        2 => AutoAddBit.repeater,
        3 => AutoAddBit.room,
        4 => AutoAddBit.sensor,
        _ => 0,
      };
      final wanted = manualAdd & 1 == 0 || autoAdd & bit != 0;
      if (!wanted || (autoAddMaxHops > 0 && hops >= autoAddMaxHops)) return _write(_contact(Push.newAdvert, c));
      if (contacts.length >= maxContacts) {
        _write(_contact(Push.newAdvert, c));
        return _write([Push.contactsFull]);
      }
    }
    contacts[c.publicKey] = RadioContact(
        publicKey: c.publicKey, name: c.name, type: c.type, flags: old?.flags ?? 0, outPathLen: old?.outPathLen,
        path: old?.path ?? '', lastAdvert: c.lastAdvert, lat: c.lat, lon: c.lon, lastMod: clock());
    _write([Push.advert, ...fromHex(c.publicKey)]);
  }

  void advert(RadioContact c, {bool isNew = false}) =>
      _write(isNew ? _contact(Push.newAdvert, c) : [Push.advert, ...fromHex(c.publicKey)]);

  static List<int> _contact(int code, RadioContact c) => [
        code,
        ...fromHex(c.publicKey),
        c.type,
        c.flags,
        c.outPathLen?.raw ?? 0xFF,
        ...fromHex(c.path),
        ...List.filled(64 - c.path.length ~/ 2, 0),
        ..._pad(c.name, 32),
        ..._u32(c.lastAdvert),
        ..._i32((c.lat * 1e6).round()),
        ..._i32((c.lon * 1e6).round()),
        ..._u32(c.lastMod),
      ];

  static List<int> _u32(int v) => [v & 0xFF, (v >> 8) & 0xFF, (v >> 16) & 0xFF, (v >> 24) & 0xFF];
  static List<int> _i32(int v) => _u32(v & 0xFFFFFFFF);
  static List<int> _pad(String s, int n) {
    final b = utf8.encode(s).take(n - 1).toList();
    return [...b, ...List.filled(n - b.length, 0)];
  }
}

/// A link to a [SimRadio]. With [mtu] it behaves like BLE on an ESP32:
/// frames over [mtu] - 3 bytes arrive cut and can be read back.
class SimTransport extends RadioTransport {
  SimTransport(this.radio, {this.mtu, this.readBackWorks = true, this.retryEvery = const Duration(milliseconds: 20)});

  final SimRadio radio;
  final int? mtu;
  final bool readBackWorks;
  final Duration retryEvery;

  bool _up = false, _stopped = true;
  Timer? _retry;
  Uint8List? _characteristic;
  int resets = 0;
  late final _guard = CutFrameGuard(
    readBack: () async => readBackWorks ? _characteristic! : throw StateError('no read'),
    deliver: (f, {required cut}) => onEvent?.call(TransportFrame(f, cut: cut)),
  )..limit = (mtu ?? 1000) - 3;

  @override
  TransportKind get kind => mtu == null ? TransportKind.tcp : TransportKind.ble;
  @override
  bool get isUp => _up;

  @override
  Future<void> start() async {
    _stopped = false;
    _connect();
  }

  void _connect() {
    if (_stopped || _up) return;
    if (!radio.reachable) {
      if (radio.trouble case final t?) onEvent?.call(TransportStuck(t));
      _retry = Timer(retryEvery, _connect);
      return;
    }
    // A new client replaces the old one.
    radio._client?._drop('replaced');
    radio._client = this;
    radio._gone = false;
    _up = true;
    onEvent?.call(const TransportUp());
  }

  void _drop(String why) {
    if (!_up) return;
    _up = false;
    radio._client = null;
    _guard.flush();
    onEvent?.call(TransportDown(why));
    if (!_stopped && why != 'replaced') _retry = Timer(retryEvery, _connect);
  }

  void _fromRadio(Uint8List f) => Timer.run(() {
        if (!_up) return;
        _characteristic = f;
        _guard.add(f.length > _guard.limit ? f.sublist(0, _guard.limit) : f);
      });

  @override
  Future<void> send(Uint8List frame) async {
    if (!_up) throw StateError('down');
    if (frame.length > maxFrameSize) throw ArgumentError('frame length ${frame.length}');
    Timer.run(() {
      if (_up) radio._handle(frame);
    });
  }

  @override
  Future<void> reset(String why) async {
    resets++;
    _drop('reset: $why');
  }

  @override
  void kick(String why, {bool byUser = false}) {
    _retry?.cancel();
    _connect();
  }

  @override
  Future<void> stop() async {
    _stopped = true;
    _retry?.cancel();
    if (!_up) return;
    _up = false;
    radio._client = null;
  }
}

/// A signed advert as it is on air (the signature is not real).
Uint8List advertOf(String key, String name, {int type = 1, double? lat, double? lon}) {
  final pos = ByteData(8);
  if (lat != null) {
    pos
      ..setInt32(0, (lat * 1e6).round(), Endian.little)
      ..setInt32(4, (lon! * 1e6).round(), Endian.little);
  }
  return Uint8List.fromList([
    (PayloadType.advert << 2) | RouteType.flood, 0,
    ...fromHex(key), 1, 2, 3, 4, ...List.filled(64, 9),
    0x80 | type | (lat == null ? 0 : 0x10),
    if (lat != null) ...pos.buffer.asUint8List(),
    ...utf8.encode(name),
  ]);
}
