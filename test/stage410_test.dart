// Stage 4.10: the web UI's screens inside the app (hybrid screens).
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:mc_api/mc_api.dart' as v1;
import 'package:mc_app/core/backend/mesh_backend.dart';
import 'package:mc_app/core/log.dart';
import 'package:mc_app/features/sync/db/data_db.dart';
import 'package:mc_app/features/sync/manage_source.dart';
import 'package:mc_app/features/sync/remote_backend.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mc_app/app.dart';
import 'package:mc_app/app_providers.dart';
import 'package:mc_app/features/webui/sign_on_flow.dart';
import 'package:mc_app/features/webui/web_links.dart';
import 'package:mc_app/features/webui/web_tools_page.dart';
import 'package:material_ui/material_ui.dart';

import 'outbox_test.dart' show FakeWrites;
import 'support/fake_server.dart';

const kRep = 'AB000000000000000000000000000000000000000000000000000000000000A1';
const kSecret = 'c0de0000secret0000c0de';

v1.ServerInfo infoWith(List<String> features) => v1.ServerInfo.fromJson({
      'api_revision': 8,
      'api_version': 1,
      'auth': {
        'demo': false,
        'enabled': true,
        'methods': ['pairing_code', 'password'],
        'setup_required': false,
        'token_header': 'X-MC-Token',
      },
      'build': 'x',
      'features': features,
      'instance': 'inst-1',
      'min_app': null,
      'name': 'Test server',
      'version': '3.0.0',
    });

class FakeManage implements ManageSource {
  List<String> features = const ['sync', 'auth.web_session', 'web.embed'];
  Object? infoError;
  int infoCalls = 0;
  String signinPath = '/auth/app-signin';
  Object? codeError;

  @override
  Future<v1.ServerInfo> serverInfo() async {
    infoCalls++;
    final e = infoError;
    if (e != null) throw e;
    return infoWith(features);
  }

