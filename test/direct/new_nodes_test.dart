// B8: a radio just added is asked about once: what becomes of new nodes.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mc_app/app.dart';
import 'package:mc_app/app_providers.dart';
import 'package:mc_app/core/backend/mesh_backend.dart';
import 'package:mc_app/core/storage/config_store.dart';
import 'package:mc_app/features/direct/device_config.dart';
import 'package:mc_app/features/direct/ui/new_nodes.dart';
import 'package:mc_app/l10n/app_localizations.dart';

import '../chat_widgets_test.dart' show FakeBackend;

final radioId = 'cd' * 32;

class _Radio extends FakeBackend {
  final link = StreamController<BackendStatus>();
  final set = <(bool?, bool?)>[];
  String? fails;
  int? hashSize = 2;
  final hashes = <int?>[];
  String? hashError;
  @override
  Future<RadioDetails?> radioDetails() async => RadioDetails(connected: true, hashSize: hashSize);
  @override
  Future<ConfigureOutcome> configureRadio(
      {String? name, double? lat, double? lon, AdvertLocation? advertLocation, int? txPower, RadioParams? params, int? hashSize,
      TelemetryMode? telemetryBase, TelemetryMode? telemetryLocation, TelemetryMode? telemetryEnvironment}) async {
    hashes.add(hashSize);
    if (hashError == null) this.hashSize = hashSize;
    return ConfigureOutcome(fields: {'hash_size': FieldOutcome(applied: hashError == null, error: hashError)});
  }

  @override
  Stream<BackendStatus> watchStatus() => link.stream;
  @override
  Future<AutoAddPolicy> setAutoAddPolicy(
      {bool? manual, Map<String, bool>? types, bool? overwriteOldest, bool setHopLimit = false, int? hopLimit, bool? autoIgnore}) async {
    if (fails != null) throw ActionFailed(fails!);
    set.add((manual, autoIgnore));
    return const AutoAddPolicy(manual: true, supported: true, types: {});
  }
}

class _Config extends ConfigNotifier {
  _Config(this._first);
  final AppConfig _first;
  @override
  Future<AppConfig> build() async => _first;
  @override
  Future<void> newNodesAsked(String id) async => state = AsyncData(state.requireValue
      .copyWith(devices: [for (final d in state.requireValue.devices) d.id == id ? d.copyWith(askNewNodes: false) : d]));
  @override
  Future<void> hashesSeenTo(String id) async => state = AsyncData(state.requireValue
      .copyWith(devices: [for (final d in state.requireValue.devices) d.id == id ? d.copyWith(widerHashes: false) : d]));
}

