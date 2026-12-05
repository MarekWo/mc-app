import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mc_app/core/net/http.dart';
import 'package:mc_app/features/servers/server_probe.dart';

/// Answers by path; records the request headers.
class ScriptedAdapter implements HttpClientAdapter {
  ScriptedAdapter(this.routes);
  final Map<String, (int, String, Map<String, List<String>>)> routes;
  final seenHeaders = <Map<String, dynamic>>[];

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? requestStream,
      Future<void>? cancelFuture) async {
    seenHeaders.add(options.headers);
    final r = routes[options.path] ?? (404, 'Not Found', <String, List<String>>{});
    return ResponseBody.fromString(r.$2, r.$1, headers: r.$3);
  }

  @override
  void close({bool force = false}) {}
}

Map<String, dynamic> serverInfo({
  bool setup = false,
  String? minApp,
  int api = 1,
  List<String> methods = const ['pairing_code', 'password'],
}) =>
    {
      'api_revision': 2,
      'api_version': api,
      'auth': {
        'demo': false,
        'enabled': true,
        'methods': methods,
        'setup_required': setup,
        'token_header': 'X-MC-Token',
      },
      'build': 'x',
      'features': ['sync'],
      'instance': 'inst-1',
      'min_app': minApp,
      'name': 'Test server',
      'version': '3.0.0',
    };

const _json = {
  'content-type': ['application/json'],
};

void main() {
  late ScriptedAdapter adapter;

  Future<ProbeResult> probe(Map<String, (int, String, Map<String, List<String>>)> routes,
      {Endpoint endpoint = const Endpoint(baseUrl: 'https://mc.example.org')}) {
    adapter = ScriptedAdapter(routes);
    return ServerProbe(dioFactory: (e) => buildDio(e)..httpClientAdapter = adapter).probe(endpoint);
  }

  test('a 3.x server', () async {
    final r = await probe({'/api/v1/server': (200, jsonEncode(serverInfo()), _json)});
    expect(r, isA<ProbeOk>());
    expect((r as ProbeOk).info.name, 'Test server');
    expect(r.canPairWithCode, isTrue);
  });

  test('pairing codes not offered', () async {
    final r = await probe({
      '/api/v1/server': (200, jsonEncode(serverInfo(methods: ['password'])), _json)
    });
    expect((r as ProbeOk).canPairWithCode, isFalse);
  });

  test('2.x: a 404 that is not JSON, version from /api/version', () async {
    final r = await probe({
      '/api/v1/server': (404, '<html>Not Found</html>', {'content-type': ['text/html']}),
      '/api/version': (200, jsonEncode({'version': '2.20.0'}), _json),
    });
    expect(r, isA<ProbeLegacy>().having((l) => l.version, 'version', '2.20.0'));
  });

  test('a proxy asks for Basic auth (no credentials, then wrong ones)', () async {
    final challenge = {
      'www-authenticate': ['Basic realm="mc"'],
      'content-type': ['text/html'],
    };
    var r = await probe({'/api/v1/server': (401, '<html>401</html>', challenge)});
    expect(r, isA<ProbeProxyAuth>().having((p) => p.hadCredentials, 'had', false));

    r = await probe({'/api/v1/server': (401, '<html>401</html>', challenge)},
        endpoint: const Endpoint(
            baseUrl: 'https://mc.example.org', proxyUser: 'u', proxyPassword: 'p'));
    expect(r, isA<ProbeProxyAuth>().having((p) => p.hadCredentials, 'had', true));
    expect(adapter.seenHeaders.first['Authorization'], startsWith('Basic '));
  });

  test('setup required, app too old, unknown API version', () async {
    expect(await probe({'/api/v1/server': (200, jsonEncode(serverInfo(setup: true)), _json)}),
        isA<ProbeNotReady>().having((n) => n.reason, 'reason', 'setup_required'));
    expect(await probe({'/api/v1/server': (200, jsonEncode(serverInfo(minApp: '9.0.0')), _json)}),
        isA<ProbeNotReady>().having((n) => n.reason, 'reason', 'app_too_old'));
    expect(await probe({'/api/v1/server': (200, jsonEncode(serverInfo(api: 2)), _json)}),
        isA<ProbeNotReady>().having((n) => n.reason, 'reason', 'api_unsupported'));
  });

  test('a JSON error or another status is a failure with the status', () async {
    final r = await probe({
      '/api/v1/server': (503, jsonEncode({'error': {'code': 'starting', 'message': 'x'}}), _json)
    });
    expect(r, isA<ProbeFailed>().having((f) => f.reason, 'reason', 'http_503'));
  });
}
