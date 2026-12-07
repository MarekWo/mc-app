import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mc_api/mc_api.dart';
import 'package:mc_app/app.dart';
import 'package:mc_app/app_providers.dart';
import 'package:mc_app/core/net/http.dart';
import 'package:mc_app/core/storage/config_store.dart';
import 'package:mc_app/core/storage/secret_store.dart';
import 'package:mc_app/features/servers/add_server_page.dart';
import 'package:mc_app/features/servers/demo.dart';
import 'package:mc_app/features/servers/pairing.dart';
import 'package:mc_app/features/servers/server_config.dart';
import 'package:mc_app/features/servers/server_probe.dart';
import 'package:mc_app/l10n/app_localizations.dart';

/// Answers by path; records what was posted.
class ScriptedAdapter implements HttpClientAdapter {
  ScriptedAdapter(this.routes);
  final Map<String, (int, String)> routes;
  final posted = <String, Object?>{};

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? requestStream,
      Future<void>? cancelFuture) async {
    if (requestStream != null) {
      final bytes = await requestStream.expand((b) => b).toList();
      posted[options.path] = jsonDecode(utf8.decode(bytes));
    }
    final r = routes[options.path] ?? (404, '{"error":{"code":"not_found","message":"x"}}');
    return ResponseBody.fromString(r.$2, r.$1, headers: {
      'content-type': ['application/json'],
      if (r.$1 == 429) 'retry-after': ['60'],
    });
  }

  @override
  void close({bool force = false}) {}
}

ServerInfo info({List<String> features = const ['sync']}) => ServerInfo.fromJson({
      'api_revision': 6,
      'api_version': 1,
      'auth': {
        'demo': true,
        'enabled': true,
        'methods': ['pairing_code', 'password'],
        'setup_required': false,
        'token_header': 'X-MC-Token',
      },
      'build': 'x',
      'features': features,
      'instance': 'demo-inst',
      'min_app': null,
      'name': 'mc-webui',
      'version': '3.0.0',
    });

