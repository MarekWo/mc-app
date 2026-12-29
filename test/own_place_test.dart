// B6: with a radio of the phone's own the maps show where the phone is,
// read only while a map is looked at; a server's radio stays where it is.
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart' show PolylineLayer, StrokePattern;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mc_app/app.dart';
import 'package:mc_app/app_providers.dart';
import 'package:mc_app/core/backend/mesh_backend.dart';
import 'package:mc_app/core/storage/config_store.dart';
import 'package:mc_app/features/direct/device_config.dart';
import 'package:mc_app/features/map/own_place.dart';
import 'package:mc_app/features/map/route_map_page.dart';
import 'package:mc_app/l10n/app_localizations.dart';

import 'stage49_test.dart' show RouteBackend;

final radioId = 'cd' * 32;

/// MainActivity's side of the channel.
class PhoneGps {
  PhoneGps({this.allowed = true});
  bool allowed;
  bool watched = false;
  final asks = <bool>[];
  static const _channel = MethodChannel('mc_app/location');

  void install() {
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    m.setMockMethodCallHandler(_channel, (call) async {
      switch (call.method) {
        case 'watch':
          asks.add((call.arguments as Map)['ask'] as bool);
          return watched = allowed;
        case 'unwatch':
          watched = false;
      }
      return null;
    });
    addTearDown(() => m.setMockMethodCallHandler(_channel, null));
  }

  Future<void> at(double lat, double lon) => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .handlePlatformMessage(_channel.name, _channel.codec.encodeMethodCall(MethodCall('position', {'lat': lat, 'lon': lon})), (_) {});
}

class _Config extends ConfigNotifier {
  _Config(this._first);
  final AppConfig _first;
  @override
  Future<AppConfig> build() async => _first;
  @override
  Future<void> setMapLocationAsked() async => state = AsyncData(state.requireValue.copyWith(mapLocationAsked: true));
  @override
  Future<void> setMapFromPhone(String id, bool on) async => state = AsyncData(state.requireValue
      .copyWith(devices: [for (final d in state.requireValue.devices) d.id == id ? d.copyWith(mapFromPhone: on) : d]));
}

