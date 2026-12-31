// The start screen with radios, adding one and its page, against a played
// phone (RadioPhone): no plugin is called.
import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart' show MethodChannel;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mc_app/app.dart';
import 'package:mc_app/app_providers.dart';
import 'package:mc_app/core/backend/mesh_backend.dart';
import 'package:mc_app/core/storage/config_store.dart';
import 'package:mc_app/features/common/status_colors.dart';
import 'package:mc_app/features/direct/device_config.dart';
import 'package:mc_app/features/direct/device_secrets.dart';
import 'package:mc_app/features/direct/direct_backend.dart';
import 'package:mc_app/features/direct/link_trouble.dart';
import 'package:mc_app/features/direct/radio_phone.dart';
import 'package:mc_app/features/direct/radio_probe.dart';
import 'package:mc_app/features/direct/ui/add_device_page.dart';
import 'package:mc_app/features/direct/ui/device_actions.dart';
import 'package:mc_app/features/direct/ui/device_page.dart';
import 'package:mc_app/features/direct/ui/device_section.dart';
import 'package:mc_app/features/servers/server_config.dart';
import 'package:mc_app/features/servers/servers_page.dart';
import 'package:mc_app/l10n/app_localizations.dart';
import 'package:mc_protocol/mc_protocol.dart' show LinkTrouble;

final keyA = 'ab' * 32, keyB = 'cd' * 32;

DeviceConfig radio(String key, String name, {bool connect = false, List<RadioAddress> at = const [TcpAddress('10.0.0.1', 5000)]}) =>
    DeviceConfig(publicKey: key, name: name, addresses: at, connect: connect);

class PlayedPhone implements RadioPhone {
  bool on = true, allowed = true, grants = true, exempt = true, letsGo = true;
  final asked = <String>[];
  final probed = <RadioAddress>[];
  final found = StreamController<FoundRadio>.broadcast();

  /// Answers a probe; a [Future] that never ends is one to cancel.
  Future<DeviceConfig> Function(RadioAddress a) answer = (_) => throw const ActionFailed('link_notFound');

  @override
  Future<bool> bluetoothOn() async => on;
  @override
  Future<bool> turnBluetoothOn() async => on = true;
  @override
  Future<bool> bluetoothAllowed() async => allowed;
  @override
  Future<bool> askBluetooth() async {
    asked.add('bluetooth');
    return allowed = grants;
  }

  @override
  Stream<FoundRadio> search() {
    StreamSubscription<FoundRadio>? from;
    late final StreamController<FoundRadio> out;
    out = StreamController(onListen: () => from = found.stream.listen(out.add), onCancel: () async => unawaited(from?.cancel()));
    return out.stream;
  }

  @override
  Future<DeviceConfig> probe(RadioAddress address, {Future<void>? cancel}) {
    probed.add(address);
    return Future.any([answer(address), if (cancel != null) cancel.then((_) => throw const ProbeCancelled())]);
  }

  @override
  Future<bool> askNotifications() async {
    asked.add('notifications');
    return true;
  }

  @override
  Future<bool> batteryExempt() async => exempt;
  @override
  Future<bool> released(String id) async {
    asked.add('released ${id.substring(0, 2)}');
    return letsGo;
  }

  @override
  Future<void> probesDone() async {}
  @override
  void reconnectNow(String id) => asked.add('reconnect');
}

/// Holds the config in memory: a widget test cannot wait for real files.
class _Config extends ConfigNotifier {
  _Config(this._first);
  final AppConfig _first;
  final removed = <String>[];

  @override
  Future<AppConfig> build() async => _first;

  void _set(AppConfig Function(AppConfig c) f) => state = AsyncData(f(state.requireValue));
  void _device(String id, DeviceConfig Function(DeviceConfig) f) =>
      _set((c) => c.copyWith(devices: [for (final d in c.devices) d.id == id ? f(d) : d]));