void main() {
  group('joinDemo', () {
    late ScriptedAdapter adapter;
    Future<PairResult> run(Map<String, (int, String)> routes) {
      adapter = ScriptedAdapter(routes);
      return joinDemo(
        endpoint: const Endpoint(baseUrl: 'https://demo.example.org'),
        deviceName: 'mc-app (android)',
        apiFactory: (e) {
          final api = buildApi(e);
          api.dio.httpClientAdapter = adapter;
          return api;
        },
      );
    }

    test('a viewer token of its own', () async {
      final r = await run({
        '/api/v1/auth/demo-device': (
          201,
          jsonEncode({
            'token': 't0k3n',
            'device_id': 7,
            'role': 'viewer',
            'name': 'mc-app (android)',
            'idle_expiry_seconds': 1209600,
          })
        ),
      });
      expect(r, isA<PairOk>());
      final issued = (r as PairOk).issued;
      expect(issued.role, TokenIssuedRoleEnum.viewer);
      expect(issued.deviceId, 7);
      expect(issued.token, 't0k3n');
      expect(adapter.posted['/api/v1/auth/demo-device'], {'device_name': 'mc-app (android)'});
    });

    test('anything but a viewer is refused', () async {
      final r = await run({
        '/api/v1/auth/demo-device': (
          201,
          jsonEncode({
            'token': 't',
            'device_id': 1,
            'role': 'owner',
            'name': 'x',
            'idle_expiry_seconds': 1,
          })
        ),
      });
      expect((r as PairFailed).reason, 'bad_answer');
    });

    test('not a demo server: not_found', () async {
      final r = await run({});
      expect((r as PairFailed).reason, 'not_found');
    });

    test('join limit: too_many_attempts', () async {
      final r = await run({
        '/api/v1/auth/demo-device': (
          429,
          '{"error":{"code":"too_many_attempts","message":"x"}}'
        ),
      });
      expect((r as PairFailed).reason, 'too_many_attempts');
    });
  });

  test('the demo is offered only when the server advertises it', () {
    expect(ProbeOk(info(features: ['sync', demoFeature])).canJoinDemo, isTrue);
    expect(ProbeOk(info()).canJoinDemo, isFalse);
  });

  test('a demo server keeps its flag', () {
    const s = ServerConfig(id: 'a', name: 'n', baseUrl: 'https://x', role: 'viewer', demo: true);
    final back = ServerConfig.fromJson(jsonDecode(jsonEncode(s.toJson())) as Map<String, Object?>);
    expect(back.demo, isTrue);
    expect(back.copyWith(authRevoked: true).demo, isTrue);
    expect(ServerConfig.fromJson(const {'id': 'b', 'name': 'n', 'baseUrl': 'https://y'}).demo,
        isFalse);
    expect(s.toJson().containsKey('demo'), isTrue);
    expect(const ServerConfig(id: 'c', name: 'n', baseUrl: 'https://z').toJson().containsKey('demo'),
        isFalse);
  });

  group('add-server screen', () {
    late Directory dir;
    setUp(() => dir = Directory.systemTemp.createTempSync('mcapp_demo'));
    tearDown(() => dir.deleteSync(recursive: true));

    late ProviderContainer container;
    late MemorySecretStore secrets;
    final joins = <String>[];

    Future<void> pump(WidgetTester tester, {ProbeOk? demo, ServerConfig? replace}) async {
      secrets = MemorySecretStore();
      joins.clear();
      container = ProviderContainer(overrides: [
        demoProbeProvider.overrideWith((ref) async => demo),
        appDirProvider.overrideWith((ref) async => dir),
        secretStoreProvider.overrideWithValue(secrets),
        demoJoinProvider.overrideWithValue(({required endpoint, required deviceName}) async {
          joins.add('${endpoint.baseUrl} $deviceName');
          return PairOk(TokenIssued(
              token: 'demo-token', deviceId: 42, role: TokenIssuedRoleEnum.viewer, name: deviceName));
        }),
      ]);
      addTearDown(container.dispose);
      // Load the config store in the real zone: file I/O never ends in fake async.
      await tester.runAsync(() => container.read(configProvider.future));
      await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: McApp.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: AddServerPage(replace: replace),
        ),
      ));
      await tester.pumpAndSettle();
    }

    final demoProbe = ProbeOk(info(features: [demoFeature]));

    testWidgets('shows "Try the demo" when the demo server offers it', (tester) async {
      await pump(tester, demo: demoProbe);
      expect(find.byKey(const Key('tryDemo')), findsOneWidget);
      expect(find.text('Try the demo'), findsOneWidget);
    });

    testWidgets('hides it when the demo server is not reachable or does not offer it',
        (tester) async {
      await pump(tester);
      expect(find.byKey(const Key('tryDemo')), findsNothing);
      expect(find.byType(TextField), findsWidgets);
    });

    testWidgets('re-pairing an ordinary server does not offer the demo', (tester) async {
      await pump(tester,
          demo: demoProbe,
          replace: const ServerConfig(id: 'a', name: 'n', baseUrl: 'https://mine', role: 'owner'));
      expect(find.byKey(const Key('tryDemo')), findsNothing);
    });

    /// Taps "Try the demo" on a pushed AddServerPage (it pops itself when
    /// saved) and lets the real file writes of the config store finish.
    Future<String?> tapAndWait(WidgetTester tester) async {
      String? popped;
      var closed = false;
      final nav = tester.state<NavigatorState>(find.byType(Navigator));
      nav.push<String>(MaterialPageRoute(builder: (_) => const AddServerPage())).then((v) {
        popped = v;
        closed = true;
      });
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('tryDemo')).last);
      for (var i = 0; i < 100 && !closed; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
        await tester.pump();
      }
      expect(closed, isTrue, reason: 'the page pops once the server is saved');
      return popped;
    }

    Future<List<ServerConfig>> servers(WidgetTester tester) async =>
        (await tester.runAsync(() => container.read(configProvider.future)))!.servers;

    testWidgets('one tap joins and saves a demo viewer server', (tester) async {
      await pump(tester, demo: demoProbe);
      final id = await tapAndWait(tester);
      expect(joins.single, startsWith('$demoServerUrl mc-app ('));
      final saved = (await servers(tester)).single;
      expect(saved.id, id);
      expect(saved.demo, isTrue);
      expect(saved.role, 'viewer');
      expect(saved.deviceId, 42);
      expect(saved.baseUrl, demoServerUrl);
      expect(saved.instance, 'demo-inst');
      expect((await tester.runAsync(() => secrets.read(saved.id)))!.token, 'demo-token');
    });

    testWidgets('joining again reuses the dropped demo entry', (tester) async {
      const old = ServerConfig(
          id: 'old-demo', name: 'n', baseUrl: demoServerUrl, role: 'viewer', demo: true,
          authRevoked: true);
      await tester.runAsync(() => ConfigStore(dir).save(const AppConfig(servers: [old])));
      await pump(tester, demo: demoProbe);
      expect(await tapAndWait(tester), 'old-demo');
      final list = await servers(tester);
      expect(list.map((s) => s.id), ['old-demo']);
      expect(list.single.authRevoked, isFalse);
    });

    testWidgets('a dropped demo token offers to join again', (tester) async {
      await pump(tester,
          demo: demoProbe,
          replace: const ServerConfig(
              id: 'a', name: 'n', baseUrl: demoServerUrl, role: 'viewer', demo: true,
              authRevoked: true));
      expect(find.text('Join the demo again'), findsOneWidget);
    });
  });
}
