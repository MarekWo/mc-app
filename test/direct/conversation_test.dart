// A conversation with a simulated radio through the app's own MeshBackend: the
// real DirectBackend and engine, with two connections to one database file, as
// the UI and the service have them.
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:mc_app/core/backend/mesh_backend.dart';
import 'package:mc_app/core/log.dart';
import 'package:mc_app/features/direct/db/radio_db.dart';
import 'package:mc_app/features/direct/device_config.dart';
import 'package:mc_app/features/direct/device_link.dart';
import 'package:mc_app/features/direct/device_secrets.dart';
import 'package:mc_app/features/direct/device_session.dart';
import 'package:mc_app/features/direct/direct_backend.dart';
import 'package:mc_app/features/direct/engine/deadlines.dart';
import 'package:mc_app/features/direct/engine/engine_port.dart';
import 'package:mc_app/features/direct/engine/radio_engine.dart';
import 'package:mc_app/features/direct/link_trouble.dart';
import 'package:mc_app/features/direct/radio_probe.dart';
import 'package:mc_app/features/notifications/message_alert.dart';
import 'package:mc_protocol/mc_protocol.dart' show Cmd, LinkTrouble, PathLen, RadioContact, Resp, channelIdOf, hashtagChannelKey, toHex;
import 'package:mc_protocol/testing.dart';

final radioKey = 'ab' * 32;
final alice = 'a1' * 32;
final bob = 'b2' * 32;
final testChannel = 'c:${channelIdOf(secret: hashtagChannelKey('#test'))}';

class _Lines implements LogSink {
  final lines = <String>[];
  @override
  void write(String line) => lines.add(line);
}

/// A phone with the app: its files, and the two isolates as objects.
class Phone {
  Phone(this.radio);

  final SimRadio radio;
  final dir = Directory.systemTemp.createTempSync('mcapp_direct');
  final secrets = MemoryDeviceSecretStore();
  final alerts = <(MessageAlert, bool)>[];
  final _ports = EnginePort.pair();
  EnginePort get _uiPort => _ports.$1;
  EnginePort get _servicePort => _ports.$2;
  int _epoch = 0;

  /// The clock of the phone may be moved.
  Duration ahead = Duration.zero;
  DateTime now() => DateTime.now().add(ahead);

  DeviceLink? service;
  EngineHost? _host;
  DeviceSession? _ui;
  MeshBackend get app => _ui!.mesh;
  DirectBackend get backend => _ui!.backend;

  /// Added to the service's clock.
  Duration serviceAhead = Duration.zero;

  void startService({DeviceConfig? device, Duration? commandTimeout, SimTransport Function()? transport}) {
    final host = _host = EngineHost(_servicePort, epoch: '${_epoch++}');
    service = DeviceLink(
      device: device ?? DeviceConfig(publicKey: radioKey, name: 'Sim', addresses: const [TcpAddress('x', 1)], connect: true),
      db: RadioDb.openHere(dir, device?.publicKey ?? radioKey),
      host: host,
      secrets: secrets,
      onStateChanged: () {},
      onAlert: (a, {required live}) async => alerts.add((a, live)),
      transport: (_, _) => transport?.call() ?? SimTransport(radio),
      commandTimeout: commandTimeout ?? const Duration(seconds: 5),
      clock: () => DateTime.now().add(serviceAhead),
      answerMargin: const Duration(milliseconds: 300),
    )..start();
  }

  Future<void> stopService() async {
    await service?.stop();
    await _host?.dispose();
    service = null;
  }

  Future<void> openApp() async {
    _ui = DeviceSession(DirectBackend(publicKey: radioKey, db: RadioDb.openHere(dir, radioKey), port: _uiPort, clock: now));
    await _ui!.start(serviceMode: service != null);
  }

  Future<void> closeApp() async {
    await _ui?.dispose();
    _ui = null;
  }

  Future<void> dispose() async {
    await closeApp();
    await stopService();
    dir.deleteSync(recursive: true);
  }

  Future<void> live() => app.watchStatus().firstWhere((s) => s.link == LinkState.live && !s.syncing).timeout(const Duration(seconds: 5));

