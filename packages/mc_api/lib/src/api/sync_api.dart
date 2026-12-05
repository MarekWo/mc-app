//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

import 'dart:async';

// ignore: unused_import
import 'dart:convert';
import 'package:mc_api/src/deserialize.dart';
import 'package:dio/dio.dart';

import 'package:mc_api/src/model/error.dart';
import 'package:mc_api/src/model/sync_page.dart';

class SyncApi {

  final Dio _dio;

  const SyncApi(this._dio);

  /// Events after a cursor
  /// 
  ///
  /// Parameters:
  /// * [since] - Cursor from the previous page (at most 256 characters); without it, or with one this server cannot continue: resync_required
  /// * [limit] - Events per page
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [SyncPage] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<SyncPage>> getSync({ 
    String? since,
    int? limit = 500,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/sync';
    final _options = Options(
      method: r'GET',
      headers: <String, dynamic>{
        ...?headers,
      },
      extra: <String, dynamic>{
        'secure': <Map<String, String>>[
          {
            'type': 'apiKey',
            'name': 'browserSession',
            'keyName': 'mc_session_&lt;instance&gt;',
            'where': '',
          },{
            'type': 'apiKey',
            'name': 'deviceToken',
            'keyName': 'X-MC-Token',
            'where': 'header',
          },
        ],
        ...?extra,
      },
      validateStatus: validateStatus,
    );

    final _queryParameters = <String, dynamic>{
      if (since != null) r'since': since,
      if (limit != null) r'limit': limit,
    };

    final _response = await _dio.request<Object>(
      _path,
      options: _options,
      queryParameters: _queryParameters,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    SyncPage? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<SyncPage, SyncPage>(rawData, 'SyncPage', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<SyncPage>(
      data: _responseData,
      headers: _response.headers,
      isRedirect: _response.isRedirect,
      requestOptions: _response.requestOptions,
      redirects: _response.redirects,
      statusCode: _response.statusCode,
      statusMessage: _response.statusMessage,
      extra: _response.extra,
    );
  }

  /// Live events over a WebSocket
  /// A WebSocket (JSON text frames). Not callable as plain HTTP (400).  1. Connect to ws(s)://&lt;server&gt;/api/v1/ws. Past a connection limit it closes    1013 (retry later): sockets before their auth frame 8 in all and 4 per    address, 8 per address in all, and the long-lived limit of the server,    of which viewers get half. For a handshake that carries a valid X-MC-Token    (recommended for apps) or session cookie only the last one applies; the    auth frame is needed all the same. A browser page of another origin is closed 1008. 2. With auth on, send within 3 s {\&quot;type\&quot;: \&quot;auth\&quot;, \&quot;token\&quot;: \&quot;&lt;device token&gt;\&quot;}    (apps) or {\&quot;type\&quot;: \&quot;auth\&quot;, \&quot;csrf\&quot;: \&quot;&lt;CSRF value&gt;\&quot;} (a browser page; the    session cookie travels with the handshake). Anything else, a bad    credential or nothing in time: close 4001. With auth off nothing is    needed (an auth frame is ignored). The server answers    {\&quot;type\&quot;: \&quot;ready\&quot;, \&quot;role\&quot;: \&quot;owner|viewer\&quot;, \&quot;auth\&quot;: \&quot;on|off\&quot;, \&quot;ping_interval\&quot;: 25,    \&quot;radio\&quot;: \&quot;&lt;public key&gt;|null\&quot;}. 3. Within 10 s (else 1008) send {\&quot;type\&quot;: \&quot;resume\&quot;, \&quot;cursor\&quot;: \&quot;&lt;cursor&gt;\&quot;} with the cursor of /sync or    of the last event received. The server replays the events after it as    {\&quot;type\&quot;: \&quot;event\&quot;, \&quot;event\&quot;: &lt;SyncEvent&gt;} and then sends    {\&quot;type\&quot;: \&quot;caught_up\&quot;, \&quot;cursor\&quot;: \&quot;&lt;cursor&gt;\&quot;}. Without a usable cursor it    sends {\&quot;type\&quot;: \&quot;resync_required\&quot;, \&quot;cursor\&quot;: \&quot;&lt;head&gt;\&quot;, \&quot;reason\&quot;, \&quot;radio\&quot;} first    (as in /sync): keep that cursor, re-read the resources. Nothing is lost or repeated between the    replay and the live events. A replay longer than 20 pages of /sync is    cut with 4008: catch up with /sync, then resume. 4. Live frames: event (as above; viewers do not get owner-only types, see    /sync), and for owners {\&quot;type\&quot;: \&quot;operation\&quot;, \&quot;event\&quot;:    \&quot;operation.started|operation.progress|operation.finished\&quot;, \&quot;operation\&quot;:    &lt;Operation&gt;} (&lt;OperationProgress&gt; in operation.progress: with info); the client that started an operation also gets    {\&quot;type\&quot;: \&quot;operation.result\&quot;, \&quot;operation\&quot;: &lt;OperationWithResult&gt;} (never for    sensitive kinds: read those with GET /operations/{id});    {\&quot;type\&quot;: \&quot;device_status\&quot;, \&quot;status\&quot;: {\&quot;connected\&quot;: &lt;bool&gt;}};    {\&quot;type\&quot;: \&quot;notify\&quot;, \&quot;notify\&quot;: &lt;NotifyFrame&gt;} for an incoming message that    calls for attention (R17: decided on the server from the channel&#39;s mute    and notification profile; every DM; room posts unless the room is muted    or the post is part of the backlog a room re-sends after a login). Live only: not in /sync, no cursor,    nothing replayed after a reconnect (GET /notifications?since&#x3D;). Viewers get only    what they may read; a paired device with notifications off gets none.    {\&quot;type\&quot;: \&quot;ping\&quot;} is answered {\&quot;type\&quot;: \&quot;pong\&quot;}; unexpected frames get    {\&quot;type\&quot;: \&quot;error\&quot;, \&quot;code\&quot;, \&quot;message\&quot;}. The server pings at protocol level    every 25 s and closes 1008 without a pong. Client frames are at most 4096    bytes (1009); one that keeps sending without reading is closed 1008.  Close codes: 1001 server shutting down; 1008 origin or missing pong; 1009 frame too big; 1011 internal error; 1013 busy; 4001 authentication failed or the credential was revoked (do not retry with it); 4008 lagging (the client did not keep up or stopped reading for 10 s: catch up with /sync from the last cursor and resume); 4009 the event log changed (radio swapped or restored: resync).
  ///
  /// Parameters:
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [Error] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<Error>> openEventStream({ 
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/ws';
    final _options = Options(
      method: r'GET',
      headers: <String, dynamic>{
        ...?headers,
      },
      extra: <String, dynamic>{
        'secure': <Map<String, String>>[],
        ...?extra,
      },
      validateStatus: validateStatus,
    );

    final _response = await _dio.request<Object>(
      _path,
      options: _options,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    Error? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<Error, Error>(rawData, 'Error', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<Error>(
      data: _responseData,
      headers: _response.headers,
      isRedirect: _response.isRedirect,
      requestOptions: _response.requestOptions,
      redirects: _response.redirects,
      statusCode: _response.statusCode,
      statusMessage: _response.statusMessage,
      extra: _response.extra,
    );
  }

}
