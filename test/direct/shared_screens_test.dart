// The screens shared with server mode, opened for a radio of the phone's own:
// nothing speaks of a server, and what a radio cannot do is not offered.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mc_app/app.dart';
import 'package:mc_app/app_providers.dart';
import 'package:mc_app/core/backend/mesh_backend.dart';
import 'package:mc_app/core/storage/config_store.dart';
import 'package:mc_app/features/channels/channel_actions.dart';
import 'package:mc_app/features/channels/channel_info_page.dart';
import 'package:mc_app/features/common/ui_helpers.dart';
import 'package:mc_app/features/contacts/add_contact.dart';
import 'package:mc_app/features/contacts/blocked_page.dart';
import 'package:mc_app/features/contacts/contact_details_page.dart';
import 'package:mc_app/features/contacts/contact_links.dart';
import 'package:mc_app/features/contacts/contacts_page.dart';
import 'package:mc_app/features/contacts/paths_page.dart';
import 'package:mc_app/features/contacts/pending_page.dart';
import 'package:mc_app/features/conversations/messages_page.dart';
import 'package:mc_app/features/direct/device_config.dart';
import 'package:mc_app/features/direct/direct_backend.dart';
import 'package:mc_app/features/radio/hop_picker.dart';
import 'package:mc_app/features/radio/message_settings_page.dart';
import 'package:mc_app/features/radio/radio_tab.dart';
import 'package:mc_app/features/servers/server_config.dart';
import 'package:mc_app/l10n/app_localizations.dart';

import '../chat_widgets_test.dart' show FakeBackend;

final radioId = 'ab' * 32, bob = 'b0' * 32, carol = 'c0' * 32;
const chan = 'c:kaaaaaaaaaaaaaaaa';

/// Answers like a radio: what it cannot do yet throws.
class _Radio extends FakeBackend {
  _Radio({this.contactsList = const []})
      : super(
            conversation: const ConversationSummary(
                id: chan, kind: ConversationKind.channel, name: '#test', unreadCount: 0, attentionCount: 0, muted: false, favorite: false));
  final List<Contact> contactsList;
  final notify = <ChannelNotify>[];
  final joined = <String?>[];
  final settings = <Map<DmRetryField, int>>[];

  Capabilities can = DirectBackend.capabilitiesOfRadio;
  @override
  Capabilities get capabilities => can;
  @override
  Future<Capabilities> loadCapabilities() async => can;
  @override
  Future<WebUiSupport> webUiSupport() async => WebUiSupport.none;
  @override
  Stream<List<Contact>> watchContacts() => Stream.value(contactsList);
  @override
  Stream<Contact?> watchContact(String publicKey) =>
      Stream.value(contactsList.where((c) => c.publicKey == publicKey).firstOrNull);
  @override
  Future<List<PendingContact>> pendingContacts() async =>
      [PendingContact(publicKey: 'dd' * 32, name: 'Dan', type: NodeType.chat)];
  @override
  Future<Map<String, String>> approvePending(List<String> keys) async => {for (final k in keys) k: 'contacts_full'};
  @override
  Future<AutoAddPolicy> autoAddPolicy() async => policy;
  AutoAddPolicy policy = const AutoAddPolicy(
      manual: false, supported: true, types: {'chat': true, 'repeater': true, 'room': true, 'sensor': true}, overwriteOldest: false);
  @override
  Future<BlockedList> blocklist() async => const BlockedList(names: [BlockedName(name: 'Ola')], contacts: []);
  @override
  Future<List<SavedPath>> savedPaths(String publicKey) async => const [];
  @override
  Future<ChannelInfo> channelInfo(String conversationId) async =>
      ChannelInfo(id: conversationId.substring(2), conversationId: conversationId, name: '#test', slot: 1);
  @override
  Future<RadioDetails?> radioDetails() async =>
      RadioDetails(publicKey: radioId, name: 'Me', channelsUsed: 1, channelsMax: 8, hashSize: 1);
  @override
  Future<DmRetrySettings> dmRetry() async => DmRetrySettings.defaults;
  @override
  Future<DmRetrySettings> setDmRetry(Map<DmRetryField, int> changes) async {
    settings.add(changes);
    return DmRetrySettings({...DmRetrySettings.defaults.values, ...changes});
  }

