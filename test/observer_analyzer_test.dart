// API revision 10: native Analyzer and Observer settings.
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mc_api/mc_api.dart' as v1;
import 'package:mc_app/app.dart';
import 'package:mc_app/app_providers.dart';
import 'package:mc_app/core/backend/mesh_backend.dart';
import 'package:mc_app/core/log.dart';
import 'package:mc_app/core/storage/secret_store.dart';
import 'package:mc_app/features/radio/radio_providers.dart';
import 'package:mc_app/features/radio/radio_tab.dart';
import 'package:mc_app/features/webui/web_tools_page.dart';
import 'package:mc_app/features/radio/analyzers_page.dart';
import 'package:mc_app/features/radio/observer_page.dart';
import 'package:mc_app/features/sync/db/data_db.dart';
import 'package:mc_app/features/sync/manage_source.dart';
import 'package:mc_app/features/sync/remote_backend.dart';
import 'package:material_ui/material_ui.dart';

import 'outbox_test.dart' show FakeWrites;
import 'stage410_test.dart' show infoWith;
import 'support/fake_server.dart';

const kPassword = 'hunter2-secret-pass';

v1.Analyzer _a(int id, String name, {bool def = false, bool? off}) => v1.Analyzer(
      id: id,
      name: name,
      urlTemplate: 'https://x.example/#/$name/{packetHash}',
      isDefault: def,
      isDisabled: off,
    );

class FakeManage implements ManageSource {
  List<String> features = const ['sync', 'analyzers.write', 'observer'];
  int listCalls = 0;
  int allCalls = 0;
  v1.ObserverBrokerCreate? created;
  v1.ObserverBrokerUpdate? updated;
  v1.AnalyzerUpdate? analyzerUpdate;
  Object? error;

  @override
  Future<v1.ServerInfo> serverInfo() async => infoWith(features);

  @override
  Future<List<v1.Analyzer>> analyzers() async {
    listCalls++;
    return [_a(1, 'One', def: true)];
  }

  @override
  Future<List<v1.Analyzer>> allAnalyzers() async {
    allCalls++;
    return [_a(1, 'One', def: true), _a(2, 'Two', off: true), _a(3, 'Old')];
  }

  @override
  Future<v1.Analyzer> updateAnalyzer(int id, v1.AnalyzerUpdate body, String? radio) async {
    final e = error;
    if (e != null) throw e;
    analyzerUpdate = body;
    return _a(id, body.name ?? 'x', off: body.isDisabled);
  }

  @override
  Future<v1.ObserverBroker> createObserverBroker(v1.ObserverBrokerCreate body, String? radio) async {
    created = body;
    return _broker(9);
  }

  @override
  Future<v1.ObserverBroker> updateObserverBroker(int id, v1.ObserverBrokerUpdate body, String? radio) async {
    updated = body;
    return _broker(id);
  }

  @override
  Future<v1.Observer> observer() async => v1.Observer.fromJson({
        'settings': {'enabled': true, 'iata': 'krk', 'advert_interval_hours': 0},
        'status': {
          'enabled': true,
          'running': false,
          'reason': ' ',
          'origin': null,
          'origin_id': 'ABCD',
          'packets_seen': 5,
          'packets_published': 3,
          'last_advert_at': null,
        },
        'brokers': [_broker(1).toJson()],
        'presets': [
          // As app/api/v1/dto.py sends it: every key, nulls included.
          {
            'id': 'p1',
            'label': 'Preset',
            'url': null,
            'host': 'mqtt.example',
            'port': 8883,
            'auth': 'token',
            'requires_iata': true,
            'approval_contact': null,
          },
        ],
      });

  static v1.ObserverBroker _broker(int id) => v1.ObserverBroker.fromJson({
        'id': id,
        'name': 'B$id',
        'preset': null,
        'token_auth': false,
        'host': 'h.example',
        'port': 1883,
        'username': 'u',
        'has_password': true,
        'use_tls': false,
        'tls_verify': true,
        'is_disabled': false,
        'connected': false,
        'last_error': ' ',
      });

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError('${invocation.memberName}');
}