void main() {
  late PhoneGps gps;
  late ProviderContainer c;
  final looking = ValueNotifier(true);
  OwnPlace? place;

  Future<void> show(WidgetTester t, String id, {bool allowed = true, bool asked = false}) async {
    gps = PhoneGps(allowed: allowed)..install();
    looking.value = true;
    place = null;
    await t.pumpWidget(ProviderScope(
      overrides: [
        configProvider.overrideWith(() => _Config(AppConfig(mapLocationAsked: asked, devices: [
              DeviceConfig(publicKey: radioId, name: 'Me', addresses: const [TcpAddress('h', 1)], connect: true),
            ]))),
        ownRadioProvider.overrideWith((ref, id) async => const OwnRadio(name: 'Me', lat: 50, lon: 20)),
      ],
      child: MaterialApp(
        home: ValueListenableBuilder(
          valueListenable: looking,
          builder: (_, on, _) => TickerMode(
            enabled: on,
            child: Consumer(builder: (_, ref, _) {
              // As the app root does: the config is always listened to.
              ref.watch(configProvider);
              place = ref.watch(ownPlaceProvider(id)).value;
              return const SizedBox();
            }),
          ),
        ),
      ),
    ));
    c = ProviderScope.containerOf(t.element(find.byType(SizedBox).last));
    await t.pump();
    await t.pump();
    await t.pump();
  }

  Future<void> at(WidgetTester t, double lat, double lon) async {
    await gps.at(lat, lon);
    await t.pump();
    await t.pump();
  }

  (double?, double?, bool?) now() => (place?.lat, place?.lon, place?.fromPhone);

  testWidgets('a server: its radio, the phone is not asked', (t) async {
    await show(t, 's1');
    expect(now(), (50, 20, false));
    expect(gps.asks, isEmpty);
  });

  testWidgets('a radio: its own position until the phone has one, then with the phone', (t) async {
    await show(t, radioId);
    await t.pump(const Duration(seconds: 1));
    expect(now(), (50, 20, false));
    await at(t, 51, 21);
    expect(now(), (51, 21, true));
    expect(place?.name, 'Me');
    await at(t, 51.5, 21);
    expect(now(), (51.5, 21, true));
  });

  testWidgets('asked for the permission once; refused: the position of the radio', (t) async {
    await show(t, radioId, allowed: false);
    await t.pump(const Duration(seconds: 1));
    expect(now(), (50, 20, false));
    expect(gps.asks.where((a) => a), hasLength(1));
    c.invalidate(phonePositionProvider);
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    expect(gps.asks.where((a) => a), hasLength(1), reason: 'not asked again');
    expect(gps.asks.last, isFalse);
  });

  testWidgets('not read when nobody looks: covered, in the background, closed', (t) async {
    await show(t, radioId, asked: true);
    await at(t, 51, 21);
    expect(gps.watched, isTrue);

    looking.value = false;
    await t.pump();
    await t.pump();
    expect(gps.watched, isFalse, reason: 'covered');
    looking.value = true;
    await t.pump();
    await t.pump();
    expect(gps.watched, isTrue);

    final b = t.binding;
    for (final s in [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused]) {
      b.handleAppLifecycleStateChanged(s);
    }
    await t.pump();
    expect(gps.watched, isFalse, reason: 'background');
    for (final s in [AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed]) {
      b.handleAppLifecycleStateChanged(s);
    }
    await t.pump();
    await t.pump();
    expect(gps.watched, isTrue);
    await at(t, 52, 22);
    expect(now(), (52, 22, true));

    await t.pumpWidget(const SizedBox());
    await t.pump();
    expect(gps.watched, isFalse, reason: 'closed');
  });

  testWidgets('switched off for this radio: its own position, nothing read', (t) async {
    await show(t, radioId);
    await at(t, 51, 21);
    await c.read(configProvider.notifier).setMapFromPhone(radioId, false);
    await t.pump();
    await t.pump();
    await t.pump();
    expect(now(), (50, 20, false));
    expect(gps.watched, isFalse);
  });

  for (final (what, own, minutes) in [('new', false, 1), ('old', false, 60), ('old, sent by us', true, 60), ('old, no hop placed', false, 60)]) {
  testWidgets('route map ($what): a dot where the phone is, and the line to it', (t) async {
    gps = PhoneGps()..install();
    t.view.physicalSize = const Size(900, 2400);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final msg = ChatMessage(
        id: 'cm:7', conversationId: 'c:1', text: 'hello', ts: DateTime.now().millisecondsSinceEpoch ~/ 1000 - minutes * 60, own: own, hops: 1, snr: 6.0, hashSize: 1, sender: 'Alice', echoes: 1);
    final b = RouteBackend(MessageDetails(message: msg, echoes: [EchoInfo(path: what.contains('no hop') ? 'c3' : 'b2', snr: 6.0, hashSize: 1, ts: 1)]),
        [Contact(publicKey: 'b2${'0' * 62}', name: 'Rep', type: NodeType.repeater, lat: 50.1, lon: 20.1)]);
    await t.pumpWidget(ProviderScope(
      overrides: [
        backendProvider.overrideWith((ref, id) async => b),
        configProvider.overrideWith(() => _Config(AppConfig(mapLocationAsked: true, devices: [
              DeviceConfig(publicKey: radioId, name: 'Me', addresses: const [TcpAddress('h', 1)], connect: true),
            ]))),
        ownRadioProvider.overrideWith((ref, id) async => const OwnRadio(name: 'Me', lat: 50, lon: 20)),
      ],
      child: MaterialApp(
        localizationsDelegates: McApp.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Consumer(builder: (_, ref, _) {
          ref.watch(configProvider);
          return RouteMapPage(serverId: radioId, message: msg);
        }),
      ),
    ));
    await t.pump(const Duration(seconds: 1));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('own-radio')), findsOneWidget);
    await at(t, 50.2, 20.2);
    await t.pumpAndSettle();
    expect(find.byKey(const Key('own-radio')), findsNothing);
    expect(find.byKey(const Key('own-phone')), findsOneWidget);
    // Drawn as a white line under a coloured one, or as one: all to the phone.
    final lines = [
      for (final l in t.widgetList<PolylineLayer>(find.byType(PolylineLayer)))
        for (final p in l.polylines)
          if (p.points.any((x) => x.latitude == 50.2 && x.longitude == 20.2)) p,
    ];
    if (what.contains('no hop')) {
      expect(lines, isEmpty);
      expect(find.byKey(const Key('route-own-now')), findsNothing);
      return;
    }
    expect(lines, isNotEmpty);
    expect(lines.any((p) => p.pattern != const StrokePattern.solid()), minutes > 15);
    final note = find.byKey(const Key('route-own-now'));
    expect(note, minutes > 15 ? findsOneWidget : findsNothing);
    if (minutes > 15) {
      expect(t.getTopLeft(note).dy, greaterThan(t.getBottomLeft(find.textContaining('SNR:').first).dy), reason: 'under the paths');
    }
    // The ring shows around the circle of a hop on the same spot.
    expect(t.getSize(find.byKey(const Key('own-phone'))).width, greaterThan(t.getSize(find.byKey(const Key('route-hop-0'))).width));
  });
  }

  test('kept with the radio, also when it is added again', () {
    final d = DeviceConfig(publicKey: radioId, name: 'Me', addresses: const [TcpAddress('h', 1)]);
    expect(d.mapFromPhone, isTrue);
    expect(DeviceConfig.fromJson({...d.toJson()}..remove('mapFromPhone'))!.mapFromPhone, isTrue);
    final off = DeviceConfig.fromJson(d.copyWith(mapFromPhone: false).toJson())!;
    expect(off.mapFromPhone, isFalse);
    expect(DeviceConfig.put([off], d).single.mapFromPhone, isFalse);
  });
}
