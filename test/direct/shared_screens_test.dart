// The screens shared with server mode, opened for a radio of the phone's own:
// nothing speaks of a server, and what a radio cannot do is not offered.
import 'dart:async';
import 'dart:io' show Directory;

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
import 'package:mc_app/features/contacts/cleanup_page.dart';
import 'package:mc_app/features/contacts/contact_details_page.dart';
import 'package:mc_app/features/contacts/contact_links.dart';
import 'package:mc_app/features/contacts/contacts_page.dart';
import 'package:mc_app/features/contacts/paths_page.dart';
import 'package:mc_app/features/contacts/pending_page.dart';
import 'package:mc_app/features/conversations/message_actions.dart';
import 'package:mc_app/features/conversations/messages_page.dart';
import 'package:mc_app/features/direct/device_config.dart';
import 'package:mc_app/features/direct/direct_backend.dart';
import 'package:mc_app/features/direct/library_sync.dart';
import 'package:mc_app/features/direct/observer/observer_config.dart';
import 'package:mc_app/features/direct/observer/radio_observer.dart' show BrokerProblem;
import 'package:mc_app/features/direct/settings_library.dart';
import 'package:mc_app/features/direct/ui/copy_page.dart';
import 'package:mc_app/features/direct/ui/take_contacts_page.dart';
import 'package:mc_app/features/direct/ui/library_page.dart';
import 'package:mc_app/features/map/route_map_page.dart';
import 'package:mc_app/features/notifications/notify_profiles_page.dart';
import 'package:mc_app/features/radio/analyzers_page.dart';
import 'package:mc_app/features/radio/hop_picker.dart';
import 'package:mc_app/features/radio/message_settings_page.dart';
import 'package:mc_app/features/radio/observer_page.dart';
import 'package:mc_app/features/radio/radio_page.dart';
import 'package:mc_app/features/radio/radio_params_page.dart';
import 'package:mc_app/features/radio/radio_tab.dart';
import 'package:mc_app/features/radio/regions_page.dart';
import 'package:mc_app/features/radio/repeater_console.dart';
import 'package:mc_app/features/radio/repeater_console_page.dart';
import 'package:mc_app/features/radio/repeater_neighbours_page.dart';
import 'package:mc_app/features/radio/repeater_regions_page.dart';
import 'package:mc_app/features/radio/repeater_settings.dart';
import 'package:mc_app/features/radio/repeater_settings_page.dart';
import 'package:mc_app/features/radio/repeaters_page.dart';
import 'package:mc_app/features/rooms/room_settings_page.dart';
import 'package:mc_app/features/rooms/rooms_page.dart';
import 'package:mc_app/features/search/search_page.dart';
import 'package:mc_app/features/servers/server_config.dart';
import 'package:mc_app/l10n/app_localizations.dart';

