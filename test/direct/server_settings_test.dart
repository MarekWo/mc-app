// What the phone's radios take from a paired server: the settings library kept
// up to date, and the one-time copy of channels and contacts (stage D3, part 5).
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:mc_app/core/backend/mesh_backend.dart';
import 'package:mc_app/core/log.dart';
import 'package:mc_app/features/direct/copy_to_radio.dart';
import 'package:mc_app/features/direct/library_sync.dart';
import 'package:mc_app/features/direct/settings_library.dart';
import 'package:mc_app/features/servers/server_config.dart';
import 'package:mc_protocol/mc_protocol.dart' show toHex;
import 'package:mc_protocol/testing.dart';

import '../chat_widgets_test.dart' show FakeBackend;
import '../support/direct_phone.dart';

const home = ServerConfig(id: 'home', name: 'Home', baseUrl: 'https://x.example');
const mention = [NotifyRule(NotifyRuleType.mention)];
Matcher failsWith(String code) => throwsA(isA<ActionFailed>().having((e) => e.code, 'code', code));

class Server extends FakeBackend {
  var analyzerRows = const [AnalyzerInfo(id: 40, name: 'A', urlTemplate: 'https://a.example/{packetHash}', isDefault: true)];
  var profileRows = const [NotifyProfile(id: 'p1', name: 'Me', rules: mention)];
  var regionNames = ['pl', 'pl-maz', 'no good name!'];
  String? down;
  int disposed = 0, reads = 0;

  T _answer<T>(T value) {
    reads++;
    if (down case final code?) throw ActionFailed(code);
    return value;
  }

  @override
  Future<List<AnalyzerInfo>> analyzerList() async => _answer(analyzerRows);
  @override
  Future<List<NotifyProfile>> notifyProfiles() async => _answer(profileRows);
  @override
  Future<List<RegionInfo>> regions() async => _answer([for (final (i, n) in regionNames.indexed) RegionInfo(id: i, name: n)]);
  @override
  Future<void> dispose() async => disposed++;

  final shares = <String, ChannelShareInfo>{};
  final paths = <String, List<SavedPath>>{};
  @override
  Future<ChannelShareInfo> channelShare(String conversationId) async => _answer(shares[conversationId]!);
  @override
  Future<List<SavedPath>> savedPaths(String publicKey) async => _answer(paths[publicKey] ?? const []);

  ConversationSummary channel(String name, String key, {String? region}) {
    final id = 'c:${channelIdForKey(key)}';
    shares[id] = ChannelShareInfo(name: name, key: key, uri: '', region: region);
    return ConversationSummary(
        id: id, kind: ConversationKind.channel, name: name, unreadCount: 0, attentionCount: 0, muted: false, favorite: false);
  }
}

