// The screens of the phone's own radio: console, Wi-Fi, key, reset, packets.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mc_app/app.dart';
import 'package:mc_app/app_providers.dart';
import 'package:mc_app/core/backend/mesh_backend.dart';
import 'package:mc_app/core/storage/config_store.dart';
import 'package:mc_app/features/common/ui_helpers.dart';
import 'package:mc_app/features/direct/device_config.dart';
import 'package:mc_app/features/direct/direct_backend.dart';
import 'package:mc_app/features/radio/own_radio_pages.dart';
import 'package:mc_app/features/radio/packet_log_page.dart';
import 'package:mc_app/features/radio/radio_page.dart';
import 'package:mc_app/features/radio/radio_tab.dart';
import 'package:mc_app/features/radio/repeater_console.dart';
import 'package:mc_app/features/radio/repeater_console_page.dart';
import 'package:mc_app/l10n/app_localizations.dart';
import 'package:mc_protocol/mc_protocol.dart' show PayloadType;

import '../chat_widgets_test.dart' show FakeBackend;
import '../repeater_console_test.dart' show MemoryCliStore;

final id = 'ab' * 32, key = '5e' * 64;

class _Radio extends FakeBackend {
  _Radio()
      : super(
            conversation: const ConversationSummary(
                id: 'c:k', kind: ConversationKind.channel, name: '#t', unreadCount: 0, attentionCount: 0, muted: false, favorite: false));
  bool hasConsole = true;
  RadioWifi? wifi = const RadioWifi(ssid: 'Home', enabled: true, connected: true, ip: '10.0.0.7');
  final lines = <(String, String?)>[];
  final wifiSet = <(String?, String?, bool?)>[];
  final imported = <String>[], resets = <String>[];
  String newKey = 'cd' * 32;
  ActionFailed? failure;
  late final packets = StreamController<HeardPacketInfo>.broadcast();

  @override
  Capabilities get capabilities => DirectBackend.capabilitiesOfRadio;
  @override
  Future<Capabilities> loadCapabilities() async => capabilities;
  @override
  Future<DeviceRole> role() async => DeviceRole.owner;
  @override
  Future<WebUiSupport> webUiSupport() async => WebUiSupport.none;
  @override
  Stream<BackendStatus> watchStatus() async* {
    yield BackendStatus(link: LinkState.live, radio: id);
    yield* sessions.stream;
  }

  /// Further states of the link, and how long the radio takes to answer.
  late final sessions = StreamController<BackendStatus>.broadcast();
  Duration answersIn = Duration.zero;
  int asked = 0;
  @override
  Future<RadioDetails?> radioDetails() async {
    asked++;
    if (answersIn > Duration.zero) await Future<void>.delayed(answersIn);
    return RadioDetails(publicKey: id, name: 'Marek', connected: true, hasConsole: hasConsole);
  }

  @override
  Future<RadioStatsInfo?> radioStats({bool fresh = false}) async => null;
  @override
  Future<List<RegionInfo>> regions() async => const [];
  @override
  Future<MeshOp<RepeaterCliReply>> radioCli(String command, {String? confirmName}) async {
    lines.add((command, confirmName));
    return MeshOp(
        id: '',
        result: failure == null
            ? Future.value(RepeaterCliReply(reply: command == 'reboot' ? '' : '> ok', silent: command == 'reboot'))
            : Future.error(failure!),
        cancellable: false,
        cancel: () async {});
  }

  @override
  Future<RadioWifi?> radioWifi() async => wifi;
  @override
  Future<void> setRadioWifi({String? ssid, String? password, bool? enabled}) async => wifiSet.add((ssid, password, enabled));
  @override
  Future<String> exportIdentity() async => key;
  @override
  Future<String> importIdentity(String privateKey) async {
    if (failure case final f?) throw f;
    imported.add(privateKey);
    return newKey;
  }

  @override
  Future<bool> factoryReset(String confirmName) async {
    resets.add(confirmName);
    return wiped;
  }

  bool wiped = true;
  @override
  Stream<HeardPacketInfo> watchPackets() => packets.stream;
}