import '../chat_widgets_test.dart' show FakeBackend;
import '../repeater_console_test.dart' show MemoryCliStore;
import '../repeater_settings_test.dart' show MemorySettingsStore;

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
  final regionList = <RegionInfo>[];
  @override
  Future<List<RegionInfo>> regions() async => [...regionList];
  @override
  Future<void> deleteRegion(int id) async => regionList.removeWhere((r) => r.id == id);
  @override
  Future<RegionInfo> addRegion(String name) async {
    final r = RegionInfo(id: regionList.length + 1, name: name);
    regionList.add(r);
    return r;
  }

  @override
  Future<ChannelResendSettings> channelResend() async => ChannelResendSettings.defaults;
  final joined = <String?>[];
  @override
  Future<Contact> addContact(ContactInvite invite, {bool toCache = false}) async => throw const ActionFailed('contacts_full');
  final settings = <Map<DmRetryField, int>>[];

  final profiles = <NotifyProfile>[const NotifyProfile(id: 'p', name: 'Me', rules: [NotifyRule(NotifyRuleType.mention)])];
  final deleted = <Object>[];
  @override
  Future<List<NotifyProfile>> notifyProfiles() async => [...profiles];
  @override
  Future<List<String>> deleteNotifyProfile(String id) async {
    deleted.add(id);
    return const [];
  }

  ObserverState observerNow = ObserverState(
    config: const ObserverConfig(enabled: true, iata: '', advertIntervalHours: 0, wifiOnly: false),
    status: const ObserverRunState(enabled: true, running: false, reason: 'radio_away'),
    brokers: const [
      ObserverBrokerInfo(id: 1, name: 'EU', host: 'eu.example', port: 443, preset: 'eu', tokenAuth: true, useTls: true, lastError: 'needs_iata'),
      ObserverBrokerInfo(id: 2, name: 'Mine', host: 'own.example', port: 1883, username: 'me', hasPassword: true),
    ],
    presets: const [ObserverPresetInfo(id: 'eu', label: 'EU', host: 'eu.example', port: 443, requiresIata: true)],
  );
  final written = <ObserverBrokerWrite>[];
  @override
  Future<ObserverState> observer() async => observerNow;
  @override
  Future<ObserverBrokerInfo> saveObserverBroker(ObserverBrokerWrite write, {int? id}) async {
    written.add(write);
    return observerNow.brokers.first;
  }

  @override
  Future<List<AnalyzerInfo>> analyzerList() async =>
      const [AnalyzerInfo(id: 1, name: 'Mesh', urlTemplate: 'https://a.example/{packetHash}')];
  @override
  Future<List<AnalyzerInfo>> deleteAnalyzer(int id) async {
    deleted.add(id);
    return const [];
  }

  @override
  Future<SearchResults> searchMessages(String query, {String? conversationId, String? before, int limit = 50}) async =>
      throw const ActionFailed('no_words');

  RoomInfo roomNow = RoomInfo(
      publicKey: carol, name: 'Hill', conversationId: 'd:$carol', canPost: true, loggedIn: true, role: 'admin', hasPassword: true, autoLogin: true, stale: true);
  final logins = <(String?, bool)>[];
  bool savesPassword = true;
  @override
  Future<List<RoomInfo>> rooms() async => [roomNow];
  @override
  Future<RoomInfo> room(String publicKey) async => roomNow;
  @override
  Future<bool> loginRoom(String publicKey, String? password, {bool save = false}) async {
    logins.add((password, save));
    return savesPassword;
  }

  MeshOp<T> _done<T>(T v) => MeshOp(id: 'op', result: Future.value(v), cancellable: true, cancel: () async {});
  @override
  Future<MeshOp<RepeaterNeighbours>> repeaterNeighbours(String publicKey) async =>
      _done(const RepeaterNeighbours(total: 3, fetched: 1, neighbours: [RepeaterNeighbour(prefix: 'd1d2d3d4', snr: 5, secsAgo: 60)]));
  @override
  Future<MeshOp<RepeaterCliReply>> repeaterCli(String publicKey, String command, {String? confirmName}) async =>
      throw const ActionFailed('region_load');

  @override
  Future<MeshOp<RepeaterSettingsWritten>> writeRepeaterSettings(String publicKey, Map<String, String> values) async =>
      _done(RepeaterSettingsWritten(
          fields: {for (final k in values.keys) k: const RepeaterSettingWritten(status: 'applied')}, savedPassword: 'updated'));
  @override
  Future<MeshOp<RepeaterRegions>> repeaterRegions(String publicKey) async => _done(const RepeaterRegions(
      entries: [RepeaterRegion(name: '*', isRoot: true), RepeaterRegion(name: 'pl', depth: 1, parent: '*')], defaultScope: 'pl'));
  @override
  Future<MeshOp<RepeaterRegionNames>> repeaterRegionsAnonymous(String publicKey) async =>
      _done(const RepeaterRegionNames(regions: ['pl']));

  RepeaterInfo repeaterNow = RepeaterInfo(publicKey: carol, name: 'Carol', listed: true, sessionKnown: true);
  @override
  Future<List<RepeaterInfo>> repeaters() async => [repeaterNow];
  @override
  Future<RepeaterLogin> loginRepeater(String publicKey, String? password, {bool save = false}) async {
    repeaterNow = RepeaterInfo(publicKey: carol, name: 'Carol', listed: true, sessionKnown: true, loggedIn: true, permissions: 0);
    return const RepeaterLogin(role: 'guest', permissions: 0, nodeTime: 1000, warning: 'not_saved');
  }

  final cleaned = <String>[];
  @override
  Future<CleanupPreview> previewCleanup(CleanupScope scope, CleanupFilters filters) async => CleanupPreview(
      scope: scope, contacts: [CleanupContact(publicKey: bob, name: 'Bob', type: NodeType.chat, onDevice: true)],
      keptBack: 1, keptReasons: const {'favourite': 1});
  @override
  Future<MeshOp<CleanupResult>> cleanupContacts(CleanupScope scope, List<String> publicKeys) async {
    cleaned.addAll(publicKeys);
    return MeshOp(id: 'x', result: Future.value(const CleanupResult(deleted: 1, failed: 1)), cancellable: true, cancel: () async {},
        progress: const Stream.empty());
  }

  MessageDetails? details;
  @override
  Future<MessageDetails> messageDetails(String messageId) async => details!;

  final deletedContacts = <(String, String)>[];
  @override
  Future<void> deleteContact(String publicKey, String scope) async => deletedContacts.add((publicKey, scope));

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
  final taken = <String>[];
  @override
  Future<TakenContacts> takeContacts(List<Contact> contacts) async {
    taken.addAll([for (final c in contacts) c.name]);
    return (added: 1, updated: 0);
  }

  final kept = <String>[];
  @override
  Future<void> keepPending(List<String> keys) async => kept.addAll(keys);
  @override
  Future<AutoAddPolicy> autoAddPolicy() async => policy;
  AutoAddPolicy policy = const AutoAddPolicy(
      manual: false, supported: true, types: {'chat': true, 'repeater': true, 'room': true, 'sensor': true}, overwriteOldest: false);
  @override
  Future<BlockedList> blocklist() async => const BlockedList(names: [BlockedName(name: 'Ola')], contacts: []);
  @override
  Future<List<SavedPath>> savedPaths(String publicKey) async =>
      const [SavedPath(id: 1, path: 'a1b2', hashSize: 1, label: 'Hill', primary: true, order: 0)];
  @override
  Future<ChannelInfo> channelInfo(String conversationId) async =>
      ChannelInfo(id: conversationId.substring(2), conversationId: conversationId, name: '#test', slot: 1);
  @override
  Future<RadioDetails?> radioDetails() async =>
      RadioDetails(
          publicKey: radioId, name: 'Me', connected: connected, lat: lat, lon: lat, channelsUsed: 1, channelsMax: 8, hashSize: 1,
          params: const RadioParams(freq: 869.618, bw: 62.5, sf: 8, cr: 8), txPower: 22, maxTxPower: 22,
          advertLocation: AdvertLocation.none, telemetryBase: TelemetryMode.contacts,
          telemetryLocation: TelemetryMode.nobody, telemetryEnvironment: TelemetryMode.nobody, ownPin: ownPin);
  bool connected = true;
  bool? ownPin = false;
  final pins = <int?>[];
  final muted = <(String, bool)>[];
  int reboots = 0;
  double? lat;
  final moved = <(double?, double?)>[];
  @override
  Future<RadioStatsInfo?> radioStats({bool fresh = false}) async => const RadioStatsInfo(readAt: 1, batteryMv: 4100);
  @override
  Future<ClockState> radioClock() async => const ClockState(radioTime: 1000, serverTime: 1000, offset: 0);
  @override
  Future<ClockState> syncRadioClock() async =>
      const ClockState(radioTime: 1100, serverTime: 1000, offset: 100, outcome: 'ahead');
  @override
  Future<ConfigureOutcome> configureRadio({
    String? name, double? lat, double? lon, AdvertLocation? advertLocation, int? txPower, RadioParams? params,
    int? hashSize, TelemetryMode? telemetryBase, TelemetryMode? telemetryLocation, TelemetryMode? telemetryEnvironment,
  }) async {
    moved.add((lat, lon));
    return const ConfigureOutcome(fields: {'lat': FieldOutcome(applied: true)});
  }

  @override
  Future<void> rebootRadio() async => reboots++;
  @override
  Future<void> setBluetoothPin(int? pin) async => pins.add(pin);
  @override
  Future<void> setContactMuted(String publicKey, bool on) async => muted.add((publicKey, on));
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

/// Not a file: those do not work in a widget test's time.
class _MemoryLibrary extends SettingsLibrary {
  _MemoryLibrary() : super(Directory(''));
  LibraryData data = LibraryData.initial;
  final _changed = StreamController<void>.broadcast();
  @override
  Stream<void> get changes => _changed.stream;
  @override
  Future<LibraryData> load() async => data;
  @override
  Future<void> unlink(LibraryKind kind) async {
    data = data.copyWith(sources: {...data.sources}..remove(kind));
    _changed.add(null);
  }

