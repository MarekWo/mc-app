import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:mc_api/mc_api.dart';

/// How to reach one server: address plus optional credentials.
class Endpoint {
  const Endpoint({
    required this.baseUrl,
    this.token,
    this.proxyUser,
    this.proxyPassword,
  });

  final String baseUrl;

  /// Device token, sent as X-MC-Token (never in Authorization).
  final String? token;

  /// HTTP Basic credentials of a reverse proxy in front of the server.
  final String? proxyUser;
  final String? proxyPassword;

  /// Headers for HTTP requests and the WebSocket handshake.
  Map<String, String> headers({bool withToken = true}) => {
        if (proxyUser != null && proxyUser!.isNotEmpty)
          'Authorization':
              'Basic ${base64.encode(utf8.encode('$proxyUser:${proxyPassword ?? ''}'))}',
        if (withToken && token != null && token!.isNotEmpty) 'X-MC-Token': token!,
      };

  Uri get wsUri {
    final u = Uri.parse(baseUrl);
    return u.replace(
      scheme: u.scheme == 'https' ? 'wss' : 'ws',
      path: '${u.path}/api/v1/ws',
    );
  }

  @override
  String toString() => 'Endpoint(<redacted>)';
}

/// Adds the proxy and token headers to every request. No logging here:
/// headers carry secrets.
class _AuthHeaders extends Interceptor {
  _AuthHeaders(this.endpoint);
  final Endpoint endpoint;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.headers.addAll(endpoint.headers());
    handler.next(options);
  }
}

/// A Dio for one server. Timeouts are raised over the generator's defaults
/// (api-v1-gaps.md section 4: some answers take longer than 5 s).
Dio buildDio(Endpoint endpoint) {
  final dio = Dio(BaseOptions(
    baseUrl: endpoint.baseUrl,
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 30),
    sendTimeout: const Duration(seconds: 30),
  ));
  dio.interceptors.add(_AuthHeaders(endpoint));
  return dio;
}

McApi buildApi(Endpoint endpoint) {
  final dio = buildDio(endpoint);
  // Our own interceptor list replaces the generated auth interceptors.
  return McApi(dio: dio, interceptors: const []);
}

/// The stable error code of a v1 error answer (`{"error": {"code"}}`), or null.
String? errorCode(Object e) {
  if (e is! DioException) return null;
  final data = e.response?.data;
  if (data is Map && data['error'] is Map) {
    final code = (data['error'] as Map)['code'];
    if (code is String) return code;
  }
  return null;
}

/// The server answered that the resource does not exist (any more): a v1
/// error 404 `not_found`. A 404 without a v1 body (a proxy, a wrong base URL
/// outside /api/v1) is not this. An unknown route inside /api/v1 also says
/// not_found, but the routes read here exist on every v1 server.
bool isGone(Object e) =>
    e is DioException && e.response?.statusCode == 404 && errorCode(e) == 'not_found';

/// A short reason for the UI and logs: the v1 error code, the HTTP status,
/// or the kind of transport failure. Never contains the URL or headers.
String describeError(Object e) {
  if (e is DioException) {
    final code = errorCode(e);
    if (code != null) return code;
    final status = e.response?.statusCode;
    if (status != null) return 'http_$status';
    return switch (e.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.sendTimeout =>
        'timeout',
      DioExceptionType.badCertificate => 'bad_certificate',
      DioExceptionType.connectionError => 'unreachable',
      _ => 'network',
    };
  }
  return e.runtimeType.toString();
}