Future<void> until2(Future<bool> Function() ok) async {
  for (var i = 0; i < 200 && !await ok(); i++) {
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SimRadio radio;
  late Phone phone;
  late Server server;
  setUp(() async {
    Log.sink = LogLines();
    radio = newRadio();
    phone = Phone(radio);
    server = Server();
    await phone.openApp();
  });
  tearDown(() => phone.dispose());

  group('settings', () {
    var known = [home];
    var now = DateTime(2026, 12, 26, 12);
    late LibrarySync sync;
    setUp(() {
      known = [home];
      now = DateTime(2026, 12, 26, 12);
      sync = LibrarySync(library: phone.library, servers: () async => known, open: (_) async => server, clock: () => now);
    });

    test('a kind from a server is a copy: read here, replaced when it changes there', () async {
      final own = await phone.app.saveNotifyProfile(const NotifyProfile(id: '', name: 'Own', rules: mention));
      await sync.link(LibraryKind.profiles, home);
      expect([for (final p in await phone.app.notifyProfiles()) p.id], ['p1']);
      await expectLater(phone.app.saveNotifyProfile(own), failsWith('from_server'));
      await expectLater(phone.app.deleteNotifyProfile('p1'), failsWith('from_server'));
      // The other kinds are still the user's.
      await phone.app.setDefaultAnalyzer(1);

      server.profileRows = const [NotifyProfile(id: 'p2', name: 'New', rules: mention, matchAll: true, hasUnknownRules: true)];
      await sync.refresh();
      final p = (await phone.app.notifyProfiles()).single;
      expect((p.id, p.matchAll, p.hasUnknownRules), ('p2', true, true));
      expect(server.disposed, 2);

      // Own again: the last copy stays and can be changed.
      await phone.library.unlink(LibraryKind.profiles);
      await phone.app.deleteNotifyProfile('p2');
      server.reads = 0;
      now = now.add(const Duration(hours: 1));
      await sync.refresh();
      expect(server.reads, 0);
      expect(await phone.app.notifyProfiles(), isEmpty);
    });

    test('analyzers: all of them are read-only; a new own one gets a new id', () async {
      await sync.link(LibraryKind.analyzers, home);
      final a = (await phone.app.analyzers()).single;
      expect((a.name, a.isDefault), ('A', true));
      await expectLater(phone.app.createAnalyzer(name: 'x', urlTemplate: 'https://x/{packetHash}'), failsWith('from_server'));
      await expectLater(phone.app.updateAnalyzer(40, disabled: true), failsWith('from_server'));
      await expectLater(phone.app.setDefaultAnalyzer(null), failsWith('from_server'));
      await expectLater(phone.app.deleteAnalyzer(40), failsWith('from_server'));
      await phone.library.unlink(LibraryKind.analyzers);
      expect((await phone.app.createAnalyzer(name: 'x', urlTemplate: 'https://x/{packetHash}')).id, 41);
    });

    test('regions join the list of every radio; none goes, bad names stay out', () async {
      await phone.app.addRegion('de');
      await sync.link(LibraryKind.regions, home);
      Future<Set<String>> names() async => {for (final r in await phone.app.regions()) r.name};
      for (var i = 0; i < 100 && (await names()).length < 3; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
      expect(await names(), {'de', 'pl', 'pl-maz'});
      // A radio opened later takes them too.
      await phone.closeApp();
      await phone.openApp();
      await phone.app.regions();
      server.regionNames = ['pl'];
      await sync.refresh(force: true);
      expect(await names(), containsAll(['de', 'pl', 'pl-maz']));
    });

    test('a region is deleted, unless it is needed or would come back', () async {
      final app = phone.app;
      phone.startService();
      phone.backend.engineComing();
      await phone.live();
      Future<RegionInfo> region(String name) async => (await app.regions()).firstWhere((r) => r.name == name);
      Future<List<String>> names() async => [for (final r in await app.regions()) r.name];
      await app.addRegion('de');
      await app.addRegion('at');
      await app.setChannelRegion(testChannel, 'de');
      final de = await region('de');
      expect(de.usedBy, ['#test']);
      await expectLater(app.deleteRegion(de.id), failsWith('region_in_use'));
      await app.setChannelRegion(testChannel, null);
      await app.setDefaultRegion(de.id);
      await until2(() async => (await region('de')).isDefault);
      await expectLater(app.deleteRegion(de.id), failsWith('region_default'));
      await app.deleteRegion((await region('at')).id);
      await expectLater(app.deleteRegion(999), failsWith('not_known'));

      await sync.link(LibraryKind.regions, home);
      expect(await names(), ['de', 'pl', 'pl-maz']);
      final pl = await region('pl');
      expect((pl.fromServer, (await region('de')).fromServer), (true, false));
      await expectLater(app.deleteRegion(pl.id), failsWith('from_server'));
      // The user's own list: it goes, and does not come back at the next start.
      await phone.library.unlink(LibraryKind.regions);
      await app.deleteRegion(pl.id);
      await phone.closeApp();
      await phone.openApp();
      expect([for (final r in await phone.app.regions()) r.name], ['de', 'pl-maz']);
    });

    test('a server that does not answer changes nothing', () async {
      server.down = 'unreachable';
      await expectLater(sync.link(LibraryKind.profiles, home), failsWith('unreachable'));
      expect((await phone.library.load()).sources, isEmpty);
      server.down = null;
      await sync.link(LibraryKind.profiles, home);
      await sync.link(LibraryKind.analyzers, home);
      server
        ..down = 'unreachable'
        ..reads = 0;
      await sync.refresh();
      expect(server.reads, 1); // the second kind is not tried
      expect(await sync.refresh(), isFalse); // and it is tried again soon
      expect(server.reads, 2);
      expect(await phone.app.notifyProfiles(), hasLength(1));
      // One kind refused: the others go on.
      server
        ..down = 'forbidden'
        ..reads = 0;
      await sync.refresh(force: true);
      expect(server.reads, 2);
    });

    test('asked at most every ten minutes, unless the user wants it now', () async {
      await sync.link(LibraryKind.profiles, home);
      server.reads = 0;
      await sync.refresh();
      await sync.refresh();
      expect(server.reads, 1);
      await sync.refresh(force: true);
      now = now.add(const Duration(minutes: 11));
      await sync.refresh();
      expect(server.reads, 3);
    });

    test('a server removed from the app leaves its copy; one that needs pairing is not asked', () async {
      await sync.link(LibraryKind.profiles, home);
      server.reads = 0;
      known = [home.copyWith(authRevoked: true)];
      await sync.refresh();
      expect(server.reads, 0);
      expect((await phone.library.load()).sources, hasLength(1));
      known = [];
      await sync.refresh(force: true);
      expect((await phone.library.load()).sources, isEmpty);
      expect(await phone.app.notifyProfiles(), hasLength(1));
    });

    test('an answer that comes after the user switched to their own is dropped', () async {
      await sync.link(LibraryKind.profiles, home);
      await phone.library.unlink(LibraryKind.profiles);
      await phone.app.deleteNotifyProfile('p1');
      await phone.library.take(LibraryKind.profiles, const LibrarySource(serverId: 'home', serverName: 'Home', at: 1), LibraryCopy(profiles: server.profileRows));
      expect(await phone.app.notifyProfiles(), isEmpty);
    });
  });

  group('copy to the radio', () {
    final key = '11' * 16, other = '22' * 16;
    final eve = 'e0' * 32;
    setUp(() async {
      phone.startService();
      phone.backend.engineComing();
      await phone.live();
    });
    Future<List<(String, String?)>> copy(
            {List<ConversationSummary> channels = const [], List<Contact> contacts = const [], bool Function()? cancelled}) async =>
        [
          for (final o in await copyToRadio(
              from: server, to: phone.app, channels: channels, contacts: contacts, onRadio: {alice}, cancelled: cancelled))
            (o.name, o.error),
        ];

    test('channels come with their keys and regions', () async {
      await phone.app.addRegion('pl');
      final a = server.channel('Private', key, region: 'pl'), b = server.channel('#open', hashtagKeyHex('#open'), region: 'de');
      expect(await copy(channels: [a, b]), [('Private', null), ('#open', null)]);
      expect([for (final c in radio.channels.values) c.$1], ['#test', 'Private', '#open']);
      expect(toHex(radio.channels[1]!.$2), key);
      expect((await phone.app.channelRegion(a.id), await phone.app.channelRegion(b.id)), ('pl', 'de'));
      expect([for (final r in await phone.app.regions()) r.name], ['pl', 'de']);
      // Once more: it is there.
      expect(await copy(channels: [a]), [('Private', 'channel_exists')]);
    });

    test('contacts come with their paths; the user\'s own primary one stays', () async {
      server.paths[eve] = const [
        SavedPath(id: 1, path: 'a1b2', hashSize: 1, label: 'Hill', primary: false, order: 0),
        SavedPath(id: 2, path: 'c3', hashSize: 1, label: '', primary: true, order: 1),
      ];
      server.paths[alice] = [
        const SavedPath(id: 3, path: 'd4', hashSize: 1, label: '', primary: false, order: 0),
        SavedPath(id: 4, path: 'e5', hashSize: 1, label: '🎄' * 30, primary: true, order: 1),
      ];
      await phone.app.addSavedPath(alice, 'd4', 1, primary: true);
      expect(
          await copy(contacts: [
            Contact(publicKey: eve, name: 'Eve', type: NodeType.repeater),
            Contact(publicKey: alice, name: 'Other name', type: NodeType.chat),
          ]),
          [('Eve', null), ('Other name', null)]);
      expect((radio.contacts[eve]!.name, radio.contacts[eve]!.type, radio.contacts[alice]!.name), ('Eve', 2, 'Alice'));
      expect([for (final p in await phone.app.savedPaths(eve)) (p.path, p.label, p.primary)], [('a1b2', 'Hill', false), ('c3', '', true)]);
      final of = await phone.app.savedPaths(alice);
      expect([for (final p in of) (p.path, p.primary)], [('d4', true), ('e5', false)]);
      expect(of.last.label, '🎄' * 25);
    });

    test('a path that is not taken spoils neither the others nor the contact', () async {
      server.paths[eve] = const [
        SavedPath(id: 1, path: 'zz', hashSize: 1, label: '', primary: false, order: 0),
        SavedPath(id: 2, path: 'c3', hashSize: 1, label: '', primary: true, order: 1),
      ];
      final out = (await copyToRadio(
              from: server, to: phone.app, channels: const [], contacts: [Contact(publicKey: eve, name: 'Eve', type: NodeType.chat)], onRadio: const {}))
          .single;
      expect((out.error, out.partly), ('invalid_input', true));
      expect(radio.contacts, contains(eve));
      expect([for (final p in await phone.app.savedPaths(eve)) (p.path, p.primary)], [('c3', true)]);
    });

    test('an unexpected error is told of its own item; the rest goes on', () async {
      final a = server.channel('One', key), b = server.channel('Two', other);
      server.shares.remove(a.id); // a null check fails
      expect(await copy(channels: [a, b]), [('One', 'app_internal'), ('Two', null)]);
    });

    test('it ends with the server or the radio gone, or when the user stops it', () async {
      final a = server.channel('One', key), b = server.channel('Two', other);
      server.down = 'unreachable';
      expect(await copy(channels: [a, b]), [('One', 'unreachable'), ('Two', CopyOutcome.notTried)]);
      server.down = null;
      var asked = 0;
      expect(await copy(channels: [a, b], cancelled: () => ++asked > 1), [('One', null), ('Two', CopyOutcome.notTried)]);
      await phone.stopService();
      phone.backend.engineGone();
      final out = await copy(channels: [b], contacts: [Contact(publicKey: eve, name: 'Eve', type: NodeType.chat)]);
      expect(out.first.$2, isNotNull);
      expect(out.last.$2, CopyOutcome.notTried);
    });
  });
}
