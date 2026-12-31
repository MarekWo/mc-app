// Search in what the phone has stored, and the settings the phone keeps for
// all its radios: notification profiles and analyzers (stage D3, part 4).
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:mc_app/core/backend/mesh_backend.dart';
import 'package:mc_app/core/log.dart';
import 'package:mc_app/features/direct/db/radio_db.dart';
import 'package:mc_app/features/direct/radio_search.dart';
import 'package:mc_app/features/direct/settings_library.dart';
import 'package:mc_protocol/testing.dart';

import '../support/direct_phone.dart';

Matcher failsWith(String code) => throwsA(isA<ActionFailed>().having((e) => e.code, 'code', code));

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SimRadio radio;
  late Phone phone;
  setUp(() {
    Log.sink = LogLines();
    radio = newRadio();
    phone = Phone(radio);
  });
  tearDown(() => phone.dispose());

  group('search', () {
    late RadioDb db;
    var ts = 1000;
    Future<int> put(String text, {String? conv, String? sender = 'Ola', bool own = false, int? at}) async {
      ts++;
      final c = conv ?? testChannel;
      return (await db.storeMessage(RadioMessagesCompanion.insert(
              conversation: c, dedup: dedupKey(c, ts, 0, text), body: text, ts: at ?? ts, senderTs: ts, sender: Value(sender), own: Value(own))))!
          .n;
    }

    setUp(() async {
      await phone.openApp();
      db = phone.backend.db;
    });
    Future<List<String>> find(String q, {String? conv}) async =>
        [for (final h in (await phone.app.searchMessages(q, conversationId: conv)).hits) h.snippet];

    test('words in any order, the last one begun, accents and case aside', () async {
      await put('Zażółć gęślą jaźń w Łodzi');
      await put('nic tu nie ma');
      for (final q in ['lodzi zazolc', 'ŁODZI', 'jazn lo', '"gesla" AND', 'gęślą*', 'w-lodzi']) {
        expect(await find(q), q.contains('AND') ? isEmpty : hasLength(1), reason: q);
      }
      expect(await find('zaz lodzi'), isEmpty);
      expect(await find('z'), isEmpty);
      expect(await find('w'), hasLength(1));
      for (final none in ['?! 😀', '❤️']) {
        await expectLater(find(none), failsWith('no_words'));
      }
      expect(await find('zazol ❤️'), hasLength(1));
    });

    test('the matches are marked in the text as it was written', () async {
      await put('😀 Łódź, łódka');
      final h = (await phone.app.searchMessages('łód')).hits.single;
      final runes = h.snippet.runes.toList();
      expect(h.snippet, '😀 Łódź, łódka');
      expect([for (final (a, b) in h.ranges) String.fromCharCodes(runes.sublist(a, b))], ['Łódź', 'łódka']);
      expect((h.sender, h.conversationId, h.own), ('Ola', testChannel, false));
    });

    test('a long message is cut around the first match', () {
      final text = '${'a ' * 100}kot ${'b ' * 100}';
      final s = searchSnippet(text, text.replaceFirst('kot', '[kot]'), '[', ']');
      expect((s.text.length, s.ranges.single), (160, (40, 43)));
      expect(s.text.substring(40, 43), 'kot');
      final end = searchSnippet('${'a ' * 100}kot', '${'a ' * 100}[kot]', '[', ']');
      expect((end.text.length, end.ranges.single), (160, (157, 160)));
      expect(searchSnippet('other', '[kot]', '[', ']').ranges, isEmpty);
    });

    test('messages that move to their contact are found there, a double once', () async {
      final short = 'd:${alice.substring(0, 12)}';
      RadioMessagesCompanion m(String conv, String body) => RadioMessagesCompanion.insert(
          conversation: conv, dedup: dedupKey(conv, 1, 0, body), body: body, ts: 1, senderTs: 1);
      await db.storeMessage(m(short, 'kot one'));
      await db.storeMessage(m(short, 'kot two'));
      await db.storeMessage(m('d:$alice', 'kot two'));
      await db.putContact(RadioContactsCompanion.insert(publicKey: alice, name: 'Alice', type: 1));
      expect(await find('kot'), unorderedEquals(['kot one', 'kot two']));
      expect(await find('kot', conv: 'd:$alice'), hasLength(2));
    });

    test('one chat only; pages neither repeat nor skip', () async {
      for (var i = 0; i < 7; i++) {
        await put('kot $i', conv: i.isEven ? testChannel : 'd:$alice');
      }
      expect(await find('kot', conv: 'd:$alice'), ['kot 5', 'kot 3', 'kot 1']);
      final seen = <String>[];
      String? next;
      do {
        final r = await phone.app.searchMessages('kot', before: next, limit: 3);
        seen.addAll([for (final h in r.hits) h.snippet]);
        next = r.next;
      } while (next != null);
      expect(seen, [for (var i = 6; i >= 0; i--) 'kot $i']);
      // Out of the radio's queue: stored later, sent earlier.
      await put('kot late', at: 5);
      expect((await find('kot')).last, 'kot late');
    });

    test('blocked senders and what was deleted are not found; a completed text is', () async {
      await db.putContact(RadioContactsCompanion.insert(publicKey: alice, name: 'Alice', type: 1));
      await put('kot a', conv: 'd:$alice', sender: null);
      await put('kot b', conv: 'd:$alice', sender: null, own: true);
      await put('kot c', sender: 'Ola');
      await put('kot d', sender: 'Ala');
      await phone.app.blockSender(name: 'Ola');
      await phone.app.setContactState(alice, blocked: true);
      expect(await find('kot'), ['kot d']);
      await phone.app.unblockName('Ola');
      expect(await find('kot'), ['kot d', 'kot c']);
      await db.deleteChannel(testChannel.substring(2));
      expect(await find('kot'), isEmpty);
      final long = 'x' * 120;
      RadioMessagesCompanion m(String body, bool cut) => RadioMessagesCompanion.insert(
          conversation: testChannel, dedup: dedupKey(testChannel, 1, 0, body), body: body, ts: 1, senderTs: 1, cut: Value(cut));
      await db.storeMessage(m(long, true));
      await db.storeMessage(m('$long pies', false));
      expect(await find('pies'), hasLength(1));
    });
  });

  group('profiles', () {
    const mentions = NotifyProfile(id: '', name: 'Mentions', rules: [NotifyRule(NotifyRuleType.mention)]);
    Future<ConversationSummary> channel(bool Function(ConversationSummary c) ok) => phone.app
        .watchConversations()
        .map((l) => l.where((c) => c.id == testChannel).firstOrNull)
        .firstWhere((c) => c != null && ok(c))
        .timeout(const Duration(seconds: 5))
        .then((c) => c!);

    test('a channel with one alerts and counts only what passes', () async {
      phone.startService();
      await phone.openApp();
      await phone.live();
      final p = await phone.app.saveNotifyProfile(mentions);
      await phone.app.setChannelNotify(testChannel, ChannelNotify.profile(p.id));
      radio.receiveChannel(0, 'Ola: hello all');
      radio.receiveChannel(0, 'Ola: hello MAREK');
      radio.receiveDirect(alice, 'hello you');
      await until(() => phone.alerts.length == 2);
      expect([for (final (a, _) in phone.alerts) a.preview], ['hello MAREK', 'hello you']);
      var c = await channel((c) => c.unreadCount == 2);
      expect((c.attentionCount, c.notify), (1, ChannelNotify.profile(p.id)));

      // A change of the profile counts at once, here and in the service.
      await phone.app.saveNotifyProfile(
          const NotifyProfile(id: '', name: 'Mentions', rules: [NotifyRule(NotifyRuleType.sender, 'ola')]), id: p.id);
      await channel((c) => c.attentionCount == 2);
      radio.receiveChannel(0, 'Ola: hello again');
      await until(() => phone.alerts.length == 3);

      // A mute takes the profile away; a profile unmutes.
      await phone.app.setChannelNotify(testChannel, const ChannelNotify.muted());
      c = await channel((c) => c.muted);
      expect((c.attentionCount, c.notifyProfile), (0, null));
      await phone.app.setChannelNotify(testChannel, ChannelNotify.profile(p.id));
      expect((await channel((c) => !c.muted)).notifyProfile, p.id);

      expect(await phone.app.deleteNotifyProfile(p.id), [testChannel]);
      c = await channel((c) => c.notifyProfile == null);
      expect(c.attentionCount, c.unreadCount);
      await expectLater(phone.app.setChannelNotify(testChannel, ChannelNotify.profile(p.id)), failsWith('not_known'));
    });

    test('any of the profiles: one is enough, also one made later (B16)', () async {
      phone.startService();
      await phone.openApp();
      await phone.live();
      await phone.app.setChannelNotify(testChannel, const ChannelNotify.anyProfile());
      radio.receiveChannel(0, 'Ola: no profile yet');
      await until(() => phone.alerts.length == 1);
      final m = await phone.app.saveNotifyProfile(mentions);
      radio.receiveChannel(0, 'Ola: storm');
      radio.receiveChannel(0, 'Ola: hello Marek');
      await until(() => phone.alerts.length == 2);
      final both = await phone.app.saveNotifyProfile(const NotifyProfile(
          id: '', name: 'Both', matchAll: true, rules: [NotifyRule(NotifyRuleType.sender, 'ola'), NotifyRule(NotifyRuleType.text, 'storm')]));
      radio.receiveChannel(0, 'Ewa: storm');
      radio.receiveChannel(0, 'Ola: the storm');
      await until(() => phone.alerts.length == 3);
      expect([for (final (a, _) in phone.alerts) a.preview], ['no profile yet', 'hello Marek', 'the storm']);
      // Of the five, these pass now: "storm" and "the storm" by Ola, and the mention.
      var c = await channel((c) => c.unreadCount == 5);
      expect((c.attentionCount, c.notify), (3, const ChannelNotify.anyProfile()));

      // Deleting one leaves the others; without any, every message counts.
      expect(await phone.app.deleteNotifyProfile(both.id), isEmpty);
      c = await channel((c) => c.attentionCount == 1);
      expect(c.notify, const ChannelNotify.anyProfile());
      await phone.app.deleteNotifyProfile(m.id);
      c = await channel((c) => c.attentionCount == 5);
      expect(c.notify, const ChannelNotify.anyProfile());
    });

    test('one deleted while another radio was open, or not readable: every message', () async {
      phone.startService();
      await phone.openApp();
      await phone.live();
      final p = await phone.app.saveNotifyProfile(mentions);
      await phone.app.setChannelNotify(testChannel, ChannelNotify.profile(p.id));
      await phone.library.deleteProfile(p.id);
      radio.receiveChannel(0, 'Ola: hello all');
      await until(() => phone.alerts.length == 1);
      final c = await channel((c) => c.unreadCount == 1);
      expect((c.attentionCount, c.notify), (1, const ChannelNotify.all()));
      final f = File('${phone.dir.path}/library.json')..deleteSync();
      Directory(f.path).createSync();
      radio.receiveChannel(0, 'Ola: hello two');
      await until(() => phone.alerts.length == 2);
      Directory(f.path).deleteSync();
    });

    test('a new name of the radio counts at once for mentions', () async {
      phone.startService();
      await phone.openApp();
      await phone.live();
      final p = await phone.app.saveNotifyProfile(mentions);
      await phone.app.setChannelNotify(testChannel, ChannelNotify.profile(p.id));
      radio.receiveChannel(0, 'Ola: hello Zenon');
      final counts = <int>[];
      final sub = phone.app.watchConversations().listen((l) => counts.add(l.firstWhere((c) => c.id == testChannel).attentionCount));
      await channel((c) => c.unreadCount == 1 && c.attentionCount == 0);
      await phone.app.configureRadio(name: 'Zenon');
      await until(() => counts.lastOrNull == 1);
      await sub.cancel();
    });

    test('a paused list asks for nothing, and is right again afterwards', () async {
      await phone.openApp();
      final db = phone.backend.db;
      await db.replaceChannelSlots({0: (id: testChannel.substring(2), name: '#test')});
      final seen = <int>[];
      final sub = phone.app.watchConversations().listen((l) => seen.add(l.single.unreadCount));
      await until(() => seen.isNotEmpty);
      sub.pause();
      for (var i = 0; i < 5; i++) {
        await db.storeMessage(RadioMessagesCompanion.insert(
            conversation: testChannel, dedup: '$i', body: 'kot', ts: i, senderTs: i));
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
      sub.resume();
      await until(() => seen.last == 5);
      expect(seen, [0, 5]);
      await sub.cancel();
    });

    test('a cut message alerts: its lost end may have passed', () async {
      phone.startService(transport: () => SimTransport(radio, mtu: 176, readBackWorks: false));
      await phone.openApp();
      await phone.live();
      final p = await phone.app.saveNotifyProfile(mentions);
      await phone.app.setChannelNotify(testChannel, ChannelNotify.profile(p.id));
      radio.receiveChannel(0, 'Ola: hello ${'x' * 160} Marek');
      await until(() => phone.alerts.length == 1);
      expect(phone.alerts.single.$1.preview, isNot(contains('Marek')));
    });

    test('a damaged file is kept aside, and the list works again', () async {
      final f = File('${phone.dir.path}/library.json');
      final l = SettingsLibrary(phone.dir);
      for (final bad in [[0xC3, 0x28], '[]'.codeUnits, '{"a'.codeUnits]) {
        f.writeAsBytesSync(bad);
        expect(await l.profiles(), isEmpty);
        await l.saveProfile(mentions);
        expect(await l.profiles(), hasLength(1));
        expect(File('${f.path}.damaged').readAsBytesSync(), bad);
      }
      l.close();
    });

    test('what the server refuses is refused here', () async {
      final l = SettingsLibrary(phone.dir);
      final p = await l.saveProfile(mentions);
      await expectLater(l.saveProfile(const NotifyProfile(id: '', name: ' mentions ', rules: [NotifyRule(NotifyRuleType.mention)])), failsWith('profile_exists'));
      expect((await l.saveProfile(mentions, id: p.id)).id, p.id);
      for (final bad in [
        const NotifyProfile(id: '', name: ' ', rules: [NotifyRule(NotifyRuleType.mention)]),
        const NotifyProfile(id: '', name: 'x', rules: []),
        const NotifyProfile(id: '', name: 'x', rules: [NotifyRule(NotifyRuleType.text, ' ')]),
      ]) {
        await expectLater(l.saveProfile(bad), failsWith('invalid_input'));
      }
      await Future.wait([for (var i = 1; i < notifyProfilesMax; i++) l.saveProfile(NotifyProfile(id: '', name: 'p$i', rules: mentions.rules))]);
      expect(await l.profiles(), hasLength(notifyProfilesMax));
      await expectLater(l.saveProfile(const NotifyProfile(id: '', name: 'one more', rules: [NotifyRule(NotifyRuleType.mention)])), failsWith('too_many_profiles'));
      l.close();
    });

    test('rules of a newer version are told, broken entries left out', () {
      final d = LibraryData.fromJson({
        'profiles': [
          5,
          {'id': 'a', 'name': 'A', 'match': 'all', 'rules': [{'type': 'mention'}, {'type': 'moon'}]},
        ],
        'presets': 2,
        'analyzers': [{'id': 7, 'name': 'x', 'url': 'u'}, {'id': 'y'}],
      });
      expect((d.profiles.single.hasUnknownRules, d.profiles.single.matchAll, d.nextAnalyzer), (true, true, 8));
      final again = LibraryData.fromJson(d.toJson());
      expect(again.profiles.single.hasUnknownRules, isTrue);
      expect(again.profiles.single.rules, d.profiles.single.rules);
    });
  });

  group('analyzer presets for a library of before (B21)', () {
    const letsmesh = {'id': 1, 'name': 'Letsmesh Analyzer', 'url': 'https://analyzer.letsmesh.net/packets?packet_hash={packetHash}'};
    List<String> names(LibraryData d) => [for (final a in d.analyzers) a.name];

    test('the new ones are added once; one deleted afterwards stays away', () async {
      final f = File('${phone.dir.path}/library.json');
      await f.writeAsString(jsonEncode({'version': 1, 'nextAnalyzer': 2, 'analyzers': [letsmesh]}));
      final l = SettingsLibrary(phone.dir);
      final all = (await l.load()).analyzers;
      expect([for (final a in all) (a.id, a.urlTemplate.replaceAll('{packetHash}', 'AB'))], [
        (1, 'https://analyzer.letsmesh.net/packets?packet_hash=AB'),
        (2, 'https://meshcore-analyzer.eu/#packets?packet=AB'),
        (3, 'https://analyzer.meshcore-polska.pl/#packets?packet=AB'),
        (4, 'https://analyzer.marwoj.net/#/packets/AB'),
      ]);
      expect(all.any((a) => a.isDefault || a.isDisabled), isFalse);
      expect((await l.load()).hasFirstAnalyzersOnly, isTrue);
      await l.deleteAnalyzer(3);
      expect([for (final a in (await SettingsLibrary(phone.dir).load()).analyzers) a.id], [1, 2, 4]);
      l.close();
    });

    test('a site the user has is not added again, its star stays; a name in use is not used twice', () {
      final d = LibraryData.fromJson({
        'nextAnalyzer': 9,
        'analyzers': [
          {'id': 5, 'name': 'Mine', 'url': 'https://analyzer.marwoj.net/#/p/{packetHash}', 'default': true},
          {'id': 6, 'name': 'Meshcore-Polska', 'url': 'https://other.example/{packetHash}'},
        ],
      });
      expect(names(d), ['Mine', 'Meshcore-Polska', 'MeshCore Analyzer EU', 'analyzer.meshcore-polska.pl']);
      expect([for (final a in d.analyzers) a.id], [5, 6, 9, 10]);
      expect((d.nextAnalyzer, d.analyzers.first.isDefault), (11, true));
      expect(names(LibraryData.fromJson(d.toJson())), names(d));
    });

    test('a list copied from a server is left alone', () {
      final d = LibraryData.fromJson({
        'analyzers': [letsmesh],
        'sources': {'analyzers': {'server': 's', 'name': 'S', 'at': 1}},
      });
      expect(names(d), ['Letsmesh Analyzer']);
      expect(names(LibraryData.fromJson({...d.toJson()}..remove('sources'))), ['Letsmesh Analyzer']);
    });
  });

  test('analyzers: the first one is there, the rest is the user\'s', () async {
    await phone.openApp();
    final app = phone.app;
    for (final a in await app.analyzerList()) {
      if (a.id != 1) await app.deleteAnalyzer(a.id);
    }
    expect((await app.analyzers()).single.urlFor('AB'), 'https://analyzer.letsmesh.net/packets?packet_hash=AB');
    final b = await app.createAnalyzer(name: ' Beta ', urlTemplate: 'https://b.example/{packetHash}');
    expect([for (final a in await app.analyzerList()) a.name], ['Beta', 'Letsmesh Analyzer']);
    Matcher invalid(String field, String reason) =>
        throwsA(isA<ActionFailed>().having((e) => (e.field, e.reason), 'why', (field, reason)));
    await expectLater(app.createAnalyzer(name: 'Beta', urlTemplate: 'https://c.example/{packetHash}'), invalid('name', 'taken'));
    await expectLater(app.updateAnalyzer(b.id, name: ' '), invalid('name', 'required'));
    await expectLater(app.updateAnalyzer(b.id, urlTemplate: 'ftp://x'), invalid('url_template', 'invalid_scheme'));
    await expectLater(app.updateAnalyzer(b.id, urlTemplate: 'https://x'), invalid('url_template', 'missing_placeholder'));
    await app.setDefaultAnalyzer(b.id);
    await app.setDefaultAnalyzer(1);
    expect([for (final a in await app.analyzerList()) a.isDefault], [false, true]);
    await app.updateAnalyzer(1, disabled: true);
    expect([for (final a in await app.analyzers()) a.name], ['Beta']);
    expect([for (final a in await app.deleteAnalyzer(b.id)) a.id], [1]);
    await app.deleteAnalyzer(1);
    // Deleted for good, also after a restart, and an id does not come back.
    expect(await SettingsLibrary(phone.dir).analyzers(), isEmpty);
    expect((await app.createAnalyzer(name: 'New', urlTemplate: 'https://n.example/{packetHash}')).id, b.id + 1);
    await expectLater(app.setDefaultAnalyzer(99), failsWith('not_known'));
  });
}