  @override
  Future<void> putDevice(DeviceConfig device) async =>
      _set((c) => c.copyWith(devices: DeviceConfig.put(c.devices, device)));
  @override
  Future<void> connectDevice(String id, bool on) async =>
      on ? _set((c) => c.copyWith(devices: DeviceConfig.only(c.devices, id))) : _device(id, (d) => d.copyWith(connect: false));
  @override
  Future<void> pauseDevice(String id) async {
    _set((c) => c.copyWith(pausedDevice: () => id));
    _device(id, (d) => d.copyWith(connect: false));
  }

  @override
  Future<void> setNotifications(bool on) async => _set((c) => c.copyWith(notificationsEnabled: on));

  @override
  Future<void> setMuted(String id, bool on) async => _set((c) => c.copyWith(
        servers: [for (final s in c.servers) s.id == id ? s.copyWith(muted: on) : s],
        devices: [for (final d in c.devices) d.id == id ? d.copyWith(muted: on) : d],
      ));

  @override
  Future<void> resumeDevice() async => _set((c) => c.resumed());
  @override
  Future<void> renameDevice(String id, String name) async => _device(id, (d) => d.copyWith(name: name.trim()));
  @override
  Future<void> setDeviceAddresses(String id, List<RadioAddress> a) async => _device(id, (d) => d.copyWith(addresses: a));
  @override
  Future<void> removeDevice(String id) async {
    removed.add(id);
    _set((c) => c.copyWith(devices: [for (final d in c.devices) if (d.id != id) d]));
  }
}