class _Sink implements ServerStateSink {
  @override
  Future<void> authRevoked(String serverId) async {}
  @override
  Future<void> radioChanged(String serverId, String? radio) async {}
}

class _Lines implements LogSink {
  final lines = <String>[];
  @override
  void write(String line) => lines.add(line);
}

/// A backend for the pages: what the server holds, and the writes asked for.
class PageBackend implements MeshBackend {
  PageBackend(this.state, {this.list = const []});
  ObserverState state;
  List<AnalyzerInfo> list;
  final writes = <ObserverBrokerWrite>[];
  int reads = 0;

  @override
  Future<ObserverState> observer() async {
    reads++;
    return state;
  }

  @override
  Future<List<AnalyzerInfo>> analyzerList() async => list;

  @override
  Future<ObserverBrokerInfo> saveObserverBroker(ObserverBrokerWrite write, {int? id}) async {
    writes.add(write);
    return state.brokers.first;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError('${invocation.memberName}');
}

ObserverState _state({String? approval, String iata = '', List<ObserverBrokerInfo>? brokers}) => ObserverState(
      config: ObserverConfig(enabled: true, iata: iata, advertIntervalHours: 0),
      status: const ObserverRunState(enabled: true, running: true, originId: 'ABCDEF0123', packetsSeen: 12, packetsPublished: 10),
      brokers: brokers ??
          const [
            ObserverBrokerInfo(id: 1, name: 'Good', host: 'a.example', port: 8883, useTls: true, connected: true),
            ObserverBrokerInfo(id: 2, name: 'Bad', host: 'b.example', port: 1883, lastError: 'not authorised'),
          ],
      presets: [
        ObserverPresetInfo(
          id: 'p1',
          label: 'Preset One',
          host: 'mqtt.example',
          port: 8883,
          requiresIata: true,
          approvalContact: approval,
        ),
      ],
    );

Widget _app(MeshBackend backend, Widget home, {DeviceRole role = DeviceRole.owner}) => ProviderScope(
      overrides: [
        roleProvider('s1').overrideWith((ref) async => role),
        backendProvider('s1').overrideWith((ref) async => backend),
      ],
      child: MaterialApp(
        localizationsDelegates: McApp.localizationsDelegates,
        supportedLocales: const [Locale('en')],
        home: home,
      ),
    );

void main() {
  group('RemoteBackend revision 10', () {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    late FakeManage manage;
    late RemoteBackend backend;
    late _Lines log;

    setUp(() async {
      log = _Lines();
      Log.sink = log;
      manage = FakeManage();
      backend = RemoteBackend(
        serverId: 's1',
        dataDir: Directory.systemTemp,
        source: FakeSyncSource(),
        writes: FakeWrites(),
        sink: _Sink(),
        manage: manage,
        lastRadio: 'aa11',
        openDb: (_, _, _) => DataDb.memory(),
      );
      await backend.start();
    });

    tearDown(() async {
      Log.sink = null;
      await backend.dispose();
    });

    test('features are read once and gate the screens', () async {
      expect(backend.capabilities.of(Cap.observer), CapState.unknown);
      expect(backend.capabilities.has(Cap.search), isTrue);
      final c = await backend.loadCapabilities();
      expect((c.has(Cap.observer), c.has(Cap.analyzersWrite)), (true, true));
      expect(c.of(Cap.contactsCleanup), CapState.no);
      expect((await backend.webUiSupport()).hybrid, isFalse);
    });

    test('the management list has the switched-off ones; older servers send no is_disabled', () async {
      final list = await backend.analyzerList();
      expect(list.map((a) => a.isDisabled), [false, true, false]);
      expect(list.first.isDefault, isTrue);
    });

    test('an analyzer write drops the cached message-link list', () async {
      await backend.analyzers();
      await backend.analyzers();
      expect(manage.listCalls, 1);
      await backend.updateAnalyzer(1, disabled: true);
      expect(manage.analyzerUpdate!.toJson(), {'is_disabled': true});
      await backend.analyzers();
      expect(manage.listCalls, 2);
    });

    test('validation errors carry field and reason', () async {
      manage.error = DioException(
        requestOptions: RequestOptions(path: '/x'),
        response: Response(
          requestOptions: RequestOptions(path: '/x'),
          statusCode: 409,
          data: {
            'error': {'code': 'conflict', 'message': 'name taken', 'field': 'name', 'reason': 'taken'}
          },
        ),
        type: DioExceptionType.badResponse,
      );
      await expectLater(
        backend.updateAnalyzer(1, name: 'Two'),
        throwsA(isA<ActionFailed>()
            .having((e) => e.code, 'code', 'conflict')
            .having((e) => e.field, 'field', 'name')
            .having((e) => e.reason, 'reason', 'taken')),
      );
    });

    test('observer: blank reason and error read as none', () async {
      final s = await backend.observer();
      expect(s.config.iata, 'krk');
      expect(s.status.reason, isNull);
      expect(s.status.originId, 'ABCD');
      expect(s.brokers.single.preset, isNull);
      expect(s.brokers.single.lastError, isNull);
      expect(s.presets.single.approvalContact, isNull);
      expect(s.presets.single.requiresIata, isTrue);
    });

    test('broker password: absent keeps it, empty clears it, never logged', () async {
      await backend.saveObserverBroker(const ObserverBrokerWrite(isDisabled: true), id: 1);
      expect(manage.updated!.toJson(), {'is_disabled': true});
      await backend.saveObserverBroker(const ObserverBrokerWrite(password: ''), id: 1);
      expect(manage.updated!.toJson(), {'password': ''});
      await backend.saveObserverBroker(const ObserverBrokerWrite(name: 'n', host: 'h', password: kPassword));
      expect(manage.created!.toJson()['password'], kPassword);
      expect(log.lines.join('\n'), isNot(contains(kPassword)));
      expect(const ObserverBrokerWrite(password: kPassword).toString(), isNot(contains(kPassword)));
    });

    test('a new broker saved switched off is switched off even if the create ignored it', () async {
      await backend.saveObserverBroker(const ObserverBrokerWrite(name: 'n', host: 'h', isDisabled: true));
      expect(manage.created!.isDisabled, isTrue);
      expect(manage.updated!.toJson(), {'is_disabled': true});
    });

    test('a preset broker back to a typed-in one sends preset ""', () async {
      await backend.saveObserverBroker(const ObserverBrokerWrite(preset: '', name: 'n', host: 'h', port: 1883), id: 1);
      expect(manage.updated!.toJson()['preset'], '');
    });
  });

  group('form checks', () {
    test('analyzer URL', () {
      expect(analyzerUrlProblem(''), 'required');
      expect(analyzerUrlProblem('ftp://x/{packetHash}'), 'invalid_scheme');
      expect(analyzerUrlProblem('https://x/'), 'missing_placeholder');
      expect(analyzerUrlProblem(' https://x/{packetHash} '), isNull);
    });

    test('IATA: empty or three letters', () {
      expect(iataValid(''), isTrue);
      expect(iataValid('krk'), isTrue);
      expect(iataValid('KR'), isFalse);
      expect(iataValid('KR1'), isFalse);
    });
  });

  group('pages', () {
    testWidgets('observer: state, counters and broker states', (t) async {
      final b = PageBackend(_state());
      await t.pumpWidget(_app(b, const ObserverPage(serverId: 's1', pollEvery: Duration(hours: 1))));
      await t.pumpAndSettle();
      expect(find.textContaining('Packets captured: 12, published: 10'), findsOneWidget);
      expect(find.text('None (flat topics)'), findsOneWidget);
      expect(find.text('Only over Wi-Fi'), findsNothing); // not of a server
      expect(find.text('Good'), findsOneWidget);
      expect(find.textContaining('Connected'), findsOneWidget);
      expect(find.textContaining('not authorised'), findsOneWidget);
    });

    testWidgets('broker switch sends only is_disabled', (t) async {
      final b = PageBackend(_state());
      await t.pumpWidget(_app(b, const ObserverPage(serverId: 's1', pollEvery: Duration(hours: 1))));
      await t.pumpAndSettle();
      await t.tap(find.byType(Switch).last);
      await t.pump(const Duration(seconds: 2));
      expect(b.writes.single.isDisabled, isTrue);
      expect(b.writes.single.password, isNull);
      expect(b.writes.single.host, isNull);
    });

    testWidgets('new broker from a preset: IATA warning, no approval text without a contact', (t) async {
      await t.pumpWidget(_app(PageBackend(_state()), ObserverBrokerPage(serverId: 's1', state: _state())));
      await t.pumpAndSettle();
      expect(find.text('mqtt.example:8883'), findsOneWidget);
      expect(find.textContaining('needs a location code'), findsOneWidget);
      expect(find.textContaining('approved'), findsNothing);
      expect(find.text('ABCDEF0123'), findsNothing);
      // The preset's label is the name; no host field for a preset.
      expect(find.widgetWithText(TextField, 'Preset One'), findsWidgets);
      expect(find.widgetWithText(TextField, 'Host'), findsNothing);
      // Custom: the preset's label does not stay as the name.
      await t.tap(find.text('Preset One').first);
      await t.pumpAndSettle();
      await t.tap(find.text('Custom (host, port, login)').last);
      await t.pumpAndSettle();
      expect(find.widgetWithText(TextField, 'Host'), findsOneWidget);
      expect(find.widgetWithText(TextField, 'Preset One'), findsNothing);
    });

    testWidgets('approval contact and the radio key only when the server gives one', (t) async {
      final s = _state(approval: 'ops@example.org', iata: 'krk');
      await t.pumpWidget(_app(PageBackend(s), ObserverBrokerPage(serverId: 's1', state: s)));
      await t.pumpAndSettle();
      expect(find.textContaining('ops@example.org'), findsOneWidget);
      expect(find.text('ABCDEF0123'), findsOneWidget);
      expect(find.textContaining('needs a location code'), findsNothing);
    });

    testWidgets('editing a typed-in broker never shows the password', (t) async {
      final s = _state(brokers: const [
        ObserverBrokerInfo(id: 1, name: 'Mine', host: 'h.example', port: 1883, username: 'u', hasPassword: true),
      ]);
      await t.pumpWidget(_app(PageBackend(s), ObserverBrokerPage(serverId: 's1', state: s, broker: s.brokers.first)));
      await t.pumpAndSettle();
      expect(find.widgetWithText(TextField, 'h.example'), findsOneWidget);
      expect(find.textContaining('Leave this empty to keep it'), findsOneWidget);
      expect(find.text('Remove the stored password'), findsOneWidget);
    });

    testWidgets('a viewer reads the analyzers, changes nothing', (t) async {
      final b = PageBackend(_state(), list: const [
        AnalyzerInfo(id: 1, name: 'One', urlTemplate: 'https://x/{packetHash}', isDefault: true),
      ]);
      await t.pumpWidget(_app(b, const AnalyzersPage(serverId: 's1'), role: DeviceRole.viewer));
      await t.pumpAndSettle();
      expect(find.text('One'), findsOneWidget);
      expect(find.byType(FloatingActionButton), findsNothing);
      expect(find.byType(Switch), findsNothing);
      expect(find.textContaining('Only the server'), findsOneWidget);
    });

    testWidgets('the owner sees the switches and the add button', (t) async {
      final b = PageBackend(_state(), list: const [
        AnalyzerInfo(id: 1, name: 'One', urlTemplate: 'https://x/{packetHash}', isDefault: true),
        AnalyzerInfo(id: 2, name: 'Off', urlTemplate: 'https://y/{packetHash}', isDisabled: true),
      ]);
      await t.pumpWidget(_app(b, const AnalyzersPage(serverId: 's1')));
      await t.pumpAndSettle();
      expect(find.byType(FloatingActionButton), findsOneWidget);
      expect(find.byType(Switch), findsNWidgets(2));
      expect(find.text('Switched off\nhttps://y/{packetHash}'), findsOneWidget);
    });
  });

  group('Radio tab gate', () {
    Widget tab({required Set<Cap> features, required bool hybrid, DeviceRole role = DeviceRole.owner}) =>
        ProviderScope(
          overrides: [
            appDirProvider.overrideWith((ref) async => Directory.systemTemp.createTempSync('mcapp_gate')),
            secretStoreProvider.overrideWithValue(MemorySecretStore()),
            roleProvider('s1').overrideWith((ref) async => role),
            radioDetailsProvider('s1').overrideWith((ref) async => null),
            radioStatsProvider('s1').overrideWith((ref) async => null),
            capabilitiesProvider('s1').overrideWith((ref) async => Capabilities(features)),
            webUiSupportProvider('s1')
                .overrideWith((ref) async => hybrid ? const WebUiSupport(signOn: true, embed: true) : WebUiSupport.none),
          ],
          child: MaterialApp(
            localizationsDelegates: McApp.localizationsDelegates,
            supportedLocales: const [Locale('en')],
            home: const RadioTab(serverId: 's1'),
          ),
        );

    ListTile tile(WidgetTester t, String title) => t.widget<ListTile>(find.widgetWithText(ListTile, title));

    testWidgets('revision 10: both tiles, native pages', (t) async {
      await t.pumpWidget(tab(features: {Cap.observer, Cap.analyzersWrite}, hybrid: true));
      await t.pumpAndSettle();
      expect(tile(t, 'Observer (MQTT)').enabled, isTrue);
      await t.tap(find.text('Analyzers'));
      await t.pump();
      await t.pump(const Duration(milliseconds: 500));
      expect(find.byType(AnalyzersPage), findsOneWidget);
    });

    testWidgets('older server with the hybrid web UI: tiles stay (web UI path)', (t) async {
      await t.pumpWidget(tab(features: const {}, hybrid: true));
      await t.pumpAndSettle();
      expect(find.text('Observer (MQTT)'), findsOneWidget);
      expect(find.text('Analyzers'), findsOneWidget);
    });

    testWidgets('older server without it: no tiles', (t) async {
      await t.pumpWidget(tab(features: const {}, hybrid: false));
      await t.pumpAndSettle();
      expect(find.text('Observer (MQTT)'), findsNothing);
      expect(find.text('Analyzers'), findsNothing);
    });

    testWidgets('a viewer: observer greyed out, analyzers open', (t) async {
      await t.pumpWidget(tab(features: {Cap.observer, Cap.analyzersWrite}, hybrid: true, role: DeviceRole.viewer));
      await t.pumpAndSettle();
      expect(tile(t, 'Observer (MQTT)').enabled, isFalse);
      // Below the viewer hint and Message sending (T24): scrolled to.
      await t.scrollUntilVisible(find.text('Analyzers'), 100);
      expect(tile(t, 'Analyzers').enabled, isTrue);
    });

    testWidgets('web tools drop the two web tiles on revision 10', (t) async {
      Widget tools(Set<Cap> f) => ProviderScope(
            overrides: [
              roleProvider('s1').overrideWith((ref) async => DeviceRole.owner),
              capabilitiesProvider('s1').overrideWith((ref) async => Capabilities(f)),
            ],
            child: MaterialApp(
              localizationsDelegates: McApp.localizationsDelegates,
              supportedLocales: const [Locale('en')],
              home: const WebToolsPage(serverId: 's1'),
            ),
          );
      await t.pumpWidget(tools({Cap.observer, Cap.analyzersWrite}));
      await t.pumpAndSettle();
      await t.scrollUntilVisible(find.text('Updates'), 200);
      expect(find.text('Observer and MQTT'), findsNothing);
      expect(find.text('Analyzer links'), findsNothing);
      // A fresh scope: an older server keeps them.
      await t.pumpWidget(const SizedBox());
      await t.pumpWidget(tools(const {}));
      await t.pumpAndSettle();
      await t.scrollUntilVisible(find.text('Updates'), 200);
      expect(find.text('Observer and MQTT'), findsOneWidget);
    });
  });
}
