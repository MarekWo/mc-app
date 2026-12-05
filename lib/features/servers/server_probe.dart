import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:mc_api/mc_api.dart';

import '../../core/app_info.dart';
import '../../core/net/http.dart';

/// What GET /api/v1/server said about an address.
sealed class ProbeResult {
  const ProbeResult();
}

/// A 3.x server this app can pair with.
class ProbeOk extends ProbeResult {
  const ProbeOk(this.info);
  final ServerInfo info;

  bool get canPairWithCode =>
      info.auth.methods.contains(ServerInfoAuthMethodsEnum.pairingCode);
}

/// A 2.x server (404 that is not JSON): it has no /api/v1. The user should
/// update the server or use its web UI.
class ProbeLegacy extends ProbeResult {
  const ProbeLegacy({this.version});
  final String? version;
}

/// A reverse proxy asked for HTTP Basic credentials (or refused the given ones).
class ProbeProxyAuth extends ProbeResult {
  const ProbeProxyAuth({required this.hadCredentials});
  final bool hadCredentials;
}

/// The server is 3.x but needs something before an app can pair.
class ProbeNotReady extends ProbeResult {
  const ProbeNotReady(this.reason);

  /// setup_required (no owner password yet), app_too_old, api_unsupported.
  final String reason;
}

class ProbeFailed extends ProbeResult {
  const ProbeFailed(this.reason);
  final String reason;
}

class ServerProbe {
  ServerProbe({Dio Function(Endpoint)? dioFactory})
      : _dioFactory = dioFactory ?? buildDio;

  final Dio Function(Endpoint) _dioFactory;

  Future<ProbeResult> probe(Endpoint endpoint) async {
    final dio = _dioFactory(endpoint);
    try {
      final r = await dio.get<String>(
        '/api/v1/server',
        options: Options(
          responseType: ResponseType.plain,
          validateStatus: (_) => true,
        ),
      );
      return await _classify(dio, endpoint, r);
    } on DioException catch (e) {
      return ProbeFailed(describeError(e));
    } finally {
      dio.close();
    }
  }

  Future<ProbeResult> _classify(Dio dio, Endpoint endpoint, Response<String> r) async {
    final status = r.statusCode ?? 0;
    final body = r.data ?? '';
    final json = _tryJson(body);

    if (status == 401 && json == null) {
      final challenge = r.headers.value('www-authenticate') ?? '';
      if (challenge.toLowerCase().startsWith('basic') || challenge.isEmpty) {
        return ProbeProxyAuth(hadCredentials: endpoint.proxyUser != null);
      }
    }
    if (status == 404 && json == null) {
      return ProbeLegacy(version: await _legacyVersion(dio));
    }
    if (status != 200 || json is! Map) {
      return ProbeFailed('http_$status');
    }
    final ServerInfo info;
    try {
      info = ServerInfo.fromJson(json.cast<String, dynamic>());
    } catch (_) {
      return const ProbeFailed('bad_answer');
    }
    if (info.apiVersion != supportedApiVersion) {
      return const ProbeNotReady('api_unsupported');
    }
    final minApp = info.minApp;
    if (minApp != null && compareSemver(appVersion, minApp) < 0) {
      return const ProbeNotReady('app_too_old');
    }
    if (info.auth.setupRequired) return const ProbeNotReady('setup_required');
    return ProbeOk(info);
  }

  Future<String?> _legacyVersion(Dio dio) async {
    try {
      final r = await dio.get<String>('/api/version',
          options: Options(responseType: ResponseType.plain, validateStatus: (_) => true));
      final j = _tryJson(r.data ?? '');
      if (j is Map && j['version'] is String) return j['version'] as String;
    } catch (_) {}
    return null;
  }

  static Object? _tryJson(String s) {
    try {
      return jsonDecode(s);
    } catch (_) {
      return null;
    }
  }
}