  /// Waits until the messages of [conv] fulfil [ok] on the screen.
  Future<List<ChatMessage>> messages(String conv, bool Function(List<ChatMessage> m) ok) =>
      app.watchMessages(conv).firstWhere(ok).timeout(const Duration(seconds: 5));

  Future<OutgoingMessage> outgoing(String conv, OutgoingState state) async =>
      (await app.watchOutgoing(conv).firstWhere((l) => l.any((o) => o.state == state)).timeout(const Duration(seconds: 5)))
          .firstWhere((o) => o.state == state);
}

/// An address where another radio may answer later.
class _Swap extends SimTransport {
  _Swap(this._at) : super(_at());
  final SimRadio Function() _at;
  @override
  SimRadio get radio => _at();
}

SimRadio newRadio() => SimRadio(publicKey: radioKey, name: 'Marek')
  ..addChannel(0, '#test')
  ..addContact(RadioContact(publicKey: alice, name: 'Alice', type: 1, flags: 1, lastMod: 100, outPathLen: const PathLen(2, 1), path: 'a1b2'));

/// Waits for something no stream tells; a fixed delay fails on a busy machine.
Future<void> until(bool Function() ok) async {
  final end = DateTime.now().add(const Duration(seconds: 5));
  while (!ok()) {
    if (DateTime.now().isAfter(end)) fail('did not happen in 5 s');
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
}

Iterable<String> texts(List<ChatMessage> l) => l.map((m) => m.text);

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SimRadio radio;
  late Phone phone;
  late _Lines log;

  setUp(() {
    radio = newRadio();
    phone = Phone(radio);
    Log.sink = log = _Lines();
  });
  tearDown(() async {
    await phone.dispose();
    Log.sink = null;
    // Rules of every run: no PIN, no channel key, no text in the log.
    final all = log.lines.join('\n');
    expect(all, isNot(contains('${SimRadio.blePin}')));
    expect(all, isNot(contains(toHex(hashtagChannelKey('#test')))));
    expect(all, isNot(contains('hello')));
  });

  test('the whole conversation: connect, queue, send, lose the link, reconnect, restart', () async {
    // While the phone was away. The radio was not asked for its version since
    // its start, so these are in the old format.
    radio.receiveChannel(0, 'Ola: hello 1');
    radio.receiveDirect(alice, 'hello dm 1');
    phone.startService();
    await phone.openApp();
    await phone.live();

    var ch = await phone.messages(testChannel, (m) => m.length == 1);
    expect((ch.single.id.startsWith('cm:'), ch.single.sender, ch.single.text, ch.single.own), (true, 'Ola', 'hello 1', false));
    final dm = await phone.messages('d:$alice', (m) => m.length == 1);
    expect((dm.single.id.startsWith('dm:'), dm.single.text), (true, 'hello dm 1'));
    var convs = await phone.app.watchConversations().first;
    expect({for (final c in convs) c.name: (c.kind, c.unreadCount, c.favorite)}, {
      '#test': (ConversationKind.channel, 1, false),
      'Alice': (ConversationKind.direct, 1, true),
    });
    final contact = (await phone.app.watchContacts().first).single;
    expect((contact.name, contact.path, contact.hops, contact.onDevice, contact.favourite), ('Alice', 'a1b2', 2, true, true));

    // Live, in the new format.
    radio.receiveChannel(0, 'Ola: hello 2', snr: 7.5, pathLen: 0x43);
    ch = await phone.messages(testChannel, (m) => m.length == 2);
    expect((ch.last.snr, ch.last.hops, ch.last.hashSize, ch.last.packetHash?.length), (7.5, 3, 2, 16));
    expect(phone.alerts.map((a) => (a.$1.title, a.$1.sender, a.$1.group, a.$2)),
        [('#test', 'Ola', true, false), ('Alice', 'Alice', false, false), ('#test', 'Ola', true, true)]);

    // Read markers.
    await phone.app.markRead(testChannel, ch.last.id);
    convs = await phone.app.watchConversations().firstWhere((l) => l.any((c) => c.name == '#test' && c.unreadCount == 0));

    // Send to both.
    await phone.app.send(testChannel, 'hello all');
    await phone.app.send('d:$alice', 'hello Alice');
    ch = await phone.messages(testChannel, (m) => m.length == 3);
    expect((ch.last.own, ch.last.text, ch.last.sender), (true, 'hello all', 'Marek'));
    final own = (await phone.messages('d:$alice', (m) => m.length == 2 && m.last.deliveryStatus == 'delivered')).last;
    expect((own.own, own.text, own.deliveryAttempt, own.deliveryMaxAttempts), (true, 'hello Alice', 1, 1));
    expect(radio.sent.map((s) => (s.slot, s.recipient, s.text)), [(0, null, 'hello all'), (null, alice, 'hello Alice')]);
    expect(await phone.app.watchOutgoing(testChannel).first, isEmpty);

    // The link is lost; a send waits, messages wait on the radio.
    radio.reachable = false;
    radio.dropLink();
    await phone.app.watchStatus().firstWhere((s) => s.link == LinkState.connecting);
    await phone.app.send(testChannel, 'hello later');
    expect((await phone.outgoing(testChannel, OutgoingState.sending)).text, 'hello later');
    radio.receiveChannel(0, 'Ola: hello 3');
    expect(texts(await phone.app.watchMessages(testChannel).first), isNot(contains('hello 3')));

    radio.reachable = true;
    await phone.live();
    ch = await phone.messages(testChannel, (m) => m.length == 5);
    expect(texts(ch).toSet(), {'hello 1', 'hello 2', 'hello all', 'hello 3', 'hello later'});
    expect(await phone.app.watchOutgoing(testChannel).first, isEmpty);

    // Everything is closed and opened again: without the radio first.
    final ids = [for (final m in ch) m.id];
    await phone.closeApp();
    await phone.stopService();
    radio.receiveDirect(alice, 'hello dm 2');
    await phone.openApp();
    expect([for (final m in await phone.app.watchMessages(testChannel).first) m.id], ids);
    expect((await phone.app.watchStatus().first).link, LinkState.offline);
    phone.startService();
    await phone.live();
    await phone.messages('d:$alice', (m) => texts(m).contains('hello dm 2'));
    expect(radio.queue, isEmpty);
    // Nothing was sent twice.
    expect(radio.sent.map((s) => s.text), ['hello all', 'hello Alice', 'hello later']);
    // The channel key is where it belongs.
    expect(phone.secrets.keys.values, [toHex(hashtagChannelKey('#test'))]);
    // Nowhere on disk: the database, its -wal and -shm, as text or as bytes.
    final key = hashtagChannelKey('#test');
    final files = phone.dir.listSync().whereType<File>().toList();
    expect(files, isNotEmpty);
    for (final f in files) {
      final raw = latin1.decode(f.readAsBytesSync());
      expect(raw.contains(toHex(key)) || raw.contains(latin1.decode(key)), isFalse, reason: f.path);
    }
  });

  test('the service works with no UI; the UI attaches to a running one', () async {
    phone.startService();
    await until(() => phone.service!.engine.link == EngineLink.live);
    radio.receiveChannel(0, 'Ola: hello');
    await until(() => phone.alerts.isNotEmpty);
    expect(phone.alerts.single.$2, isTrue);
    await phone.openApp();
    await phone.live();
    expect(texts(await phone.app.watchMessages(testChannel).first), ['hello']);
    // The UI goes and comes back; the link does not notice.
    await phone.closeApp();
    radio.receiveChannel(0, 'Ola: hello again');
    await Future<void>.delayed(const Duration(milliseconds: 100));
    await phone.openApp();
    expect(await phone.app.watchMessages(testChannel).first, hasLength(2));
    expect(radio.commands.where((c) => c == Cmd.appStart), hasLength(1));
  });

  test('a message is stored before the next is asked for', () async {
    for (var i = 0; i < 20; i++) {
      radio.receiveChannel(0, 'Ola: hello $i', senderTs: 1000 + i);
    }
    // The link dies in the middle of the queue, again and again.
    var n = 0;
    radio.ignore = (f) {
      if (f[0] == Cmd.syncNextMessage && ++n % 6 == 0) {
        radio.dropLink();
        return true;
      }
      return false;
    };
    phone.startService();
    await phone.openApp();
    final m = await phone.messages(testChannel, (m) => m.length == 20);
    expect(texts(m), [for (var i = 0; i < 20; i++) 'hello $i']);
  });

  test('a lost answer: the send is "unknown" and is not repeated by itself', () async {
    phone.startService();
    await phone.openApp();
    await phone.live();
    radio.lose = (f) => f[0] == Resp.ok;
    await phone.app.send(testChannel, 'hello?');
    await Future<void>.delayed(const Duration(milliseconds: 100));
    radio.lose = null;
    radio.dropLink();
    final o = await phone.outgoing(testChannel, OutgoingState.unknown);
    expect(o.error, 'radio_timeout');
    await phone.live();
    expect(radio.sent, hasLength(1));
    await phone.app.retryOutgoing(o.clientId); // the user decides
    await phone.messages(testChannel, (m) => m.length == 1);
    expect(radio.sent, hasLength(2));
  });

  test('a send taken by a run that died is "unknown" after the restart', () async {
    await phone.openApp();
    await phone.app.send(testChannel, 'hello');
    await phone.backend.db.moveOutbox((await phone.outgoing(testChannel, OutgoingState.sending)).clientId,
        from: {OutboxState.waiting}, to: OutboxState.taken);
    phone.startService();
    await phone.outgoing(testChannel, OutgoingState.unknown);
    await phone.live();
    expect(radio.sent, isEmpty);
  });

  test('a refused send says why; discard removes it', () async {
    phone.startService();
    await phone.openApp();
    await phone.live();
    await phone.app.send('d:$bob', 'hello Bob');
    final o = await phone.outgoing('d:$bob', OutgoingState.failed);
    expect(o.error, 'not_found');
    await phone.app.discardOutgoing(o.clientId);
    expect(await phone.app.watchOutgoing('d:$bob').first, isEmpty);
  });

  test('a send that waited too long is left to the user', () async {
    await phone.openApp();
    phone.ahead = const Duration(minutes: -3);
    await phone.app.send(testChannel, 'hello from before');
    phone.ahead = Duration.zero;
    phone.startService();
    final o = await phone.outgoing(testChannel, OutgoingState.stalled);
    await phone.live();
    expect(radio.sent, isEmpty);
    await phone.app.retryOutgoing(o.clientId);
    await phone.messages(testChannel, (m) => m.length == 1);
  });

  test('two equal messages in one second are two packets', () async {
    phone.startService();
    await phone.openApp();
    await phone.live();
    await phone.app.send(testChannel, 'hello');
    await phone.app.send(testChannel, 'hello');
    final m = await phone.messages(testChannel, (m) => m.length == 2);
    expect(radio.sent[1].timestamp, greaterThan(radio.sent[0].timestamp));
    expect(m[0].packetHash, isNot(m[1].packetHash));
    // An own message that comes back is not a new one.
    radio.receiveChannel(0, 'Marek: hello', senderTs: radio.sent[0].timestamp);
    radio.receiveChannel(0, 'Ola: hello too');
    expect(await phone.messages(testChannel, (m) => texts(m).contains('hello too')), hasLength(3));
  });

  test('no answer from the contact: failed; a late answer still counts', () async {
    radio
      ..answers = false
      ..sentTimeoutMs = 0;
    phone.startService();
    await phone.openApp();
    await phone.live();
    await phone.app.send('d:$alice', 'hello');
    await phone.messages('d:$alice', (m) => m.singleOrNull?.deliveryStatus == 'failed');
    radio.confirm(radio.sent.single.ack);
    await phone.messages('d:$alice', (m) => m.singleOrNull?.deliveryStatus == 'delivered');
  });

  test('a delivery is decided after a restart too', () async {
    radio
      ..answers = false
      ..sentTimeoutMs = 0;
    phone.startService();
    await phone.openApp();
    await phone.live();
    await phone.app.send('d:$alice', 'hello');
    await phone.messages('d:$alice', (m) => m.singleOrNull?.deliveryStatus == 'pending');
    await phone.stopService();
    phone.startService();
    await phone.messages('d:$alice', (m) => m.singleOrNull?.deliveryStatus == 'failed');
  });

  test('a repeated DM is one message; an unknown sender moves to the contact', () async {
    phone.startService();
    await phone.openApp();
    await phone.live();
    radio.receiveDirect(bob, 'hello', senderTs: 5000);
    radio.receiveDirect(bob, 'hello', senderTs: 5000);
    radio.receiveDirect(alice, 'hello');
    await phone.messages('d:$alice', (m) => m.length == 1);
    expect(await phone.app.watchMessages('d:${bob.substring(0, 12)}').first, hasLength(1));
    final c = RadioContact(publicKey: bob, name: 'Bob', type: 1, lastMod: 200);
    radio
      ..addContact(c)
      ..advert(c, isNew: true);
    await phone.messages('d:$bob', (m) => m.length == 1);
    expect((await phone.app.watchConversations().first).map((c) => c.name).toSet(), {'Alice', 'Bob', '#test'});
  });

  test('contacts: changes only at the next connection; a deleted one is asked for before it goes', () async {
    radio.addContact(RadioContact(publicKey: bob, name: 'Bob', type: 2, lastMod: 0)); // never listed by the firmware
    phone.startService();
    await phone.openApp();
    await phone.live();
    expect((await phone.app.watchContacts().first).map((c) => c.name), ['Alice']);
    radio.advert(radio.contacts[bob]!);
    await phone.app.watchContacts().firstWhere((l) => l.length == 2);
    // A full read again (a day later): Bob is not listed but there, Alice is gone.
    radio.contacts.remove(alice);
    await phone.backend.db.setMeta('contacts_full_at', 0);
    radio.dropLink();
    await phone.app.watchContacts().firstWhere((l) => l.any((c) => c.name == 'Alice' && !c.onDevice)).timeout(const Duration(seconds: 5));
    expect((await phone.app.watchContact(bob).first)!.onDevice, isTrue);
  });

  test('acknowledgements do not wait for a long contact list', () async {
    radio.contactEvery = const Duration(milliseconds: 5);
    for (var i = 0; i < 100; i++) {
      radio.addContact(RadioContact(publicKey: i.toRadixString(16).padLeft(64, '0'), name: 'N$i', type: 1, lastMod: 1));
    }
    phone.startService();
    await phone.openApp();
    // In the list phase: linked, syncing, the outbox served.
    await phone.app.send('d:$alice', 'hello');
    await phone.messages('d:$alice', (m) => m.singleOrNull?.deliveryStatus == 'delivered');
    expect((await phone.app.watchStatus().first).syncing, isTrue);
    await phone.live();
    expect(await phone.app.watchContacts().first, hasLength(101));
  });

  test('another radio at the address: nothing is read or stored', () async {
    phone.startService(device: DeviceConfig(publicKey: 'cd' * 32, name: 'Other', addresses: const [TcpAddress('x', 1)], connect: true));
    radio.receiveChannel(0, 'Ola: hello');
    await Future<void>.delayed(const Duration(milliseconds: 200));
    expect(phone.service!.engine.link, EngineLink.wrongRadio);
    expect(radio.queue, hasLength(1));
    expect(radio.connected, isFalse);
  });

  test('not supported and not reachable are told apart', () async {
    await phone.openApp();
    expect(phone.app.capabilities.of(Cap.search), CapState.no);
    await expectLater(phone.app.rebootRadio(), throwsA(isA<ActionFailed>().having((e) => e.isNotSupported, 'notSupported', isTrue)));
    // A service without this radio answers at once.
    final host = EngineHost(phone._servicePort);
    await phone.app.refresh();
    final s = await phone.app.watchStatus().first;
    expect(s.lastSyncError, 'radio_offline');
    expect(ActionFailed(s.lastSyncError!).isNotReachable, isTrue);
    await host.dispose();
  });

  test('a call open when the service starts anew ends at once, maybe done', () async {
    final (ui, service) = EnginePort.pair();
    final c = EngineClient(ui, radioKey, onLink: (_, _) {}, onChanged: (_) {});
    service.send({'kind': 'hello', 'epoch': '1'});
    await pumpEventQueue();
    final call = expectLater(c.call('x', write: true), throwsA(isA<ActionFailed>().having((e) => (e.code, e.maybeDone), 'code', ('radio_offline', true))));
    service.send({'kind': 'hello', 'epoch': '2'});
    await call;
    await c.dispose();
  });

  test('limits and the own radio come from the last session, also offline', () async {
    phone.startService();
    await phone.openApp();
    await phone.live();
    await phone.stopService();
    expect(((await phone.app.sendLimits())!.channelMax, (await phone.app.sendLimits())!.dmMax), (153, 158));
    final own = (await phone.app.ownRadio())!;
    expect((own.publicKey, own.name, own.hasPosition), (radioKey, 'Marek', true));
  });

  test('drafts', () async {
    await phone.openApp();
    await phone.app.saveDraft(testChannel, 'szkic');
    expect(await phone.app.watchDrafts().first, {testChannel: 'szkic'});
    await phone.app.saveDraft(testChannel, ' ');
    expect(await phone.app.draft(testChannel), isNull);
  });

  test('a radio that went silent is noticed by the heartbeat', () async {
    phone.startService(commandTimeout: const Duration(milliseconds: 50));
    await phone.openApp();
    await phone.live();
    radio.ignore = (_) => true; // no frame, and no sign that the link is gone
    phone.serviceAhead = const Duration(minutes: 2);
    phone.service!.heartbeat();
    await phone.app.watchStatus().firstWhere((s) => s.syncing || s.link == LinkState.connecting).timeout(const Duration(seconds: 5));
    radio.ignore = null;
    await phone.live();
  });

  test('a message that cannot be stored waits in memory; no other is taken; its text is not logged', () async {
    phone.startService();
    await phone.openApp();
    await phone.live();
    await phone.backend.db.customStatement(
        "CREATE TRIGGER full BEFORE INSERT ON messages BEGIN SELECT RAISE(ABORT, 'disk full'); END");
    radio.receiveChannel(0, 'Ola: hello 1');
    radio.receiveChannel(0, 'Ola: hello 2');
    await Future<void>.delayed(const Duration(milliseconds: 200));
    expect(radio.queue, hasLength(1));
    expect(log.lines.where((l) => l.contains('write_failed')), isNotEmpty);
    await phone.backend.db.customStatement('DROP TRIGGER full');
    expect(texts(await phone.messages(testChannel, (m) => m.length == 2)), ['hello 1', 'hello 2']);
  });

  test('a message whose answer came late is kept, and stored before the next', () async {
    radio.receiveChannel(0, 'Ola: hello 1');
    radio.receiveChannel(0, 'Ola: hello 2');
    var held = false;
    radio.lose = (f) {
      if (held || f[0] != Resp.channelMsgV3 && f[0] != Resp.channelMsg) return false;
      held = true;
      Future<void>.delayed(const Duration(milliseconds: 60), () => radio.push(f));
      return true;
    };
    phone.startService(commandTimeout: const Duration(milliseconds: 50));
    await phone.openApp();
    final m = await phone.messages(testChannel, (m) => m.length == 2);
    expect(texts(m).toSet(), {'hello 1', 'hello 2'});
  });

  test('the right radio is found again after another one answered', () async {
    final other = SimRadio(publicKey: 'cd' * 32, name: 'Other');
    var at = other;
    phone.startService(transport: () => _Swap(() => at));
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(phone.service!.engine.link, EngineLink.wrongRadio);
    at = radio;
    await phone.openApp();
    phone.service!.reconnectNow();
    await phone.live();
  });

  test('reading a chat clears it also when a later message carries an older time', () async {
    phone.startService();
    await phone.openApp();
    await phone.live();
    final db = phone.backend.db;
    for (final (text, ts) in [('a', 2000), ('b', 1500)]) {
      await db.storeMessage(RadioMessagesCompanion.insert(
          conversation: testChannel, dedup: text, body: text, ts: ts, senderTs: ts));
    }
    final shown = await phone.messages(testChannel, (m) => m.length == 2);
    expect(texts(shown), ['b', 'a']);
    expect((await phone.app.watchConversations().first).single.unreadCount, 2);
    await phone.app.markRead(testChannel, shown.last.id);
    expect((await phone.app.watchConversations().first).single.unreadCount, 0);
  });

  test('an unsent reply moves with its conversation to the contact', () async {
    phone.startService();
    await phone.openApp();
    await phone.live();
    radio.receiveDirect(bob, 'hello');
    final before = 'd:${bob.substring(0, 12)}';
    await phone.messages(before, (m) => m.length == 1);
    await phone.app.send(before, 'hello back');
    await phone.outgoing(before, OutgoingState.failed);
    final c = RadioContact(publicKey: bob, name: 'Bob', type: 1, lastMod: 200);
    radio
      ..addContact(c)
      ..advert(c, isNew: true);
    final o = await phone.outgoing('d:$bob', OutgoingState.failed);
    await phone.app.retryOutgoing(o.clientId);
    await phone.messages('d:$bob', (m) => m.length == 2 && m.last.deliveryStatus == 'delivered');
  });

  test('the probe names the radio and leaves it free', () async {
    final d = await probeRadio(const TcpAddress('x', 1), transport: (_, _) => SimTransport(radio));
    expect((d.publicKey, d.name, d.connect), (radioKey, 'Marek', false));
    expect(radio.connected, isFalse);
    radio.reachable = false;
    await expectLater(
        probeRadio(const TcpAddress('x', 1), transport: (_, _) => SimTransport(radio), timeout: const Duration(milliseconds: 100)),
        throwsA(isA<ActionFailed>().having((e) => e.code, 'code', LinkTrouble.notFound.code)));
  });

  test('the probe says what is wrong at once, and can be cancelled', () async {
    radio
      ..reachable = false
      ..trouble = LinkTrouble.pairing;
    final sw = Stopwatch()..start();
    await expectLater(probeRadio(const TcpAddress('x', 1), transport: (_, _) => SimTransport(radio)),
        throwsA(isA<ActionFailed>().having((e) => e.code, 'code', LinkTrouble.pairing.code)));
    radio.trouble = null;
    await expectLater(
        probeRadio(const TcpAddress('x', 1),
            transport: (_, _) => SimTransport(radio), cancel: Future<void>.delayed(const Duration(milliseconds: 50))),
        throwsA(isA<ProbeCancelled>()));
    expect(sw.elapsed, lessThan(const Duration(seconds: 5)));
  });

  test('why there is no link reaches the UI, also one that attaches later, and goes with the link', () async {
    radio
      ..reachable = false
      ..trouble = LinkTrouble.bluetoothOff;
    phone.startService();
    await phone.openApp();
    await phone.app.watchStatus().firstWhere((s) => s.lastSyncError == LinkTrouble.bluetoothOff.code).timeout(const Duration(seconds: 5));
    expect(phone.service!.stateName, 'bluetoothOff');
    await phone.closeApp();
    await phone.openApp();
    await phone.app.watchStatus().firstWhere((s) => s.lastSyncError == LinkTrouble.bluetoothOff.code).timeout(const Duration(seconds: 5));
    // Opening the contacts refreshes; the reason stays on the screen.
    await phone.app.refreshContacts();
    expect((await phone.app.watchStatus().first).lastSyncError, LinkTrouble.bluetoothOff.code);
    radio.reachable = true;
    await phone.live();
    expect((await phone.app.watchStatus().first).lastSyncError, isNull);
    expect(phone.service!.stateName, 'live');
  });

  test('a timer that fires too early does not lose the deadline', () async {
    var early = true;
    final due = DateTime.now().add(const Duration(milliseconds: 20));
    var ran = 0;
    // The clock is behind when the timer fires, right a moment later.
    final q = DeadlineQueue(clock: () => early ? due.subtract(const Duration(milliseconds: 1)) : DateTime.now())
      ..set('a', due, () => ran++);
    await Future<void>.delayed(const Duration(milliseconds: 30));
    expect(ran, 0);
    early = false;
    await Future<void>.delayed(const Duration(milliseconds: 60));
    expect(ran, 1);
    q.clear();
  });

  test('deadlines run at whatever wakes the process, late ones once', () {
    var now = DateTime(2026);
    final ran = <String>[];
    final q = DeadlineQueue(clock: () => now)
      ..set('a', now.add(const Duration(minutes: 1)), () => ran.add('a'))
      ..set('b', now.add(const Duration(minutes: 5)), () => ran.add('b'));
    q.tick();
    expect(ran, isEmpty);
    now = now.add(const Duration(minutes: 30)); // the phone slept
    q.set('a', now.add(const Duration(minutes: 1)), () => ran.add('a2'));
    q.tick();
    q.tick();
    expect(ran, ['b']);
    expect(q.next, now.add(const Duration(minutes: 1)));
    q.clear();
  });
}