  @override
  Future<v1.WebSessionCode> webSessionCode() async {
    final e = codeError;
    if (e != null) throw e;
    return v1.WebSessionCode(code: kSecret, expiresIn: 60, signinPath: signinPath);
  }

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

DioException _status(int code, String error) => DioException(
      requestOptions: RequestOptions(path: '/x'),
      response: Response(
        requestOptions: RequestOptions(path: '/x'),
        statusCode: code,
        data: {
          'error': {'code': error, 'message': error}
        },
      ),
      type: DioExceptionType.badResponse,
    );

Map<String, String> _form(List<int> body) => Uri.splitQueryString(utf8.decode(body));

void main() {
  group('deep links', () {
    test('path analyzer for one message, its copy and the map', () {
      final l = WebLink.analyzerMessage('5f3a9c', path: 'a1b2');
      expect(l.path, '/path-analyzer?hash=5f3a9c&path=a1b2&view=map');
      expect(l.ownerOnly, isFalse);
      expect(WebLink.analyzerMessage('5f3a9c').path, '/path-analyzer?hash=5f3a9c&view=map');
    });

    test('a repeater on routes: the first key byte matches every hash size', () {
      expect(WebLink.analyzerRepeater(kRep).path, '/path-analyzer?token=ab&days=7');
    });

    test('names are percent-encoded: no raw spaces reach the server', () {
      final l = WebLink.analyzerSender('PL-KRA Węgrzce 2');
      expect(l.path, isNot(contains(' ')));
      expect(Uri.parse(l.path).queryParameters['sender'], 'PL-KRA Węgrzce 2');
      // A name with the analyzer's sequence separator stays one value.
      expect(Uri.parse(WebLink.analyzerSender('a>b & c').path).queryParameters['sender'], 'a>b & c');
    });

    test('repeater management: owner only, key lower case, the pane', () {
      final l = WebLink.repeater(kRep, tool: 'neighbors');
      expect(l.ownerOnly, isTrue);
      expect(l.path, '/repeaters/manage?pubkey=${kRep.toLowerCase()}&tool=neighbors');
      expect(WebLink.repeater(kRep).path, '/repeaters/manage?pubkey=${kRep.toLowerCase()}');
    });

    test('archive of a day, optionally one channel slot', () {
      expect(WebLink.archive(DateTime(2026, 3, 7)).path, '/?archive=2026-03-07');
      expect(WebLink.archive(DateTime(2026, 12, 10), channel: 0).path, '/?archive=2026-12-10&channel=0');
    });

    test('admin screens are owner only; /?open= screens close themselves', () {
      for (final l in [
        WebLink.observer,
        WebLink.diagnostics,
        WebLink.systemLog,
        WebLink.console,
        WebLink.backups,
        WebLink.updater,
      ]) {
        expect(l.ownerOnly, isTrue, reason: l.path);
      }
      expect(WebLink.contactCleanup.ownerOnly, isFalse);
      expect(WebLink.analyzerTemplates.ownerOnly, isFalse);
      expect(WebLink.backups.closesItself, isTrue);
      expect(WebLink.analyzerTemplates.closesItself, isTrue);
      expect(WebLink.systemLog.closesItself, isFalse);
      expect(WebLink.archive(DateTime(2026)).closesItself, isFalse);
      expect(WebLink.home.closesItself, isFalse);
    });

    test('the whole web UI keeps its own menu (no app look)', () {
      expect(WebLink.home.embedded, isFalse);
      expect(WebLink.console.embedded, isTrue);
      expect(WebLink.archive(DateTime(2026)).embedded, isTrue);
    });
  });

  group('sign-on form', () {
    test('code, next, app look, theme and language', () {
      final f = _form(signOnBody(
          code: kSecret, next: '/repeaters/manage?pubkey=ab&tool=cli', theme: 'dark', lang: 'pl'));
      expect(f, {
        'code': kSecret,
        'next': '/repeaters/manage?pubkey=ab&tool=cli',
        'embed': 'app',
        'theme': 'dark',
        'lang': 'pl',
      });
    });

    test('the whole web UI ends the app look of the session', () {
      final f = _form(signOnBody(code: kSecret, next: '/', embed: false));
      expect(f['embed'], 'off');
      expect(f.containsKey('theme'), isFalse);
    });

    test('a theme or language change rewrites the address, keeping its query', () {
      final u = Uri.parse(withLook('https://mc.example.org/path-analyzer?days=3', theme: 'light', lang: 'en'));
      expect(u.queryParameters, {'days': '3', 'theme': 'light', 'lang': 'en'});
      expect(u.path, '/path-analyzer');
    });

    test('sign-on steps and the login page are recognised', () {
      expect(isSignOnPage('https://mc.example.org/login?next=%2F'), isTrue);
      expect(isSignOnPage('https://mc.example.org/auth/app-signin'), isTrue);
      expect(isSignOnPage('https://mc.example.org/logout'), isTrue);
      expect(isSignOnPage('https://mc.example.org/'), isFalse);
      expect(isSignOnPage('https://mc.example.org/logs'), isFalse);
    });
  });

  group('RemoteBackend', () {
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

    test('revision 8 features: hybrid screens; read once', () async {
      final s = await backend.webUiSupport();
      expect(s.signOn, isTrue);
      expect(s.embed, isTrue);
      expect(s.hybrid, isTrue);
      await backend.webUiSupport();
      expect(manage.infoCalls, 1);
    });

    test('an older server: no sign-on, the plain web UI', () async {
      manage.features = const ['sync', 'auth.demo_device'];
      final s = await backend.webUiSupport();
      expect(s.hybrid, isFalse);
      expect(s.signOn, isFalse);
    });

    test('sign-on without embed is not hybrid', () async {
      manage.features = const ['auth.web_session'];
      expect((await backend.webUiSupport()).hybrid, isFalse);
    });

    test('unreachable: throws and is asked again next time', () async {
      manage.infoError = DioException(
          requestOptions: RequestOptions(path: '/api/v1/server'), type: DioExceptionType.connectionError);
      await expectLater(backend.webUiSupport(), throwsA(isA<ActionFailed>()));
      manage.infoError = null;
      expect((await backend.webUiSupport()).hybrid, isTrue);
      expect(manage.infoCalls, 2);
    });

    test('a sign-on code; the code is never logged or printed', () async {
      final c = await backend.webSignOnCode();
      expect(c.code, kSecret);
      expect(c.signinPath, '/auth/app-signin');
      expect(c.toString(), isNot(contains(kSecret)));
      expect(log.lines.join('\n'), isNot(contains(kSecret)));
    });

    test('only a same-site sign-in path is followed', () async {
      for (final bad in ['https://evil.example/x', '//evil.example/x', 'auth/app-signin']) {
        manage.signinPath = bad;
        expect((await backend.webSignOnCode()).signinPath, '/auth/app-signin', reason: bad);
      }
    });

    test('rate limit and refusals come back as ActionFailed', () async {
      manage.codeError = _status(429, 'too_many_attempts');
      await expectLater(
          backend.webSignOnCode(), throwsA(isA<ActionFailed>().having((e) => e.code, 'code', 'too_many_attempts')));
      manage.codeError = _status(403, 'token_required');
      await expectLater(
          backend.webSignOnCode(), throwsA(isA<ActionFailed>().having((e) => e.code, 'code', 'token_required')));
    });
  });

  group('web UI tools', () {
    Widget page(DeviceRole role) => ProviderScope(
          overrides: [roleProvider('s1').overrideWith((ref) async => role)],
          child: MaterialApp(
            localizationsDelegates: McApp.localizationsDelegates,
            supportedLocales: const [Locale('en')],
            home: const WebToolsPage(serverId: 's1'),
          ),
        );

    testWidgets('the owner sees the server administration', (t) async {
      await t.pumpWidget(page(DeviceRole.owner));
      await t.pumpAndSettle();
      expect(find.text('Path Analyzer'), findsOneWidget);
      expect(find.text('Contact cleanup'), findsOneWidget);
      await t.scrollUntilVisible(find.text('Updates'), 200);
      for (final s in ['Observer and MQTT', 'Diagnostics', 'System log', 'Console', 'Backups', 'Updates']) {
        expect(find.text(s), findsOneWidget, reason: s);
      }
    });

    testWidgets('a viewer sees only what the server lets viewers see', (t) async {
      await t.pumpWidget(page(DeviceRole.viewer));
      await t.pumpAndSettle();
      expect(find.text('Path Analyzer'), findsOneWidget);
      expect(find.text('Archive'), findsOneWidget);
      expect(find.text('Full web UI'), findsOneWidget);
      for (final s in ['Observer and MQTT', 'Diagnostics', 'System log', 'Console', 'Backups', 'Updates']) {
        expect(find.text(s), findsNothing, reason: s);
      }
    });
  });

  group('sign-on steps', () {
    const base = 'https://mc.example.org';

    test('logout, then a code, then the screen', () {
      final f = SignOnFlow(enabled: true, next: '/logs');
      expect(f.start(), SignOnStep.postLogout);
      expect(f.covered, isTrue);
      // A page of the visible view from before is not the logout.
      expect(f.pageFinished('$base/logs'), SignOnStep.none);
      expect(f.logoutFinished(f.generation), SignOnStep.signIn);
      expect(f.phase, SignOnPhase.signin);
      expect(f.codeArrived(f.generation), isTrue);
      expect(f.pageFinished('$base/logs'), SignOnStep.done);
      expect(f.covered, isFalse);
      // Later pages are the user's.
      expect(f.pageFinished('$base/console'), SignOnStep.none);
    });

    test('the logout finishing twice signs on once; a stray page is not the landing', () {
      final f = SignOnFlow(enabled: true, next: '/logs')..start();
      expect(f.logoutFinished(f.generation), SignOnStep.signIn);
      expect(f.logoutFinished(f.generation), SignOnStep.none);
      expect(f.pageFinished('$base/login'), SignOnStep.none);
      expect(f.codeArrived(f.generation), isTrue);
      expect(f.pageFinished('$base/logs'), SignOnStep.done);
    });

    test('a spent or expired code (back on the login) tries once more, then shows it', () {
      final f = SignOnFlow(enabled: true, next: '/logs')..start();
      f.logoutFinished(f.generation);
      f.codeArrived(f.generation);
      f.pageStarted('$base/auth/app-signin');
      expect(f.pageFinished('$base/login?next=%2Flogs'), SignOnStep.signIn);
      f.codeArrived(f.generation);
      f.pageStarted('$base/auth/app-signin');
      expect(f.pageFinished('$base/login?next=%2Flogs'), SignOnStep.done);
      expect(f.covered, isFalse);
    });

    test('a code of an older run (a refresh meanwhile) is not posted', () {
      final f = SignOnFlow(enabled: true, next: '/')..start();
      final old = f.generation;
      f.logoutFinished(old);
      f.start();
      expect(f.logoutFinished(old), SignOnStep.none);
      expect(f.codeArrived(old), isFalse);
      expect(f.codeFailed(old), isFalse);
      expect(f.covered, isTrue);
    });

    test('no code: the plain screen, uncovered', () {
      final f = SignOnFlow(enabled: true, next: '/')..start();
      f.logoutFinished(f.generation);
      expect(f.codeFailed(f.generation), isTrue);
      expect(f.covered, isFalse);
    });

    test('an older server loads the page as before', () {
      final f = SignOnFlow(enabled: false, next: '/');
      expect(f.start(), SignOnStep.loadPlain);
      expect(f.covered, isFalse);
      expect(f.pageFinished('$base/login'), SignOnStep.none);
    });

    test('a load error uncovers the view', () {
      final f = SignOnFlow(enabled: true, next: '/')..start();
      f.loadFailed();
      expect(f.covered, isFalse);
    });
  });

  group('sign-on events as Android reports them', () {
    const base = 'https://mc.example.org';

    test('late login events, the sign-in URL, then the screen (seen on the phone)', () {
      final f = SignOnFlow(enabled: true, next: '/repeaters/manage?pubkey=ab&tool=settings')..start();
      expect(f.logoutFinished(f.generation), SignOnStep.signIn);
      expect(f.codeArrived(f.generation), isTrue);
      // The logout's login page again, after the POST went out.
      f.pageStarted('$base/login');
      expect(f.pageFinished('$base/login'), SignOnStep.none);
      // The POST itself, then where it led.
      expect(f.pageFinished('$base/auth/app-signin'), SignOnStep.none);
      expect(f.covered, isTrue);
      expect(f.pageFinished('$base/repeaters/manage?pubkey=ab&tool=settings'), SignOnStep.done);
    });

    test('a bad code: after the sign-in the login page with next means try again', () {
      final f = SignOnFlow(enabled: true, next: '/logs')..start();
      f.logoutFinished(f.generation);
      f.codeArrived(f.generation);
      f.pageStarted('$base/auth/app-signin');
      expect(f.pageFinished('$base/login?next=%2Flogs'), SignOnStep.signIn);
    });

    test('the demo: the target path counts even without a sign-in event', () {
      final f = SignOnFlow(enabled: true, next: '/path-analyzer?days=1')..start();
      f.logoutFinished(f.generation);
      f.codeArrived(f.generation);
      expect(f.pageFinished('$base/'), SignOnStep.none);
      expect(f.pageFinished('$base/path-analyzer?days=1'), SignOnStep.done);
    });
  });

  group('sign-on events without a sign-in event (as on the phone)', () {
    const base = 'https://mc.example.org';

    test('a spent code: the login page with next is the answer, once more, then shown', () {
      final f = SignOnFlow(enabled: true, next: '/logs')..start();
      f.logoutFinished(f.generation);
      f.codeArrived(f.generation);
      expect(f.pageFinished('$base/login'), SignOnStep.none);
      expect(f.pageFinished('$base/login?next=%2Flogs'), SignOnStep.signIn);
      f.codeArrived(f.generation);
      expect(f.pageFinished('$base/login?next=%2Flogs'), SignOnStep.done);
      expect(f.covered, isFalse);
    });

    test('nothing comes in time: uncovered; a newer run is not touched', () {
      final f = SignOnFlow(enabled: true, next: '/logs')..start();
      final old = f.generation;
      f.start();
      expect(f.timedOut(old), isFalse);
      expect(f.covered, isTrue);
      expect(f.timedOut(f.generation), isTrue);
      expect(f.covered, isFalse);
      expect(f.timedOut(f.generation), isFalse);
    });
  });
}