  @override
  Future<void> take(LibraryKind kind, LibrarySource source, LibraryCopy copy, {bool linking = false}) async {
    data = data.copyWith(analyzers: copy.analyzers, profiles: copy.profiles, regions: copy.regions, brokers: copy.brokers, sources: {...data.sources, kind: source});
    _changed.add(null);
  }
}

class _Server extends FakeBackend {
  static final eve = 'e0' * 32;
  List<Contact> more = const [];
  DeviceRole myRoleNow = DeviceRole.owner;
  @override
  Future<DeviceRole> role() async => myRoleNow;
  @override
  Future<void> dispose() async {}
  @override
  Future<void> refresh() async {}
  @override
  Future<List<NotifyProfile>> notifyProfiles() async =>
      const [NotifyProfile(id: 'p', name: 'Of the server', rules: [NotifyRule(NotifyRuleType.mention)])];
  @override
  Future<List<AnalyzerInfo>> analyzerList() async =>
      const [AnalyzerInfo(id: 9, name: 'Of the server', urlTemplate: 'https://a.example/{packetHash}')];
  @override
  Stream<List<ConversationSummary>> watchConversations() => Stream.value([
        for (final (id, name) in [(chan, '#test'), ('c:kbbbbbbbbbbbbbbbb', '#new')])
          ConversationSummary(id: id, kind: ConversationKind.channel, name: name, unreadCount: 0, attentionCount: 0, muted: false, favorite: false),
      ]);
  @override
  Stream<List<Contact>> watchContacts() => Stream.value([
        ...more,
        Contact(publicKey: bob, name: 'Bob', type: NodeType.chat),
        Contact(publicKey: eve, name: 'Eve', type: NodeType.chat),
        Contact(publicKey: 'f0' * 32, name: 'Blocked', type: NodeType.chat, blocked: true),
      ]);
  @override
  Future<ChannelShareInfo> channelShare(String conversationId) async =>
      ChannelShareInfo(name: '#new', key: hashtagKeyHex('#new'), uri: '', region: 'pl');
  @override
  Future<List<SavedPath>> savedPaths(String publicKey) async => const [];
}

class _Config extends ConfigNotifier {
  _Config(this.cfg);
  final AppConfig cfg;
  @override
  Future<AppConfig> build() async => cfg;
}

final radioConfig = AppConfig(devices: [
  DeviceConfig(publicKey: radioId, name: 'Heltec', addresses: const [TcpAddress('h', 1)], connect: true),
]);
const serverConfig = AppConfig(servers: [ServerConfig(id: 's', name: 'Home', baseUrl: 'https://x.example')]);