void main() {
  late PlayedPhone phone;
  late _Config config;
  setUp(() => phone = PlayedPhone());

  Future<ProviderContainer> show(WidgetTester t, AppConfig cfg, Widget home,
      {Locale locale = const Locale('en'), Map<String, String> links = const {}, Map<String, List<ConversationSummary>> chats = const {}}) async {
    config = _Config(cfg);
    await t.pumpWidget(ProviderScope(
      overrides: [
        radioPhoneProvider.overrideWithValue(phone),
        configProvider.overrideWith(() => config),
        appDirProvider.overrideWith((ref) async => Directory.systemTemp),
        serviceLinksProvider.overrideWith((ref) => Stream.value(links)),
        conversationsProvider.overrideWith((ref, id) => Stream.value(chats[id] ?? const [])),
      ],
      child: MaterialApp(
        locale: locale,
        localizationsDelegates: McApp.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: home,
      ),
    ));
    await t.pump();
    await t.pump();
    final c = ProviderScope.containerOf(t.element(find.byType(Scaffold).first));
    await c.read(configProvider.future);
    return c;
  }

  List<DeviceConfig> devices(ProviderContainer c) => c.read(configProvider).requireValue.devices;

  /// A page with one button that runs [run].
  Widget button(Future<void> Function(BuildContext context, WidgetRef ref) run) => Scaffold(
      body: Consumer(builder: (c, ref, _) => TextButton(onPressed: () => run(c, ref), child: const Text('go'))));

  group('the two buttons', () {
    for (final locale in AppLocalizations.supportedLocales) {
      for (final (width, scale) in [(320.0, 1.0), (360.0, 1.0), (320.0, 2.0)]) {
        testWidgets('fit $width dp at text size $scale ($locale)', (t) async {
          t.view
            ..physicalSize = Size(width, 700)
            ..devicePixelRatio = 1;
          addTearDown(t.view.reset);
          final taps = <String>[];
          await show(
              t,
              const AppConfig(),
              MediaQuery(
                data: MediaQueryData(size: Size(width, 700), textScaler: TextScaler.linear(scale)),
                child: Scaffold(
                    body: const SizedBox(),
                    bottomNavigationBar: StartButtons(onServer: () => taps.add('s'), onDevice: () => taps.add('d'))),
              ),
              locale: locale);
          expect(t.takeException(), isNull);
          await t.tap(find.byKey(const Key('add-server')));
          await t.tap(find.byKey(const Key('add-device')));
          expect(taps, ['s', 'd']);
          final l10n = lookupAppLocalizations(locale);
          for (final text in [l10n.addServer, l10n.addDevice]) {
            expect(t.renderObject<RenderBox>(find.text(text)).size.width, lessThan(width / 2));
          }
        });
      }
    }
  });

  group('state of a radio', () {
    final l10n = lookupAppLocalizations(const Locale('en'));
    test('every problem has its own words', () {
      final texts = {for (final t in LinkTrouble.values) linkTroubleText(l10n, t.code), linkTroubleText(l10n, wrongRadioCode)};
      expect(texts, isNot(contains(null)));
      expect(texts, hasLength(LinkTrouble.values.length + 1));
      expect(linkTroubleText(l10n, 'radio_offline'), isNull);
    });
    test('as the service reports it', () {
      final d = radio(keyA, 'A', connect: true);
      expect(deviceState(l10n, d.copyWith(connect: false), 'live').text, l10n.deviceOff);
      expect(deviceState(l10n, d, null).text, l10n.statusConnecting);
      expect(deviceState(l10n, d, 'live').live, isTrue);
      expect(deviceState(l10n, d, 'syncing').text, l10n.deviceReading);
      for (final (state, why) in [('bluetoothOff', l10n.linkBluetoothOff), ('wrongRadio', l10n.linkWrongRadio)]) {
        final s = deviceState(l10n, d, state);
        expect((s.text, s.detail), (l10n.deviceLinkDown, why));
      }
      expect(deviceState(l10n, d, 'live').detail, isNull);
      expect(deviceState(l10n, d, 'from a newer build').text, l10n.statusConnecting);
    });
  });

  testWidgets('a tile switches the radio on, and the other one off', (t) async {
    final a = radio(keyA, 'A', connect: true), b = radio(keyB, 'B');
    final c = await show(
        t,
        AppConfig(devices: [a, b]),
        Scaffold(
            body: Consumer(
                builder: (_, ref, _) => Column(children: [
                      for (final d in ref.watch(configProvider).value?.devices ?? const <DeviceConfig>[]) DeviceTile(device: d),
                    ]))),
        links: {keyA: 'live'});
    expect(find.text('Live'), findsOneWidget);
    await t.tap(find.byType(Switch).last);
    await t.pumpAndSettle();
    expect([for (final d in devices(c)) d.connect], [false, true]);
    expect(phone.asked, ['notifications']);
  });

  for (final (what, cfg) in [
    ('nothing there', const AppConfig()),
    ('a server only', const AppConfig(servers: [ServerConfig(id: 's', name: 'Home', baseUrl: 'https://x.example')])),
  ]) {
    testWidgets('the start page offers a server and a radio, with $what', (t) async {
      final l10n = lookupAppLocalizations(const Locale('en'));
      await show(t, cfg, const ServersPage());
      expect(find.byKey(const Key('add-server')), findsOneWidget);
      expect(find.byKey(const Key('add-device')), findsOneWidget);
      expect(find.text(l10n.startEmpty), cfg.servers.isEmpty ? findsOneWidget : findsNothing);
      expect(find.text('Home'), cfg.servers.isEmpty ? findsNothing : findsOneWidget);
      expect(find.text(l10n.devicesSection), findsNothing);
    });
  }

  for (final (state, text) in [('live', 'Live'), ('waiting', 'Connecting'), ('replaced', null)]) {
    testWidgets('the row of a server whose link is $state', (t) async {
      const cfg = AppConfig(
          servers: [ServerConfig(id: 's', name: 'Home', baseUrl: 'https://x.example')], notificationsEnabled: true);
      await show(t, cfg, const ServersPage(), links: {'s': state});
      await t.pump();
      expect(find.textContaining('x.example'), findsOneWidget);
      for (final shown in ['Live', 'Connecting']) {
        expect(find.textContaining(shown), shown == text ? findsOneWidget : findsNothing);
      }
    });
  }

  group('the rows of the start screen', () {
    final cfg = AppConfig(
      servers: const [ServerConfig(id: 's', name: 'Home', baseUrl: 'https://x.example')],
      devices: [radio(keyA, 'A', connect: true)],
      notificationsEnabled: true,
    );

    testWidgets('the menus of servers and radios stand in one line (B12)', (t) async {
      await show(t, cfg, const ServersPage(), links: {'s': 'live', keyA: 'live'});
      final menus = find.byType(PopupMenuButton<String>);
      expect(menus, findsNWidgets(2));
      expect(t.getCenter(menus.first).dx, t.getCenter(menus.last).dx);
    });

    testWidgets('a server has a dot like a radio (B13)', (t) async {
      for (final (state, color) in [('live', statusGreen), ('waiting', statusAmber)]) {
        await show(t, cfg.copyWith(devices: const []), const ServersPage(), links: {'s': state});
        await t.pump();
        expect(t.widget<LinkDot>(find.byType(LinkDot)).color, color);
        await t.pumpWidget(const SizedBox());
      }
    });

    testWidgets('each is muted by itself, and shows it (B15)', (t) async {
      final c = await show(t, cfg, const ServersPage(), links: {'s': 'live', keyA: 'live'});
      final l10n = lookupAppLocalizations(const Locale('en'));
      final bell = find.byIcon(Icons.notifications_off_outlined);
      Set<String> muted() => c.read(configProvider).requireValue.mutedIds;
      Future<void> pick(int row, String text) async {
        await t.tap(find.byType(PopupMenuButton<String>).at(row));
        await t.pumpAndSettle();
        await t.tap(find.text(text));
        await t.pumpAndSettle();
      }

      expect(bell, findsNothing);
      await pick(0, l10n.sourceMute);
      expect(muted(), {'s'});
      expect(bell, findsOneWidget);
      await pick(1, l10n.sourceMute);
      expect(muted(), {'s', keyA});
      expect(bell, findsNWidgets(2));
      await pick(0, l10n.sourceUnmute);
      expect(muted(), {keyA});
      expect(bell, findsOneWidget);
    });

    testWidgets('unread notifications are counted per server and radio; grey when muted (B17)', (t) async {
      ConversationSummary chat(String id, int unread, int attention) => ConversationSummary(
          id: id, kind: ConversationKind.channel, name: id, unreadCount: unread, attentionCount: attention, muted: false, favorite: false, readTs: 0);
      await show(t, cfg.copyWith(devices: [for (final d in cfg.devices) d.copyWith(muted: true)]), const ServersPage(), chats: {
        's': [chat('c:1', 9, 2), chat('c:2', 5, 0), chat('c:3', 1, 1)],
        keyA: [chat('c:1', 4, 4)],
      });
      await t.pumpAndSettle();
      final scheme = Theme.of(t.element(find.byType(ServersPage))).colorScheme;
      Badge badge(String n) => t.widget<Badge>(find.widgetWithText(Badge, n));
      expect(find.byType(Badge), findsNWidgets(2));
      expect(badge('3').backgroundColor, scheme.primary);
      expect(badge('4').backgroundColor, scheme.outline);
    });

    testWidgets('unread messages no profile lets through show no number (B17)', (t) async {
      await show(t, cfg, const ServersPage(), chats: {
        's': [
          const ConversationSummary(
              id: 'c:1', kind: ConversationKind.channel, name: 'x', unreadCount: 7, attentionCount: 0, muted: false, favorite: false, readTs: 0),
        ],
      });
      await t.pumpAndSettle();
      expect(find.byType(Badge), findsNothing);
    });

    testWidgets('an old server has nothing to mute', (t) async {
      const old = AppConfig(servers: [ServerConfig(id: 's', name: 'Old', baseUrl: 'https://x.example', webOnly: true)]);
      await show(t, old, const ServersPage());
      await t.tap(find.byType(PopupMenuButton<String>));
      await t.pumpAndSettle();
      expect(find.text('Mute notifications'), findsNothing);
      expect(find.text('Rename server'), findsOneWidget);
    });

    testWidgets('why a radio is not connected opens at a tap, and not the radio (B14)', (t) async {
      await show(t, cfg, const ServersPage(), links: {keyA: 'notFound'});
      await t.pump();
      final l10n = lookupAppLocalizations(const Locale('en'));
      expect(find.text(l10n.linkNotFound), findsNothing);
      await t.tap(find.text(l10n.deviceLinkDown));
      await t.pumpAndSettle();
      expect(find.text(l10n.linkNotFound), findsOneWidget);
      expect(find.byType(ServersPage), findsOneWidget);
      await t.pump(const Duration(seconds: 10));
      expect(find.text(l10n.linkNotFound), findsOneWidget);
      await t.tapAt(const Offset(400, 500));
      await t.pumpAndSettle();
      expect(find.text(l10n.linkNotFound), findsNothing);
      expect(find.byType(ServersPage), findsOneWidget);
    });
  });

  testWidgets('connecting the radio of a paired server asks first', (t) async {
    final cfg = AppConfig(
      devices: [radio(keyA, 'A')],
      servers: [ServerConfig(id: 's', name: 'Home', baseUrl: 'https://x.example', lastRadio: keyA.toUpperCase())],
    );
    final c = await show(t, cfg, button((c, ref) => connectDevice(c, ref, cfg.devices.single, true)));
    await t.tap(find.text('go'));
    await t.pumpAndSettle();
    expect(find.textContaining('Home'), findsOneWidget);
    await t.tap(find.text('Cancel'));
    await t.pumpAndSettle();
    expect(devices(c).single.connect, isFalse);
    await t.tap(find.text('go'));
    await t.pumpAndSettle();
    await t.tap(find.text('Connect anyway'));
    await t.pumpAndSettle();
    expect(devices(c).single.connect, isTrue);
  });

  testWidgets('without the Bluetooth permission: explained, asked, and not connected when refused', (t) async {
    phone
      ..allowed = false
      ..grants = false;
    final d = radio(keyA, 'A', at: const [BleAddress('AA:BB')]);
    final c = await show(t, AppConfig(devices: [d]), button((c, ref) => connectDevice(c, ref, d, true)));
    await t.tap(find.text('go'));
    await t.pumpAndSettle();
    expect(find.text('Access to Bluetooth'), findsOneWidget);
    expect(phone.asked, isEmpty);
    await t.tap(find.text('Continue'));
    await t.pumpAndSettle();
    expect(phone.asked, ['bluetooth']);
    expect(devices(c).single.connect, isFalse);
    expect(find.textContaining('may not use Bluetooth'), findsOneWidget);
  });

  group('adding', () {
    /// Opens the page the way the start screen does; [added] gets the result.
    Future<ProviderContainer> open(WidgetTester t, {AppConfig cfg = const AppConfig(), DeviceConfig? forDevice, List<Object?>? added}) async {
      final c = await show(t, cfg, button((c, _) async {
        final r = await Navigator.of(c).push<DeviceConfig>(MaterialPageRoute(builder: (_) => AddDevicePage(forDevice: forDevice)));
        added?.add(r);
      }));
      await t.tap(find.text('go'));
      await t.pumpAndSettle();
      return c;
    }

    testWidgets('over Bluetooth: search, pick, done', (t) async {
      final added = <Object?>[];
      phone.answer = (a) async => radio(keyA, 'Pocket', at: [a]);
      await open(t, added: added);
      await t.tap(find.text('Search for radios'));
      await t.pump();
      await t.pump();
      phone.found
        ..add((id: '11', name: 'MeshCore-Far', rssi: -90))
        ..add((id: '22', name: 'MeshCore-Near', rssi: -40));
      await t.pump();
      await t.pump();
      expect(t.getTopLeft(find.text('Near')).dy, lessThan(t.getTopLeft(find.text('Far')).dy));
      await t.tap(find.text('Near'));
      await t.pumpAndSettle();
      expect(phone.probed, [const BleAddress('22')]);
      expect((added.single as DeviceConfig).publicKey, keyA);
    });

    testWidgets('the last button is clear of the navigation bar', (t) async {
      await open(t);
      t.view.physicalSize = const Size(400 * 3, 500 * 3);
      t.view.devicePixelRatio = 3;
      t.view.padding = const FakeViewPadding(bottom: 48 * 3);
      t.view.viewPadding = const FakeViewPadding(bottom: 48 * 3);
      addTearDown(t.view.reset);
      await t.pumpAndSettle();
      await t.drag(find.byType(ListView), const Offset(0, -3000));
      await t.pumpAndSettle();
      expect(t.getBottomLeft(find.widgetWithText(FilledButton, 'Connect')).dy, lessThanOrEqualTo(500 - 48));
    });

    for (final (yes, servers) in [(true, false), (false, true)]) {
      testWidgets('a first radio: alerts are offered, ${yes ? 'taken' : 'left off'}', (t) async {
        final en = lookupAppLocalizations(const Locale('en'));
        t.view
          ..physicalSize = const Size(400, 1400)
          ..devicePixelRatio = 1;
        addTearDown(t.view.reset);
        phone
          ..answer = ((a) async => radio(keyA, 'Pocket', at: [a]))
          ..exempt = false;
        final c = await show(
            t,
            AppConfig(servers: [if (servers) const ServerConfig(id: 's', name: 'Home', baseUrl: 'https://x.example')]),
            button(addDevice));
        await t.tap(find.text('go'));
        await t.pumpAndSettle();
        await t.enterText(find.byType(TextField).first, '192.168.1.5');
        await t.tap(find.widgetWithText(FilledButton, 'Connect'));
        await t.pumpAndSettle();
        expect(find.text(servers ? en.alertsOfferBodyServers : en.alertsOfferBody), findsOneWidget);
        await t.tap(find.text(yes ? en.alertsOfferYes : en.alertsOfferNo));
        await t.pumpAndSettle();
        expect(c.read(configProvider).requireValue.notificationsEnabled, yes);
      });
    }

    testWidgets('nothing found says why it may be so', (t) async {
      await open(t);
      await t.tap(find.text('Search for radios'));
      await t.pump();
      await t.pump(const Duration(seconds: 31));
      await t.pump();
      expect(find.textContaining('No radio found'), findsOneWidget);
    });

    testWidgets('Bluetooth off: a button turns it on and the search goes on', (t) async {
      phone.on = false;
      await open(t);
      await t.tap(find.text('Search for radios'));
      await t.pumpAndSettle();
      expect(find.text('Bluetooth is off on the phone.'), findsOneWidget);
      await t.tap(find.text('Turn on'));
      await t.pump();
      await t.pump();
      expect(find.textContaining('Searching'), findsOneWidget);
      await t.pump(const Duration(seconds: 31));
    });

    testWidgets('a wrong PIN is said in words and the page stays', (t) async {
      final added = <Object?>[];
      phone.answer = (_) async => throw ActionFailed(LinkTrouble.pairing.code);
      await open(t, added: added);
      await t.tap(find.text('Connect by cable'));
      await t.pumpAndSettle();
      expect(find.textContaining('Pairing failed'), findsOneWidget);
      expect(find.byType(AddDevicePage), findsOneWidget);
      expect(added, isEmpty);
    });

    testWidgets('waiting can be cancelled; two taps make one try', (t) async {
      phone.answer = (_) => Completer<DeviceConfig>().future;
      await open(t);
      final cable = find.text('Connect by cable');
      await t.tap(cable);
      await t.tap(cable, warnIfMissed: false);
      await t.pump();
      await t.pump(const Duration(milliseconds: 400));
      expect(phone.probed, hasLength(1));
      await t.tap(find.text('Cancel'));
      await t.pumpAndSettle();
      expect(find.byType(AddDevicePage), findsOneWidget);
      expect(find.byKey(const Key('add-device-error')), findsNothing);
    });

    testWidgets('over the network: the address is checked first', (t) async {
      t.view
        ..physicalSize = const Size(400, 1400)
        ..devicePixelRatio = 1;
      addTearDown(t.view.reset);
      final added = <Object?>[];
      phone.answer = (a) async => radio(keyA, 'Desk', at: [a]);
      await open(t, added: added);
      final connect = find.widgetWithText(FilledButton, 'Connect');
      await t.tap(connect);
      await t.pumpAndSettle();
      expect(phone.probed, isEmpty);
      await t.enterText(find.byKey(const Key('radio-host')), ' 192.168.1.20 ');
      await t.pumpAndSettle();
      await t.tap(connect);
      await t.pumpAndSettle();
      expect((added.single as DeviceConfig).addresses, [const TcpAddress('192.168.1.20', 5000)]);
    });

    testWidgets('another address must lead to the same radio', (t) async {
      phone.answer = (a) async => radio(keyB, 'Stranger', at: [a]);
      await open(t, forDevice: radio(keyA, 'Mine'));
      await t.tap(find.text('Connect by cable'));
      await t.pumpAndSettle();
      expect(find.textContaining('Stranger answered here, not Mine'), findsOneWidget);
    });

    testWidgets('the connected radio is let go first and comes back when nothing was added', (t) async {
      final a = radio(keyA, 'A', connect: true);
      final c = await show(t, AppConfig(devices: [a]), button(addDevice));
      await t.tap(find.text('go'));
      await t.pumpAndSettle();
      await t.tap(find.text('Disconnect'));
      await t.pumpAndSettle();
      expect(phone.asked, ['released ab']);
      expect(devices(c).single.connect, isFalse);
      await t.pageBack();
      await t.pumpAndSettle();
      expect(devices(c).single.connect, isTrue);
    });

    testWidgets('a tapped notification closes the page: the radio before comes back all the same', (t) async {
      phone.answer = (_) => Completer<DeviceConfig>().future;
      final a = radio(keyA, 'A', connect: true);
      final c = await show(t, AppConfig(devices: [a]), button(addDevice));
      await t.tap(find.text('go'));
      await t.pumpAndSettle();
      await t.tap(find.text('Disconnect'));
      await t.pumpAndSettle();
      await t.tap(find.text('Connect by cable'));
      await t.pump(const Duration(milliseconds: 400));
      expect(c.read(configProvider).requireValue.pausedDevice, keyA);
      t.state<NavigatorState>(find.byType(Navigator)).popUntil((r) => r.isFirst);
      await t.pumpAndSettle();
      final cfg = c.read(configProvider).requireValue;
      expect((cfg.devices.single.connect, cfg.pausedDevice), (true, null));
    });

    testWidgets('a service that does not let go: nothing is probed, all stays as it was', (t) async {
      phone.letsGo = false;
      final c = await show(t, AppConfig(devices: [radio(keyA, 'A', connect: true)]), button(addDevice));
      await t.tap(find.text('go'));
      await t.pumpAndSettle();
      await t.tap(find.text('Disconnect'));
      await t.pumpAndSettle();
      expect(find.byType(AddDevicePage), findsNothing);
      expect(find.textContaining('still being closed'), findsOneWidget);
      expect(devices(c).single.connect, isTrue);
    });

    test('addresses', () {
      expect(parseTcpAddress(' radio.lan ', '5000'), const TcpAddress('radio.lan', 5000));
      for (final (h, p) in [('', '5000'), ('http://x', '5000'), ('a b', '5000'), ('x', ''), ('x', '0'), ('x', '70000')]) {
        expect(parseTcpAddress(h, p), isNull, reason: '$h $p');
      }
    });
  });

  testWidgets('the page of a radio: switch the address, remove one, remove the radio', (t) async {
    const ble = BleAddress('AA'), tcp = TcpAddress('10.0.0.1', 5000);
    final c = await show(t, AppConfig(devices: [radio(keyA, 'A', connect: true, at: const [ble, tcp])]),
        DevicePage(deviceId: keyA));
    await t.tap(find.text('10.0.0.1:5000'));
    await t.pumpAndSettle();
    expect(devices(c).single.addresses, [tcp, ble]);
    await t.tap(find.byTooltip('Remove').last);
    await t.pumpAndSettle();
    expect(devices(c).single.addresses, [tcp]);
    expect(find.byTooltip('Remove'), findsNothing); // the last one stays
    await t.tap(find.text('Remove device'));
    await t.pumpAndSettle();
    await t.tap(find.widgetWithText(FilledButton, 'Remove'));
    await t.pumpAndSettle();
    // Let go by the service before its files are deleted.
    expect(phone.asked, ['released ab']);
    expect(config.removed, [keyA]);
  });

  testWidgets('a radio still held by the service is not removed', (t) async {
    phone.letsGo = false;
    final d = radio(keyA, 'A');
    final c = await show(t, AppConfig(devices: [d]),
        button((c, ref) async => expect(await removeDevice(c, ref, d), isFalse)));
    await t.tap(find.text('go'));
    await t.pumpAndSettle();
    await t.tap(find.widgetWithText(FilledButton, 'Remove'));
    await t.pumpAndSettle();
    // Asked also for one that is off: it may have been switched off just now.
    expect(phone.asked, ['released ab']);
    expect(config.removed, isEmpty);
    expect(devices(c), hasLength(1));
  });

  test('the app killed while a radio was being added: the one before is connected at the next start', () async {
    final dir = Directory.systemTemp.createTempSync('mcapp_paused');
    addTearDown(() => dir.deleteSync(recursive: true));
    ProviderContainer app() => ProviderContainer(overrides: [appDirProvider.overrideWith((ref) async => dir)]);
    final first = app();
    await first.read(configProvider.future);
    await first.read(configProvider.notifier).putDevice(radio(keyA, 'A', connect: true));
    await first.read(configProvider.notifier).pauseDevice(keyA);
    first.dispose();
    expect((await ConfigStore(dir).load()).devices.single.connect, isFalse);
    final second = app();
    final cfg = await second.read(configProvider.future);
    expect((cfg.devices.single.connect, cfg.pausedDevice), (true, null));
    expect((await ConfigStore(dir).load()).devices.single.connect, isTrue);
    // Another radio took its place: it stays off.
    final n = second.read(configProvider.notifier);
    await n.pauseDevice(keyA);
    await n.putDevice(radio(keyB, 'B', connect: true));
    await n.resumeDevice();
    expect([for (final d in second.read(configProvider).requireValue.devices) d.connect], [false, true]);
    second.dispose();
  });

  test('a radio removed and added again in one run has a living backend', () async {
    const service = MethodChannel('flutter_foreground_task/methods');
    final m = TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
    m.setMockMethodCallHandler(service, (_) async => null);
    addTearDown(() => m.setMockMethodCallHandler(service, null));
    final dir = Directory.systemTemp.createTempSync('mcapp_readd');
    final app = ProviderContainer(overrides: [
      appDirProvider.overrideWith((ref) async => dir),
      deviceSecretsProvider.overrideWithValue(MemoryDeviceSecretStore()),
    ]);
    addTearDown(() async {
      await app.read(sessionsProvider).closeAll();
      app.dispose();
      dir.deleteSync(recursive: true);
    });
    await app.read(configProvider.future);
    final n = app.read(configProvider.notifier);
    await n.putDevice(radio(keyA, 'A'));
    final one = await app.read(backendProvider(keyA).future);
    await one.saveDraft('c:x', 'old');
    await n.removeDevice(keyA);
    await n.putDevice(radio(keyA, 'A'));
    final two = await app.read(backendProvider(keyA).future);
    expect(identical(one, two), isFalse);
    expect(await two.draft('c:x'), isNull);
  });

  test('a radio added again keeps the name the user gave it, and its link', () {
    final old = radio(keyA, 'My name', connect: true);
    final again = DeviceConfig.put([old], radio(keyA, 'Radio name', at: const [BleAddress('X')])).single;
    expect((again.name, again.connect, again.addresses.length), ('My name', true, 2));
  });

  test('what a radio lacks is known at once; a server lacks nothing', () {
    expect(DirectBackend.capabilitiesOfRadio.lacks(Cap.pairedDevices), isTrue);
    expect(Cap.values.any(Capabilities.unknown.lacks), isFalse);
  });
}