class _Config extends ConfigNotifier {
  final put = <DeviceConfig>[];
  final connected = <(String, bool)>[];
  @override
  Future<AppConfig> build() async => AppConfig(
      devices: [DeviceConfig(publicKey: id, name: 'Heltec', addresses: const [TcpAddress('h', 1)], connect: true)]);
  @override
  Future<void> putDevice(DeviceConfig device) async => put.add(device);
  @override
  Future<void> connectDevice(String id, bool on) async => connected.add((id, on));
}

void main() {
  late _Config config;

  Future<void> show(WidgetTester t, Widget home, _Radio b, {Locale locale = const Locale('en')}) async {
    t.view.physicalSize = const Size(400 * 3, 2800 * 3);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    config = _Config();
    await t.pumpWidget(ProviderScope(
      key: UniqueKey(),
      overrides: [
        backendProvider.overrideWith((ref, id) async => b),
        configProvider.overrideWith(() => config),
        cliMemoryStoreProvider.overrideWithValue(MemoryCliStore()),
      ],
      child: MaterialApp(
        locale: locale,
        localizationsDelegates: McApp.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: home,
      ),
    ));
    await ProviderScope.containerOf(t.element(find.byWidget(home))).read(configProvider.future);
    await t.pumpAndSettle();
  }

  void noServer(WidgetTester t) {
    final all = [
      for (final w in t.widgetList<Text>(find.byType(Text))) w.data ?? '',
      for (final w in t.widgetList<InfoHint>(find.byType(InfoHint))) w.message,
    ];
    expect(all.where(RegExp('server|serwer|repeater', caseSensitive: false).hasMatch), isEmpty);
  }

  for (final locale in const [Locale('en'), Locale('pl')]) {
    final l10n = lookupAppLocalizations(locale);
    final l = locale.languageCode;

    testWidgets('$l: the console of the radio speaks of the radio', (t) async {
      final b = _Radio();
      await show(t, RepeaterConsolePage.own(serverId: id, name: 'Marek'), b, locale: locale);
      noServer(t);
      Future<void> send(String line) async {
        await t.enterText(find.byKey(const Key('cli-input')), line);
        await t.tap(find.byKey(const Key('cli-send')));
        await t.pumpAndSettle();
      }

      await send('reboot');
      expect(find.text(l10n.ownConsoleSilent), findsOneWidget);
      await send('poweroff');
      expect(find.text(l10n.ownConsoleConfirmBody('Marek')), findsOneWidget);
      noServer(t);
      await t.enterText(find.byKey(const Key('cli-confirm-name')), 'marek');
      await t.pump();
      await t.tap(find.widgetWithText(FilledButton, l10n.send));
      await t.pumpAndSettle();
      expect(b.lines, [('reboot', null), ('poweroff', 'marek')]);
      b.failure = const ActionFailed('radio_timeout', maybeDone: true);
      await send('get tx');
      expect(find.textContaining(l10n.errRadioTimeout), findsOneWidget);
      expect(find.textContaining(l10n.opNoReply), findsNothing);
    });

    testWidgets('$l: Wi-Fi: only what changed is written, another network wants a password', (t) async {
      final b = _Radio();
      await show(t, RadioWifiPage(deviceId: id), b, locale: locale);
      noServer(t);
      FilledButton save() => t.widget(find.byKey(const Key('wifi-save')));
      expect(save().onPressed, isNull);
      await t.enterText(find.byKey(const Key('wifi-ssid')), 'Other');
      await t.pump();
      expect((save().onPressed, find.text(l10n.wifiPasswordNew).evaluate().length), (null, 1));
      await t.enterText(find.byKey(const Key('wifi-password')), 'long enough');
      await t.pump();
      await t.tap(find.byKey(const Key('wifi-save')));
      await t.pumpAndSettle();
      // The phone is linked over that very Wi-Fi.
      expect(find.text(l10n.wifiLoseBody), findsOneWidget);
      noServer(t);
      await t.tap(find.widgetWithText(FilledButton, l10n.save).last);
      await t.pumpAndSettle();
      expect(b.wifiSet, [('Other', 'long enough', null)]);
      expect(find.text(l10n.wifiSaved), findsOneWidget);
      // A new password alone goes with its network.
      await t.enterText(find.byKey(const Key('wifi-password')), 'another one');
      await t.pump();
      await t.tap(find.byKey(const Key('wifi-save')));
      await t.pumpAndSettle();
      await t.tap(find.widgetWithText(FilledButton, l10n.save).last);
      await t.pumpAndSettle();
      expect(b.wifiSet.last, ('Other', 'another one', null));
      await show(t, RadioWifiPage(deviceId: id), b..wifi = null, locale: locale);
      expect(find.text(l10n.wifiNone), findsOneWidget);
    });

    testWidgets('$l: the key is shown after a warning, and gone with the app', (t) async {
      await show(t, IdentityPage(deviceId: id), _Radio(), locale: locale);
      noServer(t);
      await t.tap(find.byKey(const Key('identity-export')));
      await t.pumpAndSettle();
      expect((find.text(l10n.identityExportConfirm).evaluate().length, find.text(key).evaluate().length), (1, 0));
      await t.tap(find.widgetWithText(FilledButton, l10n.identityShow));
      await t.pumpAndSettle();
      expect(find.text(key), findsOneWidget);
      for (final s in [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed]) {
        t.binding.handleAppLifecycleStateChanged(s);
      }
      await t.pumpAndSettle();
      expect(find.text(key), findsNothing);
    });

    testWidgets('$l: the reset wants the name, and lets go of the radio', (t) async {
      final b = _Radio();
      await show(t, RadioPage(serverId: id), b, locale: locale);
      for (final k in ['console', 'wifi', 'identity', 'reset']) {
        expect(find.byKey(Key('radio-$k')), findsOneWidget, reason: k);
      }
      await t.tap(find.byKey(const Key('radio-reset')));
      await t.pumpAndSettle();
      final wipe = find.widgetWithText(FilledButton, l10n.resetButton);
      expect(t.widget<FilledButton>(wipe).onPressed, isNull);
      await t.enterText(find.byKey(const Key('cli-confirm-name')), 'Marek');
      await t.pump();
      await t.tap(wipe);
      await t.pumpAndSettle();
      expect((b.resets.single, config.connected.single), ('Marek', (id, false)));
      expect(find.text(l10n.resetDoneBody), findsOneWidget);
    });

    testWidgets('$l: a reset nobody can be sure of keeps the entry', (t) async {
      await show(t, RadioPage(serverId: id), _Radio()..wiped = false, locale: locale);
      await t.tap(find.byKey(const Key('radio-reset')));
      await t.pumpAndSettle();
      await t.enterText(find.byKey(const Key('cli-confirm-name')), 'Marek');
      await t.pump();
      await t.tap(find.widgetWithText(FilledButton, l10n.resetButton));
      await t.pumpAndSettle();
      expect(config.connected, isEmpty);
      expect(find.text(l10n.resetUnsureBody), findsOneWidget);
      noServer(t);
    });

    testWidgets('$l: packets as they come, the newest first', (t) async {
      final b = _Radio();
      await show(t, RadioTab(serverId: id), b, locale: locale);
      await t.tap(find.text(l10n.packetsTitle));
      await t.pumpAndSettle();
      expect(b.packets.hasListener, isTrue);
      noServer(t);
      HeardPacketInfo p(String text) => HeardPacketInfo(
          at: DateTime(2026), snr: -2.5, rssi: -90, size: 40, type: PayloadType.grpTxt, flood: true, hops: 2,
          path: const ['a1', 'b2'], scoped: true, region: 'pl', channel: '#test', text: text);
      b.packets
        ..add(p('first'))
        ..add(p('second'));
      await t.pumpAndSettle();
      expect(t.getTopLeft(find.text('second')).dy, lessThan(t.getTopLeft(find.text('first')).dy));
      expect(find.text('flood · ${l10n.packetsHops(2)} · a1,b2 · region pl'), findsNWidgets(2));
      await t.tap(find.byKey(const Key('packets-pause')));
      await t.pumpAndSettle();
      expect(b.packets.hasListener, isFalse);
      await t.tap(find.byKey(const Key('packets-pause')));
      await t.pumpAndSettle();
      for (var i = 0; i < maxPacketsShown + 5; i++) {
        b.packets.add(HeardPacketInfo(at: DateTime(2026), snr: 1, rssi: -1, size: 3));
      }
      await t.pumpAndSettle();
      expect(find.text('first', skipOffstage: false), findsNothing);
      await t.tap(find.byKey(const Key('packets-clear')));
      await t.pumpAndSettle();
      expect(find.text(l10n.packetsWaiting), findsOneWidget);
      Navigator.of(t.element(find.byType(PacketLogPage))).pop();
      await t.pumpAndSettle();
      expect(b.packets.hasListener, isFalse);
    });
  }

  for (final newSession in const [false, true]) {
    testWidgets('back from a tool the page is where it was${newSession ? ', also after a new session with the radio' : ''}', (t) async {
      final b = _Radio();
      await show(t, RadioPage(serverId: id), b);
      t.view.physicalSize = const Size(400 * 3, 800 * 3);
      await t.pumpAndSettle();
      b.answersIn = const Duration(milliseconds: 300);
      final tool = find.byKey(const Key('radio-console'));
      await t.scrollUntilVisible(tool, 300, scrollable: find.byType(Scrollable).first);
      await t.pumpAndSettle();
      double offset() => t.state<ScrollableState>(find.byType(Scrollable).first).position.pixels;
      final was = offset(), asked = b.asked;
      expect(was, greaterThan(0));

      await t.tap(tool);
      await t.pumpAndSettle();
      expect(find.byType(RepeaterConsolePage), findsOneWidget);
      if (newSession) {
        b.sessions.add(BackendStatus(link: LinkState.connecting, radio: id));
        await t.pump(const Duration(seconds: 1));
        b.sessions.add(BackendStatus(link: LinkState.live, radio: id));
        await t.pump();
      }
      await t.pageBack();
      for (var i = 0; i < 10; i++) {
        await t.pump(const Duration(milliseconds: 100));
      }
      await t.pumpAndSettle();
      expect(b.asked, greaterThan(asked), reason: 'read again');
      expect(offset(), was);
    });
  }

  testWidgets('an old firmware offers no console', (t) async {
    await show(t, RadioPage(serverId: id), _Radio()..hasConsole = false);
    expect(find.byKey(const Key('radio-console')), findsNothing);
    expect(find.byKey(const Key('radio-wifi')), findsNothing);
    expect(find.byKey(const Key('radio-identity')), findsOneWidget);
  });

  testWidgets('another key: a new entry of its own; the same one: none', (t) async {
    final b = _Radio()..newKey = id;
    final en = lookupAppLocalizations(const Locale('en'));
    await show(t, IdentityPage(deviceId: id), b);
    Future<void> import() async {
      await t.enterText(find.byKey(const Key('identity-field')), '${key.substring(0, 64)}\n ${key.substring(64)}');
      await t.pump();
      await t.tap(find.byKey(const Key('identity-import')));
      await t.pumpAndSettle();
      await t.tap(find.widgetWithText(FilledButton, en.identityImportButton).last);
      await t.pump();
      await t.pump(const Duration(seconds: 1));
    }

    await import();
    expect((b.imported.single, config.put.length), (key, 0));
    expect(find.text(en.identitySame), findsOneWidget);
    b.failure = const ActionFailed('invalid_key');
    await import();
    expect(config.put, isEmpty);
    b
      ..failure = null
      ..newKey = 'cd' * 32;
    await import();
    final d = config.put.single;
    expect((d.publicKey, d.name, d.addresses.single, d.connect), ('cd' * 32, 'Heltec (cdcdcdcd)', const TcpAddress('h', 1), true));
    expect(find.byType(IdentityPage), findsNothing);
  });
}
