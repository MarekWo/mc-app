import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mc_app/core/app_info.dart';
import 'package:mc_app/core/log.dart';
import 'package:mc_app/core/net/http.dart';
import 'package:mc_app/features/servers/pairing_uri.dart';
import 'package:mc_app/features/servers/server_config.dart';

void main() {
  test('appVersion matches pubspec.yaml', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final v = RegExp(r'^version:\s*([0-9.]+)', multiLine: true).firstMatch(pubspec)![1];
    expect(appVersion, v);
  });

  test('semver comparison', () {
    expect(compareSemver('0.1.0', '1.0.0'), isNegative);
    expect(compareSemver('1.2.0', '1.10.0'), isNegative);
    expect(compareSemver('1.0.0-beta.1', '1.0.0'), 0);
    expect(compareSemver('2.0', '1.9.9'), isPositive);
  });

  group('pairing QR', () {
    test('the server format is read', () {
      final p = PairingUri.parse(
          'mcwebui://pair?v=1&url=${Uri.encodeComponent('https://mc.example.org/')}&code=AB12-CD34');
      expect(p!.baseUrl, 'https://mc.example.org');
      expect(p.code, 'AB12-CD34');
    });
    test('other codes are refused', () {
      expect(PairingUri.parse('https://example.org'), isNull);
      expect(PairingUri.parse('mcwebui://pair?v=2&url=https%3A%2F%2Fx&code=1'), isNull);
      expect(PairingUri.parse('mcwebui://pair?v=1&code=1'), isNull);
      expect(PairingUri.parse('mcwebui://pair?v=1&url=ftp%3A%2F%2Fx&code=1'), isNull);
    });
  });

  test('server addresses are normalised; credentials in the URL are refused', () {
    expect(normalizeBaseUrl('mc.example.org'), 'https://mc.example.org');
    expect(normalizeBaseUrl(' http://192.168.1.5:5000/ '), 'http://192.168.1.5:5000');
    expect(normalizeBaseUrl('https://user:pw@mc.example.org'), isNull);
    expect(normalizeBaseUrl('ftp://x'), isNull);
    expect(normalizeBaseUrl(''), isNull);
  });

  test('endpoint headers: token in X-MC-Token, proxy in Authorization', () {
    const e = Endpoint(
        baseUrl: 'https://h/prefix', token: 'tok', proxyUser: 'u', proxyPassword: 'p');
    expect(e.headers(), {
      'Authorization': 'Basic ${base64.encode(utf8.encode('u:p'))}',
      'X-MC-Token': 'tok',
    });
    expect(e.headers(withToken: false).containsKey('X-MC-Token'), isFalse);
    expect(e.wsUri.toString(), 'wss://h/prefix/api/v1/ws');
    expect(const Endpoint(baseUrl: 'http://10.0.0.2:5000').wsUri.toString(),
        'ws://10.0.0.2:5000/api/v1/ws');
    expect('$e', isNot(contains('tok')));
  });

  test('the logger redacts secrets', () {
    expect(Log.redact('Authorization: Basic dTpw'), isNot(contains('dTpw')));
    expect(Log.redact('token=abc123'), 'token=<redacted>');
    expect(Log.redact('wss://u:p@host/api'), 'wss://<redacted>@host/api');
    expect('${const ServerSecrets(token: 'x', proxyPassword: 'y')}', isNot(contains('x')));
  });
}