  @override
  Future<void> setChannelNotify(String conversationId, ChannelNotify n) async => notify.add(n);
  @override
  Future<String> addChannel(ChannelInvite invite, {String? region}) async {
    joined.add(region);
    return chan;
  }
}

class _Config extends ConfigNotifier {
  _Config(this.cfg);
  final AppConfig cfg;
  @override
  Future<AppConfig> build() async => cfg;
}

final radioConfig = AppConfig(directMode: true, devices: [
  DeviceConfig(publicKey: radioId, name: 'Heltec', addresses: const [TcpAddress('h', 1)], connect: true),
]);
const serverConfig = AppConfig(servers: [ServerConfig(id: 's', name: 'Home', baseUrl: 'https://x.example')]);

void main() {
  final people = [
    Contact(publicKey: bob, name: 'Bob', type: NodeType.chat, onDevice: true, path: 'a1', outPathLen: 1, hashSize: 1, lat: 50, lon: 20, conversationId: 'd:$bob'),
    Contact(publicKey: carol, name: 'Carol', type: NodeType.repeater, onDevice: false, conversationId: 'd:$carol'),
  ];

  Future<ProviderContainer> show(WidgetTester t, Widget home, _Radio b, {Locale locale = const Locale('en'), AppConfig? config}) async {
    t.view.physicalSize = const Size(400 * 3, 2400 * 3); // whole pages
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(ProviderScope(
      key: UniqueKey(),
      overrides: [
        backendProvider.overrideWith((ref, id) async => b),
        configProvider.overrideWith(() => _Config(config ?? radioConfig)),
      ],
      child: MaterialApp(
        locale: locale,
        localizationsDelegates: McApp.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: home,
      ),
    ));
    final c = ProviderScope.containerOf(t.element(find.byWidget(home)));
    await c.read(configProvider.future);
    await t.pumpAndSettle();
    return c;
  }

  /// A button that runs [f] with the context and ref of a page.
  Widget runner(Future<void> Function(BuildContext c, WidgetRef ref) f) => Scaffold(
      body: Consumer(builder: (c, ref, _) {
        ref.watch(roleProvider(radioId));
        ref.watch(conversationsProvider(radioId));
        return TextButton(onPressed: () => f(c, ref), child: const Text('go'));
      }));

  /// Every text and hint on the screen.
  List<String> words(WidgetTester t) => [
        for (final w in t.widgetList<Text>(find.byType(Text))) w.data ?? w.textSpan?.toPlainText() ?? '',
        for (final w in t.widgetList<Tooltip>(find.byType(Tooltip))) w.message ?? '',
        for (final w in t.widgetList<InfoHint>(find.byType(InfoHint))) w.message,
      ];
  final ofServer = RegExp(r'server|serwer|cache|w pamięci', caseSensitive: false);
  void noServer(WidgetTester t) {
    final all = words(t);
    expect(all.where((s) => s.isNotEmpty), isNotEmpty);
    expect(all.where(ofServer.hasMatch), isEmpty);
  }

  for (final locale in const [Locale('en'), Locale('pl')]) {
    final l10n = lookupAppLocalizations(locale);

    group('no word of a server ($locale)', () {
      final pages = <String, Widget Function()>{
        'contacts': () => ContactsPage(serverId: radioId),
        'contact on the radio': () => ContactDetailsPage(serverId: radioId, publicKey: bob),
        'contact on the phone': () => ContactDetailsPage(serverId: radioId, publicKey: carol),
        'paths': () => PathsPage(serverId: radioId, publicKey: bob),
        'pending': () => PendingPage(serverId: radioId),
        'blocked': () => BlockedPage(serverId: radioId),
        'add by key': () => ManualAddPage(serverId: radioId),
        'channel': () => ChannelInfoPage(serverId: radioId, conversationId: chan),
        'chat': () => MessagesPage(serverId: radioId, conversationId: chan),
        'message settings': () => MessageSettingsPage(serverId: radioId),
        'radio tab': () => RadioTab(serverId: radioId),
      };
      for (final p in pages.entries) {
        testWidgets(p.key, (t) async {
          await show(t, p.value(), _Radio(contactsList: people), locale: locale);
          expect(find.byIcon(Icons.error_outline), findsNothing);
          noServer(t);
          for (final e in t.widgetList(find.byType(ExpansionTile)).toList()) {
            await t.tap(find.byWidget(e));
            await t.pumpAndSettle();
            noServer(t);
          }
        });
      }

      testWidgets('sheets: a contact, a signed advert, the filter, a repeater', (t) async {
        final b = _Radio(contactsList: people);
        final sheets = <Future<void> Function(BuildContext c, WidgetRef ref)>[
          (c, ref) => confirmAddContact(c, ref, radioId, ContactInvite(uri: 'x', publicKey: bob, name: 'Bob')),
          (c, ref) => confirmAddContact(c, ref, radioId, const ContactInvite(uri: 'meshcore://00')),
          (c, ref) => searchRepeater(c, people, radio: true),
        ];
        for (final f in sheets) {
          await show(t, runner(f), b, locale: locale);
          await t.tap(find.text('go'));
          await t.pumpAndSettle();
          expect(words(t).length, greaterThan(2));
          noServer(t);
        }
        await show(t, ContactsPage(serverId: radioId), b, locale: locale);
        await t.tap(find.byTooltip(l10n.filterTitle));
        await t.pumpAndSettle();
        expect(find.text(l10n.filterPhone), findsOneWidget);
        noServer(t);
      });

      testWidgets('deleting a contact and a channel', (t) async {
        await show(t, ContactDetailsPage(serverId: radioId, publicKey: bob), _Radio(contactsList: people), locale: locale);
        await t.tap(find.byType(PopupMenuButton<String>));
        await t.pumpAndSettle();
        noServer(t);
        await t.tap(find.text(l10n.deleteContact));
        await t.pumpAndSettle();
        expect(find.text(l10n.deleteFromRadioPhone), findsOneWidget);
        noServer(t);
        await show(t, ChannelInfoPage(serverId: radioId, conversationId: chan), _Radio(), locale: locale);
        await t.tap(find.text(l10n.channelDelete));
        await t.pumpAndSettle();
        expect(find.text(l10n.channelDeleteBodyRadio), findsOneWidget);
        noServer(t);
      });
    });

    test('every code of a radio has words ($locale)', () {
      for (final code in const [
        'radio_offline', 'radio_timeout', 'refused_by_radio', 'app_internal', 'not_supported', 'contacts_full', 'own_key',
        'protected', 'not_on_device', 'invalid_advert', 'no_advert', 'invalid_input', 'not_known', 'channel_key_missing',
        'no_free_slot', 'channel_exists', 'channel_changed',
      ]) {
        final text = channelErrorText(l10n, ActionFailed(code));
        expect(text, isNot(contains(code)));
        expect(ofServer.hasMatch(text), isFalse, reason: text);
      }
    });
  }

  final en = lookupAppLocalizations(const Locale('en'));

  testWidgets('a channel alerts always or never: no profiles', (t) async {
    final b = _Radio();
    await show(t, ChannelInfoPage(serverId: radioId, conversationId: chan), b);
    expect(find.text(en.channelRegion), findsNothing);
    await t.tap(find.text(en.notifyChannelTitle));
    await t.pumpAndSettle();
    expect(find.text(en.notifyProfilesManage), findsNothing);
    expect(find.byType(RadioListTile<ChannelNotify>), findsNWidgets(2));
    await t.tap(find.text(en.notifyModeMuted));
    await t.pumpAndSettle();
    expect(b.notify, [const ChannelNotify.muted()]);
  });

  testWidgets('a shared channel with a region: said, and joined without it', (t) async {
    final b = _Radio();
    await show(t, runner((c, ref) => confirmJoinChannel(c, ref, radioId, ChannelInvite(name: 'Ekipa', key: '1a' * 16, regionScope: '#pl'))), b);
    await t.tap(find.text('go'));
    await t.pumpAndSettle();
    expect(find.text(en.channelRegionNotOverRadio('pl')), findsOneWidget);
    expect(find.byType(CheckboxListTile), findsNothing);
    await t.tap(find.text(en.channelJoin));
    await t.pumpAndSettle();
    expect(b.joined, [null]);
  });

  testWidgets('retries are saved, without the grace period', (t) async {
    final b = _Radio();
    await show(t, MessageSettingsPage(serverId: radioId), b);
    expect(find.byKey(const Key('dm-retry-gracePeriod')), findsNothing);
    await t.enterText(find.descendant(of: find.byKey(const Key('dm-retry-directMaxRetries')), matching: find.byType(TextField)), '2');
    await t.pump();
    await t.tap(find.text(en.save));
    await t.pumpAndSettle();
    expect(b.settings, [{DmRetryField.directMaxRetries: 2}]);
    expect(find.text(en.messageSettingsSavedRadio), findsOneWidget);
  });

  testWidgets('auto-ignore is on the card whenever some nodes are left out', (t) async {
    final b = _Radio();
    Future<void> open() async {
      await show(t, PendingPage(serverId: radioId), b);
      await t.tap(find.text(en.autoAddTitle));
      await t.pumpAndSettle();
    }

    await open();
    expect(find.text(en.autoIgnore), findsNothing);
    b.policy = const AutoAddPolicy(manual: false, supported: true, types: {'chat': true, 'repeater': false}, autoIgnore: true);
    await open();
    expect(find.text(en.autoIgnore), findsOneWidget);
    // No type left is manual approval; the types stay to be picked again.
    b.policy = const AutoAddPolicy(manual: true, supported: true, types: {'chat': false, 'repeater': false});
    await open();
    expect(find.byType(FilterChip), findsNWidgets(4));
  });

  testWidgets('why a waiting node was not added is said in words', (t) async {
    await show(t, PendingPage(serverId: radioId), _Radio());
    await t.tap(find.text('Dan'));
    await t.pump();
    await t.tap(find.text(en.approveN(1)));
    await t.pumpAndSettle();
    expect(find.textContaining(en.errContactsFull), findsOneWidget);
  });

  testWidgets('a server keeps its screens as they were', (t) async {
    final b = _Radio(contactsList: people)..can = Capabilities.unknown;
    await show(t, PathsPage(serverId: 's', publicKey: bob), b, config: serverConfig);
    expect(find.text(en.savedPaths), findsOneWidget);
    await show(t, ManualAddPage(serverId: 's'), b, config: serverConfig);
    expect(find.text(en.addToCacheOnly), findsOneWidget);
    await show(t, MessageSettingsPage(serverId: 's'), b, config: serverConfig);
    expect(find.byKey(const Key('dm-retry-gracePeriod')), findsOneWidget);
    expect(find.text(en.dmRetryIntro), findsOneWidget);
    await show(t, ChannelInfoPage(serverId: 's', conversationId: chan), b, config: serverConfig);
    expect(find.text(en.channelRegion), findsOneWidget);
  });

  test('where a link can be added', () {
    final both = AppConfig(directMode: true, devices: radioConfig.devices, servers: const [
      ServerConfig(id: 's', name: 'Home', baseUrl: 'https://x.example'),
      ServerConfig(id: 'v', name: 'Demo', baseUrl: 'https://y.example', role: 'viewer'),
    ]);
    // An unpaired server is not active; see ServerConfig.active.
    final servers = [for (final s in both.servers) if (s.active && s.role != 'viewer') s.name];
    expect(linkTargets(both, directBuilt: true).map((t) => t.name), [...servers, 'Heltec']);
    expect(linkTargets(both, directBuilt: false).map((t) => t.name), servers);
    final off = both.copyWith(devices: [both.devices.single.copyWith(connect: false)]);
    expect(linkTargets(off, directBuilt: true).map((t) => t.name), servers);
  });
}
