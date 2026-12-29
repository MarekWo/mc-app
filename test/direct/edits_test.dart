// What the user changes: contacts, new nodes, blocked senders and channels of
// a radio, through the app's MeshBackend.
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:mc_app/core/backend/mesh_backend.dart';
import 'package:mc_app/core/log.dart';
import 'package:mc_protocol/mc_protocol.dart' show AutoAddBit, Cmd, RadioContact, Resp, hashtagChannelKey, toHex;
import 'package:mc_protocol/testing.dart';

import '../support/direct_phone.dart';

final carol = 'c3' * 32;

Matcher failsWith(String code) => throwsA(isA<ActionFailed>().having((e) => e.code, 'code', code));

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SimRadio radio;
  late Phone phone;
  late LogLines log;

  setUp(() async {
    radio = newRadio();
    phone = Phone(radio);
    Log.sink = log = LogLines();
  });
  tearDown(() async {
    await phone.dispose();
    Log.sink = null;
    log.check();
  });

  Future<void> begin() async {
    phone.startService();
    await phone.openApp();
    await phone.live();
  }

  Future<Contact?> contact(String key, bool Function(Contact? c) ok) =>
      phone.app.watchContact(key).firstWhere(ok).timeout(const Duration(seconds: 5));

  group('contacts', () {
    test('added by key and name, renamed; what the radio knows of it stays', () async {
      await begin();
      final c = await phone.app.addContact(ContactInvite(publicKey: bob, name: ' Bob ', type: NodeType.repeater));
      expect((c.name, c.type, c.onDevice, c.path), ('Bob', NodeType.repeater, true, null));
      expect(radio.contacts[bob]!.type, 2);
      await phone.app.addContact(ContactInvite(publicKey: alice, name: 'Alicja'));
      final a = radio.contacts[alice]!;
      expect((a.name, a.flags, a.path), ('Alicja', 1, 'a1b2'));
      // Not heard just because it was edited.
      expect((await contact(bob, (c) => c != null))!.lastSeen, isNull);
      await expectLater(phone.app.addContact(ContactInvite(publicKey: radioKey, name: 'Me')), failsWith('own_key'));
      await expectLater(phone.app.addContact(ContactInvite(publicKey: carol, name: ' ')), failsWith('invalid_input'));
    });

    test('a full radio says so and nothing is stored', () async {
      radio = SimRadio(publicKey: radioKey, name: 'Marek', maxContacts: 1)..addContact(newRadio().contacts[alice]!);
      phone = Phone(radio);
      await begin();
      await expectLater(phone.app.addContact(ContactInvite(publicKey: bob, name: 'Bob')), failsWith('contacts_full'));
      expect(await phone.backend.db.contact(bob), isNull);
    });

    test('a signed advert: taken as heard, also where the rules keep new nodes out', () async {
      radio.manualAdd = 1;
      await begin();
      final uri = 'meshcore://${toHex(advertOf(bob, 'Bob', lat: 50, lon: 20)).toUpperCase()}';
      final c = await phone.app.addContact(ContactInvite.parse(uri)!);
      expect((c.publicKey, c.name, c.lat, c.onDevice, c.pending), (bob, 'Bob', 50.0, true, false));
      expect(radio.contacts, contains(bob));
      expect(await phone.app.pendingContacts(), isEmpty);
    });

    test('a signed advert that is none, or with a wrong signature', () async {
      await begin();
      await expectLater(phone.app.addContact(ContactInvite(uri: 'meshcore://${'11' * 60}')), failsWith('invalid_advert'));
      radio.signatureOk = false;
      await expectLater(phone.app.addContact(ContactInvite(uri: 'meshcore://${toHex(advertOf(bob, 'Bob'))}')), failsWith('invalid_advert'));
      expect(radio.contacts, isNot(contains(bob)));
    });

    test('favourite and permissions change one bit each', () async {
      await begin();
      await phone.app.setContactPermission(alice, ContactPermission.telemetryLocation, true);
      expect(radio.contacts[alice]!.flags, 0x05);
      await phone.app.setFavourite(alice, false);
      expect(radio.contacts[alice]!.flags, 0x04);
      final c = await contact(alice, (c) => !c!.favourite);
      expect(c!.path, 'a1b2');
    });

    test('path: set, a direct neighbour, reset', () async {
      await begin();
      await phone.app.setPath(alice, 'a1a2b1b2', 2);
      var c = radio.contacts[alice]!;
      expect((c.path, c.outPathLen!.hops, c.outPathLen!.hashSize, c.flags), ('a1a2b1b2', 2, 2, 1));
      await phone.app.setPath(alice, '', 1);
      expect(radio.contacts[alice]!.outPathLen!.hops, 0);
      expect((await contact(alice, (c) => c!.path == ''))!.hops, 0);
      await phone.app.resetPath(alice);
      c = radio.contacts[alice]!;
      expect((c.outPathLen, c.name), (null, 'Alice'));
      await contact(alice, (c) => c!.path == null);
      await expectLater(phone.app.setPath(alice, 'a1b', 1), failsWith('invalid_input'));
    });

    test('off the radio and back; the marks stay, and the messages', () async {
      await begin();
      radio.receiveDirect(alice, 'hello');
      await phone.messages('d:$alice', (m) => m.length == 1);
      await phone.app.setKeepPath(alice, true);
      await phone.app.moveToCache(alice);
      expect(radio.contacts, isEmpty);
      await contact(alice, (c) => !c!.onDevice);
      await expectLater(phone.app.setFavourite(alice, true), failsWith('not_on_device'));
      await phone.app.pushToRadio(alice);
      expect((radio.contacts[alice]!.name, radio.contacts[alice]!.flags), ('Alice', 1));
      final c = await contact(alice, (c) => c!.onDevice);
      expect(c!.noAutoFlood, isTrue);
      expect(await phone.app.watchMessages('d:$alice').first, hasLength(1));
    });

    test('a protected one is not removed', () async {
      await begin();
      await phone.app.setContactState(alice, protected: true);
      await expectLater(phone.app.moveToCache(alice), failsWith('protected'));
      await expectLater(phone.app.deleteContact(alice, 'all'), failsWith('protected'));
      expect(radio.contacts, contains(alice));
      expect(await phone.backend.db.contact(alice), isNotNull);
    });

    test('taken off while the contacts are being listed: it does not come back', () async {
      radio.contactEvery = const Duration(milliseconds: 10);
      for (var i = 0; i < 40; i++) {
        radio.addContact(RadioContact(publicKey: i.toRadixString(16).padLeft(64, '0'), name: 'N$i', type: 1, lastMod: 1));
      }
      phone.startService();
      await phone.openApp();
      await phone.app.watchStatus().firstWhere((s) => s.link == LinkState.live && s.syncing);
      await until(() => radio.commands.contains(Cmd.getContacts));
      await Future<void>.delayed(const Duration(milliseconds: 60)); // Alice was listed first
      final gone = phone.app.moveToCache(alice);
      final again = phone.app.refresh(); // a second listing behind the first
      await gone;
      await again;
      await phone.live();
      final l = await phone.app.watchContacts().firstWhere((l) => l.length >= 40);
      expect(l.where((c) => c.name == 'Alice' && c.onDevice), isEmpty);
    });

    test('an edit does not look like "just heard", also after the next listing', () async {
      radio.addContact(RadioContact(publicKey: bob, name: 'Bob', type: 1, lastMod: 100));
      await begin();
      expect((await contact(bob, (c) => c != null))!.lastSeen, 100);
      await phone.app.setFavourite(bob, true);
      expect(radio.contacts[bob]!.lastMod, greaterThan(100));
      await phone.app.refreshContacts();
      final c = (await contact(bob, (c) => c!.favourite))!;
      expect(c.lastSeen, 100);
    });

    test('the service comes back without a word: calls go out again', () async {
      await begin();
      phone.backend.engineGone();
      await expectLater(phone.app.setFavourite(alice, false), failsWith('radio_offline'));
      phone.backend.engineComing();
      await phone.app.setFavourite(alice, false);
      expect(radio.contacts[alice]!.flags, 0);
    });

    test('no service: said at once, nothing hangs', () async {
      await phone.openApp();
      final sw = Stopwatch()..start();
      await expectLater(phone.app.setFavourite(alice, true),
          throwsA(isA<ActionFailed>().having((e) => (e.code, e.maybeDone), 'code', ('radio_offline', false))));
      await phone.app.refresh();
      await expectLater(phone.app.addChannel(const ChannelInvite(name: '#x')), failsWith('radio_offline'));
      expect(sw.elapsed, lessThan(const Duration(seconds: 3)));
      phone.startService(); // and it works as soon as one runs
      await phone.live();
      await phone.app.setFavourite(alice, false);
    });

    test('deleted everywhere: gone, one the radio no longer had too', () async {
      await begin();
      radio.contacts.remove(alice);
      await phone.app.deleteContact(alice, 'both');
      await contact(alice, (c) => c == null);
    });

    test('changed while the radio is away: said, and nothing happens later', () async {
      await begin();
      radio.reachable = false;
      radio.dropLink();
      await phone.app.watchStatus().firstWhere((s) => s.link == LinkState.connecting);
      await expectLater(phone.app.setFavourite(alice, false),
          throwsA(isA<ActionFailed>().having((e) => (e.isNotReachable, e.maybeDone), 'code', (true, false))));
      // Marks of the app need no radio.
      await phone.app.setKeepPath(alice, true);
      expect((await phone.app.watchContact(alice).first)!.noAutoFlood, isTrue);
      radio.reachable = true;
      await phone.live();
      expect(radio.contacts[alice]!.flags, 1);
    });

    test('sharing an advert; a link to a contact', () async {
      await begin();
      await phone.app.shareAdvert(alice);
      expect(radio.shared, [alice]);
      await expectLater(phone.app.shareAdvert(bob), failsWith('not_on_device'));
      final link = ContactInvite.parse((await phone.app.contactLink(alice)).uri)!;
      expect((link.publicKey, link.name, link.type), (alice, 'Alice', NodeType.chat));
    });

    test('last heard: the later of the app and the radio, never in the future', () async {
      final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      radio
        ..addContact(RadioContact(publicKey: bob, name: 'Bob', type: 1, lastMod: now - 500))
        ..addContact(RadioContact(publicKey: carol, name: 'Carol', type: 1, lastMod: now + 90000, lastAdvert: now + 90000));
      await begin();
      expect((await contact(bob, (c) => c != null))!.lastSeen, now - 500);
      // Never heard, not "in the future", which would put it on top.
      expect((await contact(carol, (c) => c != null))!.heardAt, 0);
      radio.advert(radio.contacts[carol]!);
      expect((await contact(carol, (c) => (c!.lastSeen ?? 0) > 0))!.lastSeen, closeTo(now, 10));
    });
  });

  group('new nodes', () {
    RadioContact node(String key, String name, {int type = 1}) =>
        RadioContact(publicKey: key, name: name, type: type, lastAdvert: 1000);

    Future<List<PendingContact>> pending(int n) async {
      for (var i = 0; i < 200; i++) {
        final l = await phone.app.pendingContacts();
        if (l.length == n) return l;
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
      fail('${(await phone.app.pendingContacts()).length} pending, not $n');
    }

    test('wait for approval; approved, rejected', () async {
      radio.manualAdd = 1;
      await begin();
      radio.hear(node(bob, 'Bob'));
      radio.hear(node(carol, 'Carol', type: 2));
      final l = await pending(2);
      expect({for (final p in l) p.name: p.type}, {'Bob': NodeType.chat, 'Carol': NodeType.repeater});
      expect((await phone.app.watchContact(bob).first)!.pending, isTrue);
      expect(await phone.app.approvePending([bob, 'ee' * 32]), {bob: 'approved', 'ee' * 32: 'not_known'});
      expect(radio.contacts, contains(bob));
      await phone.app.rejectPending([carol]);
      await pending(0);
      expect(radio.contacts, isNot(contains(carol)));
      radio.hear(node(carol, 'Carol', type: 2)); // heard again: asked again
      await pending(1);
    });

    test('kept on the phone: a contact there, not on the radio, and not asked about again', () async {
      radio.manualAdd = 1;
      await begin();
      radio.hear(node(bob, 'Bob'));
      radio.hear(node(carol, 'Carol', type: 2));
      await pending(2);
      await phone.app.keepPending([bob, alice, 'ee' * 32]); // the others do not wait
      expect((await pending(1)).single.publicKey, carol);
      final c = (await phone.app.watchContact(bob).first)!;
      expect((c.pending, c.onDevice, c.ignored), (false, false, false));
      expect((await phone.app.watchContact(alice).first)!.onDevice, isTrue);
      expect(radio.contacts, isNot(contains(bob)));
      radio.hear(node(bob, 'Bob 2'));
      expect((await contact(bob, (c) => c!.name == 'Bob 2'))!.pending, isFalse);
      await pending(1);
      await phone.app.pushToRadio(bob); // later, if wanted
      expect(radio.contacts, contains(bob));
    });

    test('contacts of a server are kept on the phone; those there learn only what is newer', () async {
      radio.manualAdd = 1;
      await begin();
      radio.hear(node(carol, 'Carol', type: 2)); // lastAdvert 1000
      await pending(1);
      await phone.app.setContactState(alice, protected: true);
      final before = (await phone.app.watchContact(alice).first)!;
      Contact of(String key, String name, {int? advert, double? lat, NodeType type = NodeType.repeater}) =>
          Contact(publicKey: key, name: name, type: type, lastAdvert: advert, lastSeen: 5000, lat: lat, lon: lat, ignored: true);
      final list = [
        of(bob, 'Bob', advert: 2000, lat: 50),
        of(alice, 'Old name', advert: before.lastAdvert ?? 0, lat: 51),
        of(carol, 'Carol 2', advert: 2000),
        of('ee' * 32, ''),
        of(radioKey, 'This radio'),
      ];
      expect(await phone.app.takeContacts(list), (added: 2, updated: 2));
      final b = (await phone.app.watchContact(bob).first)!;
      expect((b.name, b.type, b.lat, b.lastSeen, b.onDevice, b.pending, b.ignored),
          ('Bob', NodeType.repeater, 50, 5000, false, false, false));
      final a = (await phone.app.watchContact(alice).first)!;
      expect((a.name, a.lat, a.onDevice, a.protected, a.lastSeen, a.type), (before.name, 51, true, true, before.lastSeen, before.type));
      final c = (await phone.app.watchContact(carol).first)!;
      expect((c.name, c.pending), ('Carol 2', true));
      expect((await phone.app.watchContact('ee' * 32).first)!.name, 'ee' * 6);
      expect(await phone.app.watchContact(radioKey).first, isNull);
      expect(radio.contacts.keys, [alice]);
      // Once more, and with something older: nothing changes.
      expect(await phone.app.takeContacts([of(bob, 'Older', advert: 1, lat: 1)]), (added: 0, updated: 0));
      expect(await phone.app.takeContacts(list), (added: 0, updated: 0));
      expect((await phone.app.watchContact(bob).first)!.name, 'Bob');
    });

    test('thousands of contacts at once', () async {
      await begin();
      final list = [
        for (var i = 0; i < 5000; i++)
          Contact(publicKey: i.toRadixString(16).padLeft(8, '0') * 8, name: 'N$i', type: NodeType.repeater, lat: 50, lon: 20),
      ];
      final time = Stopwatch()..start();
      expect(await phone.app.takeContacts(list), (added: 5000, updated: 0));
      expect(await phone.app.takeContacts(list), (added: 0, updated: 0));
      printOnFailure('${time.elapsedMilliseconds} ms');
      expect((await phone.app.watchContacts().first).length, 5001);
      expect(time.elapsed, lessThan(const Duration(seconds: 10)));
    });

    test('ignored by itself; an ignored or blocked one never waits', () async {
      radio.manualAdd = 1;
      await begin();
      await phone.app.setAutoAddPolicy(autoIgnore: true);
      radio.hear(node(bob, 'Bob'));
      expect((await contact(bob, (c) => c != null))!.ignored, isTrue);
      await phone.app.setAutoAddPolicy(autoIgnore: false);
      await phone.app.setContactState(bob, ignored: false, blocked: true);
      radio.hear(node(bob, 'Bob 2'));
      final c = await contact(bob, (c) => c!.name == 'Bob 2');
      expect((c!.blocked, c.pending), (true, false));
      await pending(0);
    });

    test('a known contact stays among the contacts when it is heard', () async {
      radio.manualAdd = 1;
      await begin();
      await phone.app.setAutoAddPolicy(autoIgnore: true);
      await phone.app.moveToCache(alice);
      radio.hear(node(alice, 'Alice 2'));
      final c = await contact(alice, (c) => c!.name == 'Alice 2');
      expect((c!.pending, c.ignored, c.onDevice), (false, false, false));
    });

    test('a lost answer to the approval setting: read again, not believed', () async {
      phone.startService(commandTimeout: const Duration(milliseconds: 100));
      await phone.openApp();
      await phone.live();
      radio.lose = (f) => f[0] == Resp.ok && radio.commands.last == Cmd.setOtherParams;
      await expectLater(phone.app.setAutoAddPolicy(manual: true), failsWith('radio_timeout'));
      radio.lose = null;
      expect(radio.manualAdd, 1);
      expect((await phone.app.autoAddPolicy()).manual, isTrue);
      await phone.app.setAutoAddPolicy(manual: false);
      expect(radio.manualAdd, 0);
    });

    test('a full list: the node waits, and approving says why not', () async {
      radio = SimRadio(publicKey: radioKey, name: 'Marek', maxContacts: 1)..addContact(newRadio().contacts[alice]!);
      phone = Phone(radio);
      await begin();
      radio.hear(node(bob, 'Bob'));
      await pending(1);
      expect(await phone.app.approvePending([bob]), {bob: 'contacts_full'});
      await pending(1);
    });

    test('the policy shows what the radio does', () async {
      radio
        ..manualAdd = 0x20 // a bit that is not ours
        ..autoAdd = AutoAddBit.repeater;
      await begin();
      var p = await phone.app.autoAddPolicy();
      // Approval off: every type is added, whatever the type bits say.
      expect((p.manual, p.supported, p.types.values.every((v) => v), p.overwriteOldest, p.hopLimit),
          (false, true, true, false, null));
      p = await phone.app.setAutoAddPolicy(types: const {'repeater': false});
      expect(p.types, {'chat': true, 'repeater': false, 'room': true, 'sensor': true});
      expect((radio.manualAdd, radio.autoAdd), (0x21, AutoAddBit.chat | AutoAddBit.room | AutoAddBit.sensor));
      p = await phone.app.setAutoAddPolicy(manual: true);
      expect((p.manual, p.types.values.any((v) => v), radio.autoAdd), (true, false, 0));
      p = await phone.app.setAutoAddPolicy(overwriteOldest: true, setHopLimit: true, hopLimit: 0);
      expect((p.overwriteOldest, p.hopLimit, radio.autoAdd, radio.autoAddMaxHops), (true, 0, 1, 1));
      p = await phone.app.setAutoAddPolicy(manual: false, setHopLimit: true);
      expect((p.manual, p.hopLimit, p.overwriteOldest, radio.manualAdd), (false, null, true, 0x20));
    });
  });

  group('blocked', () {
    test('a contact: its chat, alerts and channel lines go, and come back', () async {
      await begin();
      radio
        ..receiveDirect(alice, 'hello')
        ..receiveChannel(0, 'Alice: hello all')
        ..receiveChannel(0, 'Ola: hello too');
      await phone.messages(testChannel, (m) => m.length == 2);
      await phone.messages('d:$alice', (m) => m.length == 1);
      await phone.app.blockSender(name: 'Alice', publicKey: alice);
      expect(texts(await phone.messages(testChannel, (m) => m.length == 1)), ['hello too']);
      var convs = await phone.app.watchConversations().firstWhere((l) => l.length == 1);
      expect((convs.single.name, convs.single.unreadCount), ('#test', 1));
      expect((await phone.app.blocklist()).contacts.map((c) => c.name), ['Alice']);
      final alerts = phone.alerts.length;
      radio
        ..receiveDirect(alice, 'hello?')
        ..receiveChannel(0, 'Alice: hello?')
        ..receiveChannel(0, 'Ola: hello 3');
      await phone.messages(testChannel, (m) => texts(m).contains('hello 3'));
      expect(phone.alerts.length, alerts + 1);
      await phone.app.setContactState(alice, blocked: false);
      expect(await phone.messages(testChannel, (m) => m.length == 4), hasLength(4));
      convs = await phone.app.watchConversations().firstWhere((l) => l.length == 2);
      expect(await phone.app.watchMessages('d:$alice').first, hasLength(2));
    });

    test('a name without a contact', () async {
      await begin();
      radio.receiveChannel(0, 'Ola: hello');
      await phone.messages(testChannel, (m) => m.length == 1);
      await phone.app.blockSender(name: 'Ola');
      await phone.messages(testChannel, (m) => m.isEmpty);
      final conv = (await phone.app.watchConversations().firstWhere((l) => l.single.unreadCount == 0)).single;
      expect(conv.lastText, isNull);
      expect((await phone.app.blocklist()).names.single.name, 'Ola');
      await phone.app.unblockName('Ola');
      await phone.messages(testChannel, (m) => m.length == 1);
    });

    test('a protected contact cannot be blocked', () async {
      await begin();
      await phone.app.setContactState(alice, protected: true);
      await expectLater(phone.app.blockSender(publicKey: alice), failsWith('protected'));
    });
  });

  group('channels', () {
    test('a hashtag, a private one, a shared one; messages come in them', () async {
      await begin();
      final tag = await phone.app.addChannel(const ChannelInvite(name: '#pomorze'));
      expect((radio.channels[1]!.$1, toHex(radio.channels[1]!.$2)), ('#pomorze', toHex(hashtagChannelKey('#pomorze'))));
      radio.receiveChannel(1, 'Ola: hello');
      expect(texts(await phone.messages(tag, (m) => m.length == 1)), ['hello']);
      final own = await phone.app.addChannel(const ChannelInvite(name: 'Ekipa'));
      final share = await phone.app.channelShare(own);
      expect((share.name, share.key), ('Ekipa', toHex(radio.channels[2]!.$2)));
      // The link leads to the same channel.
      final link = ChannelInvite.parseLink(await phone.app.channelShareUri(own))!;
      await expectLater(phone.app.addChannel(link),
          throwsA(isA<ActionFailed>().having((e) => (e.code, 'c:${e.channel}'), 'code', ('channel_exists', own))));
      await expectLater(phone.app.addChannel(const ChannelInvite(name: 'ekipa')), failsWith('channel_exists'));
      expect((await phone.app.channelInfo(own)).isPublic, isFalse);
      expect((await phone.app.watchConversations().firstWhere((l) => l.length == 3)).map((c) => c.name).toSet(),
          {'#test', '#pomorze', 'Ekipa'});
    });

    test('no free slot; slot 0 is left alone', () async {
      radio = SimRadio(publicKey: radioKey, name: 'Marek', maxChannels: 2)..addChannel(1, '#test');
      phone = Phone(radio);
      await begin();
      await expectLater(phone.app.addChannel(const ChannelInvite(name: '#x')), failsWith('no_free_slot'));
      expect(radio.channels.keys, [1]);
    });

    test('a slot another app filled meanwhile is not written over', () async {
      await begin();
      radio.addChannel(1, '#inny');
      final id = await phone.app.addChannel(const ChannelInvite(name: '#nowy'));
      expect({for (final e in radio.channels.entries) e.key: e.value.$1}, {0: '#test', 1: '#inny', 2: '#nowy'});
      expect((await phone.app.channelInfo(id)).slot, 2);
      // Or the very channel wanted was put there.
      radio.addChannel(3, '#jeszcze');
      await expectLater(phone.app.addChannel(const ChannelInvite(name: '#jeszcze')), failsWith('channel_exists'));
    });

    test('a lost answer is no failure', () async {
      phone.startService(commandTimeout: const Duration(milliseconds: 100));
      await phone.openApp();
      await phone.live();
      var writes = 0;
      radio.lose = (f) => f[0] == Resp.ok && radio.commands.last == Cmd.setChannel && writes++ == 0;
      await phone.app.addChannel(const ChannelInvite(name: '#nowy'));
      expect(radio.commands.where((c) => c == Cmd.setChannel), hasLength(1));
    });

    test('deleted: off the radio with its messages, key and draft', () async {
      await begin();
      radio.receiveChannel(0, 'Ola: hello');
      await phone.messages(testChannel, (m) => m.length == 1);
      await phone.app.saveDraft(testChannel, 'szkic');
      expect(await phone.app.deleteChannel(testChannel), isTrue);
      expect(radio.channels, isEmpty);
      expect(phone.secrets.keys, isEmpty);
      await phone.app.watchConversations().firstWhere((l) => l.isEmpty);
      expect(await phone.app.watchDrafts().first, isEmpty);
      expect(await phone.app.watchMessages(testChannel).first, isEmpty);
    });

    test('nothing is sent to a channel that is being deleted', () async {
      await begin();
      var sent = false;
      radio.ignore = (f) {
        if (f[0] == Cmd.setChannel && !sent) {
          sent = true;
          phone.app.send(testChannel, 'hello');
        }
        return false;
      };
      radio.answerAfter = Duration.zero;
      await phone.app.deleteChannel(testChannel);
      await Future<void>.delayed(const Duration(milliseconds: 150));
      expect(sent, isTrue);
      expect(radio.sent, isEmpty);
    });

    test('in two slots: one goes, the messages stay until the last', () async {
      radio.addChannel(4, '#test');
      await begin();
      radio.receiveChannel(4, 'Ola: hello');
      await phone.messages(testChannel, (m) => m.length == 1);
      expect(await phone.app.deleteChannel(testChannel), isFalse);
      expect(radio.channels.keys, [0]);
      expect(await phone.app.watchMessages(testChannel).first, hasLength(1));
      expect(await phone.app.deleteChannel(testChannel), isTrue);
      expect(radio.channels, isEmpty);
    });

    test('another app put another channel in its place: that one is not deleted', () async {
      radio.addChannel(1, '#stary');
      await begin();
      final id = (await phone.app.watchConversations().first).firstWhere((c) => c.name == '#stary').id;
      radio.addChannel(1, '#inny');
      await expectLater(phone.app.deleteChannel(id), failsWith('channel_changed'));
      expect(radio.channels[1]!.$1, '#inny');
      await phone.app.watchConversations().firstWhere((l) => l.any((c) => c.name == '#inny'));
    });

    test('muted: no alert, unread but no attention; favourite', () async {
      await begin();
      await phone.app.setChannelNotify(testChannel, const ChannelNotify.muted());
      await phone.app.setChannelFavourite(testChannel, true);
      radio.receiveChannel(0, 'Ola: hello');
      final c = (await phone.app.watchConversations().firstWhere((l) => l.single.unreadCount == 1)).single;
      expect((c.muted, c.attentionCount, c.favorite), (true, 0, true));
      expect(phone.alerts, isEmpty);
      // The next connection reads the channels again; the marks stay.
      radio.dropLink();
      await phone.app.watchStatus().firstWhere((s) => s.link == LinkState.connecting);
      await phone.live();
      expect((await phone.app.watchConversations().first).single.muted, isTrue);
    });
  });
}