void main() {
  final people = [
    Contact(publicKey: bob, name: 'Bob', type: NodeType.chat, onDevice: true, path: 'a1', outPathLen: 1, hashSize: 1, lat: 50, lon: 20, conversationId: 'd:$bob'),
    Contact(publicKey: carol, name: 'Carol', type: NodeType.repeater, onDevice: false, conversationId: 'd:$carol'),
  ];

  Future<ProviderContainer> show(WidgetTester t, Widget home, _Radio b,
      {Locale locale = const Locale('en'), AppConfig? config, SettingsLibrary? library, MeshBackend? server}) async {
    t.view.physicalSize = const Size(400 * 3, 2400 * 3); // whole pages
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(ProviderScope(
      key: UniqueKey(),
      overrides: [
        backendProvider.overrideWith((ref, id) async => id == 's' && server != null ? server : b),
        if (library != null) settingsLibraryProvider.overrideWith((ref) async => library),
        if (server != null)
          librarySyncProvider.overrideWith((ref) async =>
              LibrarySync(library: library!, servers: () async => serverConfig.servers, open: (_) async => server)),
        configProvider.overrideWith(() => _Config(config ?? radioConfig)),
        cliMemoryStoreProvider.overrideWithValue(MemoryCliStore()),
        settingsMemoryStoreProvider.overrideWithValue(MemorySettingsStore()),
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
  final ofServer = RegExp(r'(?<!ob)server|serwer|cache|w pamięci(?! repeatera)', caseSensitive: false);
  void noServer(WidgetTester t) {
    final all = words(t);
    expect(all.where((s) => s.isNotEmpty), isNotEmpty);
    expect(all.where(ofServer.hasMatch), isEmpty);
  }

  test('rooms: logged in, then favourites, then the rest, by name or the start of the key', () {
    RoomInfo r(String key, String name, {bool on = false}) =>
        RoomInfo(publicKey: key * 32, name: name, conversationId: 'd:${key * 32}', canPost: on, loggedIn: on);
    final all = [r('a1', 'Zulu'), r('a2', 'beacon'), r('b3', 'Yard', on: true), r('b4', 'Test room')];
    List<String> names(String q) => [for (final x in roomsToShow(all, query: q, favourites: {'b4' * 32})) x.name];
    expect(names(''), ['Yard', 'Test room', 'beacon', 'Zulu']);
    expect(names(' ROOM '), ['Test room']);
    expect(names('A1a1'), ['Zulu']);
  });

  for (final locale in const [Locale('en'), Locale('pl')]) {
    final l10n = lookupAppLocalizations(locale);

    testWidgets('${locale.languageCode}: repeaters: a login and what can be read, nothing of a server', (t) async {
      final b = _Radio();
      await show(t, RepeatersPage(serverId: radioId), b, locale: locale);
      noServer(t);
      await show(t, RepeaterPage(serverId: radioId, publicKey: carol, name: 'Carol'), b, locale: locale);
      noServer(t);
      for (final k in ['neighbours', 'console', 'settings', 'regions', 'advert', 'flood-advert']) {
        expect(find.byKey(Key('repeater-$k')), findsOneWidget, reason: k);
      }
      expect(find.byKey(const Key('repeater-web')), findsNothing);
      await t.tap(find.text(l10n.login));
      await t.pumpAndSettle();
      noServer(t);
      await t.tap(find.widgetWithText(FilledButton, l10n.login).last);
      await t.pumpAndSettle();
      expect(find.text(l10n.repeaterLoginAgain), findsOneWidget);
      noServer(t);
      await t.pump(const Duration(seconds: 1)); // the password field goes a moment later
    });

    testWidgets('${locale.languageCode}: neighbours and the console of a repeater, nothing of a server', (t) async {
      final b = _Radio()
        ..repeaterNow = RepeaterInfo(publicKey: carol, name: 'Carol', listed: true, sessionKnown: true, loggedIn: true, isAdmin: true, permissions: 3);
      await show(t, RepeaterNeighboursPage(serverId: radioId, publicKey: carol, name: 'Carol'), b, locale: locale);
      expect(find.text('[d1d2d3d4]'), findsOneWidget);
      noServer(t);
      await t.tap(find.byKey(const Key('neighbours-menu')));
      await t.pumpAndSettle();
      expect(find.text(l10n.neighboursExport), findsOneWidget);
      expect(find.text(l10n.neighboursDiscover), findsOneWidget);
      expect(find.text(l10n.neighboursRemoveAll), findsOneWidget);
      await t.tapAt(const Offset(5, 5));
      await t.pumpAndSettle();
      await t.tap(find.text('[d1d2d3d4]'));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('neighbour-remove')), findsOneWidget);
      noServer(t);

      await show(t, RepeaterConsolePage(serverId: radioId, publicKey: carol, name: 'Carol'), b, locale: locale);
      await t.enterText(find.byKey(const Key('cli-input')), 'region load');
      await t.tap(find.byKey(const Key('cli-send')));
      await t.pumpAndSettle();
      expect(find.text(l10n.errRegionLoad), findsOneWidget);
      noServer(t);
    });

    testWidgets('${locale.languageCode}: settings and regions of a repeater, nothing of a server', (t) async {
      final b = _Radio()
        ..repeaterNow = RepeaterInfo(publicKey: carol, name: 'Carol', listed: true, sessionKnown: true, loggedIn: true, isAdmin: true, permissions: 3);
      final c = await show(t, RepeaterSettingsPage(serverId: radioId, publicKey: carol, name: 'Carol'), b, locale: locale);
      noServer(t);
      await t.tap(find.byType(PopupMenuButton<RepeaterAction>));
      await t.pumpAndSettle();
      expect(find.text(l10n.rsActClockSyncRadio), findsOneWidget);
      noServer(t);
      await t.tapAt(const Offset(5, 5));
      await t.pumpAndSettle();
      await c.read(repeaterSettingsProvider((radioId, carol)).notifier).write({'name': 'New', 'password': 'n3w'});
      await t.pumpAndSettle();
      expect(find.text(l10n.rsSavedPasswordUpdatedRadio), findsOneWidget);
      noServer(t);

      await show(t, RepeaterRegionsPage(serverId: radioId, publicKey: carol, name: 'Carol'), b, locale: locale);
      expect(find.text('pl'), findsWidgets);
      noServer(t);
      await show(t, RepeaterRegionNamesPage(serverId: radioId, publicKey: carol, name: 'Carol'), b, locale: locale);
      expect(find.text('pl'), findsOneWidget);
      noServer(t);
    });

    testWidgets('${locale.languageCode}: contacts move from the radio to the phone, also without a filter', (t) async {
      final b = _Radio();
      await show(t, ContactCleanupPage(serverId: radioId), b, locale: locale);
      noServer(t);
      expect(find.text(l10n.cleanupScopePhone), findsOneWidget);
      await t.tap(find.byKey(const Key('cleanup-search')));
      await t.pumpAndSettle();
      noServer(t);
      // Without a filter nothing is ticked.
      final move = find.byKey(const Key('cleanup-move'));
      expect(t.widget<FilledButton>(move).onPressed, isNull);
      await t.tap(find.byKey(const Key('cleanup-all')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('cleanup-delete')));
      await t.pumpAndSettle();
      expect(find.text(l10n.cleanupConfirmForgetRadio), findsOneWidget);
      noServer(t);
      await t.tap(find.text(l10n.cancel));
      await t.pumpAndSettle();
      await t.tap(move);
      await t.pumpAndSettle();
      noServer(t);
      await t.tap(find.widgetWithText(FilledButton, l10n.cleanupMove));
      await t.pumpAndSettle();
      expect(b.cleaned, [bob]);
      expect(find.text(l10n.cleanupDoneRadio(1)), findsOneWidget);
      noServer(t);
    });

    testWidgets('${locale.languageCode}: a room is found by name, and logged in to from its card', (t) async {
      final hill = Contact(publicKey: carol, name: 'Hill', type: NodeType.room, onDevice: true, conversationId: 'd:$carol');
      final b = _Radio(contactsList: [hill]);
      await show(t, RoomsPage(serverId: radioId), b, locale: locale);
      await t.tap(find.byTooltip(l10n.searchRooms));
      await t.pumpAndSettle();
      await t.enterText(find.byType(TextField), 'lake');
      await t.pumpAndSettle();
      expect(find.text(l10n.searchNoResults), findsOneWidget);
      await t.enterText(find.byType(TextField), 'hIL');
      await t.pumpAndSettle();
      expect(find.text('Hill'), findsOneWidget);

      await show(t, ContactDetailsPage(serverId: radioId, publicKey: carol), b, locale: locale);
      await t.tap(find.widgetWithText(OutlinedButton, l10n.login));
      await t.pumpAndSettle();
      await t.tap(find.widgetWithText(FilledButton, l10n.login));
      await t.pumpAndSettle();
      expect(b.logins, [(null, false)]);
      b.roomNow = RoomInfo(publicKey: carol, name: 'Hill', conversationId: 'd:$carol', canPost: true, loggedIn: true);
      await show(t, ContactDetailsPage(serverId: radioId, publicKey: carol), b, locale: locale);
      expect(find.widgetWithText(OutlinedButton, l10n.logout), findsOneWidget);
    });

    testWidgets('${locale.languageCode}: a room is deleted from its settings', (t) async {
      final b = _Radio();
      await show(t, RoomsPage(serverId: radioId), b, locale: locale);
      Future<void> choose(String what) async {
        await t.tap(find.byTooltip(l10n.roomSettings));
        await t.pumpAndSettle();
        await t.tap(find.byKey(const Key('room-delete')));
        await t.pumpAndSettle();
        expect(find.text(l10n.deleteContactTitle('Hill')), findsOneWidget);
        noServer(t);
        await t.tap(find.text(what));
        await t.pumpAndSettle();
      }

      await choose(l10n.cancel);
      expect(b.deletedContacts, isEmpty);
      expect(find.byType(RoomSettingsPage), findsOneWidget);
      await t.tap(find.byType(BackButton));
      await t.pumpAndSettle();
      await choose(l10n.deleteEverywhere);
      expect(b.deletedContacts, [(carol, 'all')]);
      expect(find.byType(RoomSettingsPage), findsNothing);
    });

    testWidgets('${locale.languageCode}: rooms, their login and settings speak of the phone', (t) async {
      final b = _Radio()..savesPassword = false;
      await show(t, RoomsPage(serverId: radioId), b, locale: locale);
      expect(words(t).any((s) => s.contains(l10n.roomStaleRadio)), isTrue);
      noServer(t);
      await t.tap(find.text(l10n.login));
      await t.pumpAndSettle();
      noServer(t);
      await t.tap(find.text(l10n.useSavedPasswordRadio));
      await t.pumpAndSettle();
      noServer(t);
      await t.enterText(find.byType(TextField), 'secret');
      await t.tap(find.text(l10n.savePasswordOnPhone));
      await t.pump();
      await t.tap(find.widgetWithText(FilledButton, l10n.login));
      await t.pumpAndSettle();
      expect(b.logins, [('secret', true)]);
      expect(find.text(l10n.loginNotSaved), findsOneWidget);

      await show(t, RoomSettingsPage(serverId: radioId, publicKey: carol), b, locale: locale);
      noServer(t);
      expect(find.text(l10n.roomViewers), findsNothing);
      await t.tap(find.text(l10n.roomPasswordForget));
      await t.pumpAndSettle();
      noServer(t);
      await t.tap(find.text(l10n.cancel));
      await t.pumpAndSettle();
      await t.tap(find.text(l10n.roomPasswordChange));
      await t.pumpAndSettle();
      noServer(t);
    });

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
        'analyzers': () => AnalyzersPage(serverId: radioId),
        'regions': () => RegionsPage(deviceId: radioId),
        'a new broker': () => ObserverBrokerPage(serverId: radioId, state: _Radio().observerNow),
        'profiles': () => NotifyProfilesPage(serverId: radioId),
        'a new profile': () => NotifyProfileEditPage(serverId: radioId),
        'my radio': () => RadioPage(serverId: radioId),
        'radio parameters': () => RadioParamsPage(
            serverId: radioId,
            current: const RadioDetails(params: RadioParams(freq: 869.618, bw: 62.5, sf: 8, cr: 8), txPower: 22)),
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

      testWidgets('my radio: not connected, the clock, the reboot, the PIN', (t) async {
        final b = _Radio()..connected = false;
        await show(t, RadioPage(serverId: radioId), b, locale: locale);
        expect(find.text(l10n.radioNotConnectedRadio), findsOneWidget);
        noServer(t);
        await show(t, RadioPage(serverId: radioId), b..connected = true, locale: locale);
        await t.ensureVisible(find.text(l10n.radioDefaultScope));
        await t.tap(find.text(l10n.radioDefaultScope));
        await t.pumpAndSettle();
        noServer(t);
        await t.tap(find.text(l10n.radioNoScope).last);
        await t.pumpAndSettle();
        await t.ensureVisible(find.text(l10n.clockRead));
        await t.pumpAndSettle();
        await t.tap(find.text(l10n.clockRead));
        await t.pumpAndSettle();
        expect(find.text(l10n.clockPhone), findsOneWidget);
        noServer(t);
        await t.tap(find.text(l10n.clockSync));
        await t.pumpAndSettle();
        noServer(t);
        await t.tap(find.widgetWithText(FilledButton, l10n.clockSync));
        await t.pumpAndSettle();
        expect(find.text(l10n.clockOutcomeAheadRadio), findsOneWidget);
        await t.pump(const Duration(seconds: 9)); // the bar lies over the button
        await t.pumpAndSettle();
        await t.ensureVisible(find.widgetWithText(OutlinedButton, l10n.rebootTitle));
        await t.pumpAndSettle();
        await t.tap(find.widgetWithText(OutlinedButton, l10n.rebootTitle));
        await t.pumpAndSettle();
        noServer(t);
        await t.tap(find.widgetWithText(FilledButton, l10n.rebootTitle));
        await t.pumpAndSettle();
        expect(b.reboots, 1);
      });

      testWidgets('the copies of a message, and why there are none', (t) async {
        const m = ChatMessage(id: 'cm:1', conversationId: chan, text: 'hi', ts: 100, own: false, sender: 'Bob', hops: 1, hashSize: 1, snr: 5, echoes: 1);
        final b = _Radio(contactsList: people)
          ..details = const MessageDetails(message: m, echoes: [EchoInfo(path: 'c0', hashSize: 1, hops: 1, snr: 5, rssi: -90, ts: 100)]);
        const page = MessageDetailsPage(serverId: '', initial: m, kind: ConversationKind.channel);
        Widget details() => MessageDetailsPage(serverId: radioId, initial: page.initial, kind: page.kind);
        await show(t, details(), b, locale: locale);
        noServer(t);
        expect(find.text('C0'), findsOneWidget);
        expect(find.textContaining('RSSI: -90 dBm'), findsOneWidget);
        for (final (why, text) in [(NoCopies.missed, l10n.copiesMissed), (NoCopies.tooLong, l10n.copiesTooLong)]) {
          b.details = MessageDetails(message: m, echoes: const [], noCopies: why);
          await show(t, details(), b, locale: locale);
          noServer(t);
          expect((find.text(text).evaluate().length, find.text(l10n.detailsEchoesNone).evaluate().length), (1, 0));
          await show(t, RouteMapPage(serverId: radioId, message: m), b, locale: locale);
          noServer(t);
          expect(find.text(text), findsWidgets);
        }
      });

      testWidgets('a search without a word', (t) async {
        await show(t, MessageSearchPage(serverId: radioId, initialQuery: '?!'), _Radio(), locale: locale);
        expect(find.text(l10n.searchInvalidRadio), findsOneWidget);
        noServer(t);
      });

      testWidgets('deleting a profile and an analyzer', (t) async {
        final b = _Radio();
        await show(t, NotifyProfilesPage(serverId: radioId), b, locale: locale);
        await t.tap(find.byTooltip(l10n.delete));
        await t.pumpAndSettle();
        expect(find.text(l10n.notifyProfileDeleteBodyRadio), findsOneWidget);
        noServer(t);
        await t.tap(find.widgetWithText(FilledButton, l10n.delete));
        await t.pumpAndSettle();
        await show(t, AnalyzersPage(serverId: radioId), b, locale: locale);
        await t.tap(find.text('Mesh'));
        await t.pumpAndSettle();
        noServer(t);
        await t.tap(find.byTooltip(l10n.delete));
        await t.pumpAndSettle();
        expect(find.text(l10n.analyzerDeleteBodyRadio), findsOneWidget);
        await t.tap(find.widgetWithText(FilledButton, l10n.delete));
        await t.pumpAndSettle();
        expect(b.deleted, ['p', 1]);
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

    testWidgets('the observer: no server, words for every reason', (t) async {
      await show(t, ObserverPage(serverId: radioId, pollEvery: const Duration(hours: 1)), _Radio(), locale: locale);
      noServer(t);
      expect((find.text(l10n.observerAdvert).evaluate().length, find.text(l10n.observerWifiOnly).evaluate().length), (1, 1));
      expect(find.byType(InfoHint), findsOneWidget);
      expect(find.textContaining(l10n.observerRadioAway), findsOneWidget);
      expect(find.textContaining(l10n.observerNeedsIata), findsOneWidget);
      for (final code in [
        for (final p in BrokerProblem.values) ObserverCode.of(p),
        ObserverCode.noBrokers, ObserverCode.needsPassword, ObserverCode.unknownPreset, ObserverCode.noWifi, //
      ]) {
        final text = observerReasonText(l10n, code);
        expect(text, isNot(code));
        expect(ofServer.hasMatch(text), isFalse, reason: text);
      }
    });

    test('every code of a radio has words ($locale)', () {
      for (final code in const [
        'radio_offline', 'radio_timeout', 'refused_by_radio', 'app_internal', 'not_supported', 'contacts_full', 'own_key',
        'protected', 'not_on_device', 'invalid_advert', 'no_advert', 'invalid_input', 'not_known', 'channel_key_missing',
        'no_free_slot', 'channel_exists', 'channel_changed', 'phone_clock', 'radio_starting', 'flood_unsure', 'unexpected_reply', 'answer_open',
      ]) {
        final text = channelErrorText(l10n, ActionFailed(code));
        expect(text, isNot(contains(code)));
        expect(ofServer.hasMatch(text), isFalse, reason: text);
      }
    });
  }

  final en = lookupAppLocalizations(const Locale('en'));

  testWidgets('a channel alerts always, by a profile of the phone, or never', (t) async {
    final b = _Radio();
    await show(t, ChannelInfoPage(serverId: radioId, conversationId: chan), b);
    expect(find.text(en.channelRegion), findsOneWidget);
    await t.tap(find.text(en.notifyChannelTitle));
    await t.pumpAndSettle();
    expect(find.text(en.notifyProfilesManage), findsOneWidget);
    expect(find.byType(RadioListTile<ChannelNotify>), findsNWidgets(3));
    await t.tap(find.text('Me'));
    await t.pumpAndSettle();
    expect(b.notify, [const ChannelNotify.profile('p')]);
  });

  testWidgets('any of the profiles is offered from two up, for a radio (B16)', (t) async {
    final b = _Radio()..profiles.add(const NotifyProfile(id: 'q', name: 'Storm', rules: [NotifyRule(NotifyRuleType.text, 'storm')]));
    await show(t, ChannelInfoPage(serverId: radioId, conversationId: chan), b);
    await t.tap(find.text(en.notifyChannelTitle));
    await t.pumpAndSettle();
    expect(find.byType(RadioListTile<ChannelNotify>), findsNWidgets(5));
    await t.tap(find.text(en.notifyModeAnyProfile));
    await t.pumpAndSettle();
    expect(b.notify, [const ChannelNotify.anyProfile()]);
  });

  testWidgets('a list from a server is chosen, shown as such and only read', (t) async {
    final both = AppConfig(devices: radioConfig.devices, servers: serverConfig.servers);
    final library = _MemoryLibrary()..data = const LibraryData(profiles: [NotifyProfile(id: 'x', name: 'Own', rules: [NotifyRule(NotifyRuleType.mention)])]);
    final server = _Server();
    final b = _Radio();
    await show(t, LibraryPage(deviceId: radioId), b, config: both, library: library, server: server);
    await t.tap(find.text(en.notifyProfilesTitle));
    await t.pumpAndSettle();
    await t.tap(find.text(en.libraryFrom('Home')));
    await t.pumpAndSettle();
    expect(find.text(en.libraryReplaceProfiles('Home')), findsOneWidget);
    await t.tap(find.text(en.libraryReplaceOk));
    await t.pumpAndSettle();
    expect(library.data.profiles.single.name, 'Of the server');
    expect(find.textContaining(en.libraryFrom('Home')), findsOneWidget);
    // The analyzer a phone starts with is replaced without a question.
    await t.tap(find.text(en.analyzersTitle));
    await t.pumpAndSettle();
    await t.tap(find.text(en.libraryFrom('Home')).last);
    await t.pumpAndSettle();
    expect(library.data.analyzers.single.name, 'Of the server');

    await show(t, NotifyProfilesPage(serverId: radioId), b, config: both, library: library, server: server);
    expect(find.text(en.libraryFrom('Home')), findsOneWidget);
    expect(find.byTooltip(en.notifyProfileAdd), findsNothing);
    expect(find.byTooltip(en.delete), findsNothing);
    expect(find.text(en.notifyProfilesViewerHint), findsNothing);
    await show(t, AnalyzersPage(serverId: radioId), b, config: both, library: library, server: server);
    expect(find.text(en.libraryFrom('Home')), findsOneWidget);
    expect(find.byTooltip(en.analyzerAdd), findsNothing);
    expect(find.byType(Switch), findsNothing);
    expect(find.text(en.analyzersViewerHint), findsNothing);
    // Back to a list of the user's own, right there.
    await t.tap(find.text(en.libraryMakeOwn));
    await t.pumpAndSettle();
    expect(find.text(en.libraryFrom('Home')), findsNothing);
    expect(find.byTooltip(en.analyzerAdd), findsOneWidget);
    expect(library.data.analyzers.single.name, 'Of the server');
  });

  testWidgets('brokers from a server: only the switch and the password can be changed', (t) async {
    final library = _MemoryLibrary()
      ..data = const LibraryData(sources: {LibraryKind.brokers: LibrarySource(serverId: 's', serverName: 'Home', at: 1)});
    final b = _Radio();
    final o = b.observerNow;
    b.observerNow = ObserverState(config: o.config, status: o.status, brokers: o.brokers, presets: o.presets, brokersFromServer: true);
    await show(t, ObserverPage(serverId: radioId, pollEvery: const Duration(hours: 1)), b, library: library);
    expect(find.text(en.libraryFrom('Home')), findsOneWidget);
    expect(find.byTooltip(en.observerBrokerAdd), findsNothing);
    await t.tap(find.text('Mine'));
    await t.pumpAndSettle();
    expect(find.byTooltip(en.delete), findsNothing);
    TextField field(String label) => t.widget(find.widgetWithText(TextField, label));
    expect([for (final l in [en.observerBrokerName, en.observerHost, en.observerPort, en.observerUsername, en.observerPassword]) field(l).enabled],
        [false, false, false, false, true]);
    await t.enterText(find.widgetWithText(TextField, en.observerPassword), 'hush');
    await t.tap(find.text(en.save));
    await t.pumpAndSettle(const Duration(seconds: 2));
    final w = b.written.single;
    expect((w.password, w.isDisabled, w.name, w.host, w.preset), ('hush', false, null, null, null));
  });

  testWidgets('the Radio tab leads to the three lists, also without a server', (t) async {
    final b = _Radio();
    for (final (entry, title) in [
      (en.analyzersTitle, en.analyzerAdd),
      (en.notifyProfilesTitle, en.notifyProfileAdd),
      (en.libraryRegions, en.regionAdd),
    ]) {
      await show(t, RadioTab(serverId: radioId), b);
      expect(find.text(en.libraryTitle), findsNothing);
      await t.tap(find.text(entry));
      await t.pumpAndSettle();
      expect(find.byTooltip(title), findsOneWidget, reason: entry);
    }
    // Server mode is as it was.
    await show(t, const RadioTab(serverId: 's'), b, config: serverConfig);
    expect((find.text(en.notifyProfilesTitle).evaluate().length, find.text(en.libraryRegions).evaluate().length), (0, 0));
  });

  testWidgets('regions are added and deleted; one that is needed says why it stays', (t) async {
    final b = _Radio()
      ..regionList.addAll(const [
        RegionInfo(id: 1, name: 'pl', usedBy: ['#test']),
        RegionInfo(id: 2, name: 'de', isDefault: true),
        RegionInfo(id: 3, name: 'at', fromServer: true),
        RegionInfo(id: 4, name: 'cz'),
      ]);
    await show(t, RegionsPage(deviceId: radioId), b);
    expect(find.text(en.regionUsedBy('#test')), findsOneWidget);
    for (final (i, why) in [en.errRegionInUse, en.errRegionDefault, en.errRegionFromServer].indexed) {
      await t.tap(find.byTooltip(en.delete).at(i));
      await t.pumpAndSettle();
      expect(find.text(why), findsOneWidget);
      await t.pump(const Duration(seconds: 9));
      await t.pumpAndSettle();
    }
    await t.tap(find.byTooltip(en.delete).at(3));
    await t.pumpAndSettle();
    await t.tap(find.widgetWithText(FilledButton, en.delete));
    await t.pumpAndSettle();
    expect(find.text('cz'), findsNothing);
    await t.tap(find.byTooltip(en.regionAdd));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField), 'pl-ma');
    await t.tap(find.widgetWithText(FilledButton, en.add));
    await t.pumpAndSettle();
    expect(find.text('pl-ma'), findsOneWidget);
    await t.pump(const Duration(seconds: 1));
  });

  testWidgets('copying: what is offered, chosen and what came of it', (t) async {
    final server = _Server();
    final b = _Radio(contactsList: people);
    await show(t, CopyPage(deviceId: radioId, servers: serverConfig.servers), b, library: _MemoryLibrary(), server: server);
    expect(find.text('#new'), findsOneWidget);
    expect(find.text('#test'), findsNothing); // the radio has it
    expect(find.text(en.copyPathsOnly), findsOneWidget); // Bob
    expect(find.text('Blocked'), findsNothing);
    final button = find.widgetWithText(FilledButton, en.copyStart(0));
    expect(t.widget<FilledButton>(button).onPressed, isNull);
    await t.tap(find.text('#new'));
    await t.tap(find.text('Eve'));
    await t.pumpAndSettle();
    await t.tap(find.text(en.copyStart(2)));
    await t.pumpAndSettle();
    expect(b.joined, ['pl']);
    expect(find.text(en.copyDone(1, 2)), findsOneWidget);
    expect(find.text(en.errContactsFull), findsOneWidget);
  });

  testWidgets('copying: with one server away another can be picked; a viewer gets no channels', (t) async {
    final server = _Server()..myRoleNow = DeviceRole.unknown;
    final two = [...serverConfig.servers, const ServerConfig(id: 'v', name: 'Second', baseUrl: 'https://y.example')];
    await show(t, CopyPage(deviceId: radioId, servers: two), _Radio(), library: _MemoryLibrary(), server: server);
    expect(find.text(en.errOffline), findsOneWidget);
    expect(find.byType(DropdownButtonFormField<String>), findsOneWidget);
    server.myRoleNow = DeviceRole.viewer;
    await t.tap(find.byTooltip(en.retry));
    await t.pumpAndSettle();
    expect(find.text(en.copyOwnerOnly), findsOneWidget);
    expect((find.text('#new').evaluate().length, find.text('Eve').evaluate().length), (0, 1));
  });

  testWidgets('contacts of a server to the phone: by type, also ignored ones, never blocked or waiting', (t) async {
    final server = _Server()
      ..more = [
        Contact(publicKey: 'a7' * 32, name: 'Hill', type: NodeType.repeater, ignored: true),
        Contact(publicKey: 'a8' * 32, name: 'Waits', type: NodeType.repeater, pending: true),
        Contact(publicKey: radioId, name: 'This radio', type: NodeType.chat),
      ];
    final b = _Radio()..connected = false;
    await show(t, TakeContactsPage(deviceId: radioId, servers: serverConfig.servers), b, library: _MemoryLibrary(), server: server);
    expect(find.text(en.takeStart(3)), findsOneWidget);
    await t.tap(find.text(nodeTypeLabel(en, NodeType.chat)));
    await t.pump();
    await t.tap(find.text(en.takeStart(1)));
    await t.pumpAndSettle();
    expect(b.taken, ['Hill']);
    expect(find.text(en.takeDone(1, 0, 0)), findsOneWidget);
  });

  testWidgets('the PIN: six digits, or the radio\'s own', (t) async {
    final b = _Radio();
    await show(t, RadioPage(serverId: radioId), b);
    Future<void> open() async {
      await t.tap(find.text(en.pinTitle));
      await t.pumpAndSettle();
    }

    await open();
    expect(find.text(en.pinUseRadios), findsNothing);
    FilledButton save() => t.widget(find.widgetWithText(FilledButton, en.save));
    await t.enterText(find.byType(TextField), '012345');
    await t.pump();
    expect((save().onPressed, find.text(en.pinInvalid).evaluate().length), (null, 1));
    await t.enterText(find.byType(TextField), '654321');
    await t.pump();
    await t.tap(find.text(en.save));
    await t.pumpAndSettle();
    expect(find.text(en.pinSaved), findsOneWidget);
    b.ownPin = true;
    await show(t, RadioPage(serverId: radioId), b);
    expect(find.text(en.pinOwn), findsOneWidget);
    await open();
    await t.tap(find.text(en.pinUseRadios));
    await t.pumpAndSettle();
    expect(b.pins, [654321, null]);
    await t.pump(const Duration(seconds: 1)); // the text field is disposed of late
  });

  testWidgets('a position can be taken away, when there is one', (t) async {
    final b = _Radio();
    Future<void> open(String id, AppConfig config) async {
      await show(t, RadioPage(serverId: id), b, config: config);
      await t.tap(find.widgetWithText(ListTile, en.radioPosition).first);
      await t.pumpAndSettle();
    }

    await open(radioId, radioConfig);
    expect(find.text(en.remove), findsNothing);
    b.lat = 50;
    await open('s', serverConfig);
    expect(find.text(en.remove), findsNothing);
    await open(radioId, radioConfig);
    await t.tap(find.text(en.remove));
    await t.pumpAndSettle();
    expect(b.moved, [(0.0, 0.0)]);
  });

  testWidgets('a contact is muted on its page', (t) async {
    final b = _Radio(contactsList: people);
    await show(t, ContactDetailsPage(serverId: radioId, publicKey: bob), b);
    await t.tap(find.text(en.contactMute));
    await t.pumpAndSettle();
    expect(b.muted, [(bob, true)]);
    // Nobody writes with a repeater.
    await show(t, ContactDetailsPage(serverId: radioId, publicKey: carol), b);
    expect(find.text(en.contactMute), findsNothing);
  });

  testWidgets('a shared channel with a region: added to the list, or joined without it', (t) async {
    final b = _Radio();
    await show(t, runner((c, ref) => confirmJoinChannel(c, ref, radioId, ChannelInvite(name: 'Ekipa', key: '1a' * 16, regionScope: '#pl'))), b);
    await t.tap(find.text('go'));
    await t.pumpAndSettle();
    expect(find.text(en.channelRegionUnknownRadio('pl')), findsOneWidget);
    await t.tap(find.text(en.channelJoin));
    await t.pumpAndSettle();
    expect(b.regionList.single.name, 'pl');
    expect(b.joined, ['pl']);

    await show(t, runner((c, ref) => confirmJoinChannel(c, ref, radioId, ChannelInvite(name: 'Ekipa', key: '1a' * 16, regionScope: '#pl'))), b);
    await t.tap(find.text('go'));
    await t.pumpAndSettle();
    await t.tap(find.text(en.channelUseRegion('pl')));
    await t.pumpAndSettle();
    await t.tap(find.text(en.channelJoin));
    await t.pumpAndSettle();
    expect(b.joined, ['pl', null]);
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
    expect(find.text(en.autoIgnoreRadio), findsNothing);
    b.policy = const AutoAddPolicy(manual: false, supported: true, types: {'chat': true, 'repeater': false}, autoIgnore: true);
    await open();
    expect(find.text(en.autoIgnoreRadio), findsOneWidget);
    // No type left is manual approval; the types stay to be picked again.
    b.policy = const AutoAddPolicy(manual: true, supported: true, types: {'chat': false, 'repeater': false});
    await open();
    expect(find.byType(FilterChip), findsNWidgets(4));
  });

  testWidgets('why a waiting node was not added is said in words', (t) async {
    await show(t, PendingPage(serverId: radioId), _Radio());
    await t.tap(find.text('Dan'));
    await t.pump();
    await t.tap(find.text(en.toRadioN(1)));
    await t.pumpAndSettle();
    expect(find.textContaining(en.errContactsFull), findsOneWidget);
  });

  testWidgets('a waiting node goes to the phone or to the radio', (t) async {
    final b = _Radio();
    await show(t, PendingPage(serverId: radioId), b);
    await t.tap(find.text('Dan'));
    await t.pump();
    expect(find.text(en.rejectN(1)), findsOneWidget);
    expect(find.text(en.approveN(1)), findsNothing);
    await t.tap(find.text(en.toPhoneN(1)));
    await t.pumpAndSettle();
    expect(b.kept, ['dd' * 32]);
    expect(find.text(en.keptOnPhoneCount(1)), findsOneWidget);
  });

  testWidgets('a server has no such choice', (t) async {
    await show(t, const PendingPage(serverId: 's'), _Radio(), config: serverConfig);
    await t.tap(find.text('Dan'));
    await t.pump();
    expect(find.text(en.approveN(1)), findsOneWidget);
    expect(find.text(en.toPhoneN(1)), findsNothing);
  });

  testWidgets('saved paths are offered for a radio too', (t) async {
    await show(t, PathsPage(serverId: radioId, publicKey: bob), _Radio(contactsList: people));
    expect(find.text('Hill'), findsOneWidget);
    expect(find.byTooltip(en.addSavedPath), findsOneWidget);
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
    await show(t, ContactDetailsPage(serverId: 's', publicKey: bob), b, config: serverConfig);
    expect(find.text(en.contactMute), findsNothing);
    await show(t, RadioPage(serverId: 's'), b, config: serverConfig);
    expect(find.text(en.pinTitle), findsNothing);
    expect(find.text(en.radioDefaultScope), findsOneWidget);
  });

  test('where a link can be added', () {
    final both = AppConfig(devices: radioConfig.devices, servers: const [
      ServerConfig(id: 's', name: 'Home', baseUrl: 'https://x.example'),
      ServerConfig(id: 'v', name: 'Demo', baseUrl: 'https://y.example', role: 'viewer'),
    ]);
    // An unpaired server is not active; see ServerConfig.active.
    final servers = [for (final s in both.servers) if (s.active && s.role != 'viewer') s.name];
    expect(linkTargets(both).map((t) => t.name), [...servers, 'Heltec']);
    final off = both.copyWith(devices: [both.devices.single.copyWith(connect: false)]);
    expect(linkTargets(off).map((t) => t.name), servers);
  });
}