void main() {
  final en = lookupAppLocalizations(const Locale('en'));
  late _Radio radio;
  late ProviderContainer c;
  final device = DeviceConfig(publicKey: radioId, name: 'Me', addresses: const [TcpAddress('h', 1)], connect: true);

  Future<void> show(WidgetTester t, {bool ask = true, bool wider = false, int? hashSize = 1, String? hashError, bool live = true, Locale locale = const Locale('en'), double text = 1}) async {
    radio = _Radio()
      ..hashSize = hashSize
      ..hashError = hashError;
    await t.pumpWidget(ProviderScope(
      overrides: [
        backendProvider.overrideWith((ref, id) async => radio),
        configProvider.overrideWith(() => _Config(AppConfig(devices: [device.copyWith(askNewNodes: ask, widerHashes: wider)]))),
      ],
      child: MaterialApp(
        locale: locale,
        localizationsDelegates: McApp.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (c, w) => MediaQuery(data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(text)), child: w!),
        home: NewNodesAsker(deviceId: radioId, child: const Scaffold(body: Text('home'))),
      ),
    ));
    c = ProviderScope.containerOf(t.element(find.text('home')));
    await t.pump();
    radio.link.add(BackendStatus(link: live ? LinkState.live : LinkState.connecting));
    await t.pumpAndSettle();
  }

  bool stillAsked() => c.read(configProvider).requireValue.devices.single.askNewNodes;
  final dialog = find.byType(NewNodesDialog);

  for (final (title, wanted) in [
    (null, (true, true)), // as preselected
    (en.newNodesAsk, (true, false)),
    (en.newNodesRadio, (false, false)),
  ]) {
    testWidgets('asked once linked, then no more: ${title ?? 'the phone only'}', (t) async {
      await show(t, live: false);
      expect(dialog, findsNothing);
      radio.link.add(const BackendStatus(link: LinkState.live));
      await t.pumpAndSettle();
      expect(dialog, findsOneWidget);
      if (title != null) await t.tap(find.text(title));
      await t.pump();
      await t.tap(find.text(en.save));
      await t.pumpAndSettle();
      expect(radio.set, [wanted]);
      expect((dialog.evaluate().length, stillAsked()), (0, false));
      radio.link.add(const BackendStatus(link: LinkState.offline));
      radio.link.add(const BackendStatus(link: LinkState.live));
      await t.pumpAndSettle();
      expect(dialog, findsNothing);
    });
  }

  testWidgets('left as it is: nothing is written, nor asked again', (t) async {
    await show(t);
    await t.tap(find.text(en.newNodesLeave));
    await t.pumpAndSettle();
    expect(radio.set, isEmpty);
    expect(stillAsked(), isFalse);
  });

  testWidgets('a radio that does not answer: said, and to be tried again', (t) async {
    await show(t);
    radio.fails = 'contacts_full';
    await t.tap(find.text(en.save));
    await t.pumpAndSettle();
    expect(find.text(en.errContactsFull), findsOneWidget);
    expect(stillAsked(), isTrue);
    radio.fails = null;
    await t.tap(find.text(en.save));
    await t.pumpAndSettle();
    expect(radio.set, [(true, true)]);
    expect(dialog, findsNothing);
  });

  testWidgets('a radio that was there before is not asked about', (t) async {
    await show(t, ask: false);
    expect(dialog, findsNothing);
  });

  testWidgets('not over another page; when that one is closed', (t) async {
    await show(t, live: false);
    final nav = Navigator.of(t.element(find.text('home')));
    unawaited(nav.push(MaterialPageRoute<void>(builder: (_) => const Scaffold(body: Text('other')))));
    await t.pumpAndSettle();
    radio.link.add(const BackendStatus(link: LinkState.live));
    await t.pumpAndSettle();
    expect(dialog, findsNothing);
    nav.pop();
    await t.pumpAndSettle();
    expect(dialog, findsOneWidget);
  });

  group('the size of the path hashes (B19)', () {
    bool pending() => c.read(configProvider).requireValue.devices.single.widerHashes;
    Future<void> relink(WidgetTester t) async {
      radio.link.add(const BackendStatus(link: LinkState.offline));
      await t.pumpAndSettle();
      radio.link.add(const BackendStatus(link: LinkState.live));
      await t.pumpAndSettle();
    }

    testWidgets('a new radio with 1 byte gets 2, once; what the user sets later stays', (t) async {
      await show(t, ask: false, wider: true, live: false);
      expect(radio.hashes, isEmpty);
      await relink(t);
      expect([radio.hashes, pending()], [[2], false]);
      radio.hashSize = 1;
      await relink(t);
      expect(radio.hashes, [2]);
    });

    testWidgets('also behind the question about new nodes', (t) async {
      await show(t, wider: true);
      expect(dialog, findsOneWidget);
      expect([radio.hashes, pending()], [[2], false]);
    });

    for (final size in [2, 3]) {
      testWidgets('one that has $size bytes keeps them', (t) async {
        await show(t, ask: false, wider: true, hashSize: size);
        expect([radio.hashes, pending()], [<int?>[], false]);
      });
    }

    testWidgets('a radio that was there before is left alone', (t) async {
      await show(t, ask: false);
      expect(radio.hashes, isEmpty);
    });

    testWidgets('no answer: tried again at the next link; refused by old firmware: not', (t) async {
      await show(t, ask: false, wider: true, hashError: 'radio_timeout');
      expect([radio.hashes, pending()], [[2], true]);
      radio.hashError = 'radio_rejected';
      await relink(t);
      expect([radio.hashes, pending()], [[2, 2], false]);
    });

    test('kept over a restart; a radio added again keeps what it had', () {
      expect(DeviceConfig.fromJson(device.copyWith(widerHashes: true).toJson())!.widerHashes, isTrue);
      expect(DeviceConfig.fromJson(device.toJson())!.widerHashes, isFalse);
      expect(DeviceConfig.put([device], device.copyWith(widerHashes: true)).single.widerHashes, isFalse);
    });
  });

  testWidgets('fits a narrow phone with large text', (t) async {
    t.view
      ..physicalSize = const Size(360, 640)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await show(t, locale: const Locale('pl'), text: 1.6);
    expect(dialog, findsOneWidget);
  });

  test('kept over a restart; an entry of before, and one added again, are not asked about', () {
    expect(DeviceConfig.fromJson(device.copyWith(askNewNodes: true).toJson())!.askNewNodes, isTrue);
    expect(DeviceConfig.fromJson(device.toJson())!.askNewNodes, isFalse);
    expect(DeviceConfig.put([device], device.copyWith(askNewNodes: true)).single.askNewNodes, isFalse);
    expect(DeviceConfig.put(const [], device.copyWith(askNewNodes: true)).single.askNewNodes, isTrue);
  });
}
