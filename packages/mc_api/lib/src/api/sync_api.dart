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
  /// Event types this list does not name are ignored. message.added / message.updated carry the message conversation; an incoming DM from a sender without a contact names its prefix conversation d:&lt;12 hex&gt; (revision 4). conversation.relinked: stored DMs changed conversation (id the contact key, or &#39;*&#39; for several); data.count is how many. data.moved (revision 4) lists {from, to} conversation pairs: the DMs of from moved to to (a prefix conversation into its contact once the key is known; a deleted contact into its prefix conversation, after contact.deleted). Re-read both conversations and their messages (the message ids stay); drop from when it answers 404. The read marker carries over both ways: d:&lt;prefix&gt; writes dm_pk_&lt;prefix&gt;, which d:&lt;public key&gt; reads too, and d:&lt;prefix&gt; reads the marker of a full key with that prefix. Viewers see these events too (ids only); the conversations stay owner-only.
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
  /// A WebSocket (JSON text frames). Not callable as plain HTTP (400).  1. Connect to ws(s)://&lt;server&gt;/api/v1/ws. Past a connection limit it closes    1013 (retry later): sockets before their auth frame 8 in all and 4 per    address, 8 per address in all, and the long-lived limit of the server,    of which viewers get half. For a handshake that carries a valid X-MC-Token    (recommended for apps) or session cookie only the last one applies; the    auth frame is needed all the same. A browser page of another origin is closed 1008. 2. With auth on, send within 3 s {\&quot;type\&quot;: \&quot;auth\&quot;, \&quot;token\&quot;: \&quot;&lt;device token&gt;\&quot;}    (apps) or {\&quot;type\&quot;: \&quot;auth\&quot;, \&quot;csrf\&quot;: \&quot;&lt;CSRF value&gt;\&quot;} (a browser page; the    session cookie travels with the handshake). Anything else, a bad    credential or nothing in time: close 4001. With auth off nothing is    needed (an auth frame is ignored). The server answers    {\&quot;type\&quot;: \&quot;ready\&quot;, \&quot;role\&quot;: \&quot;owner|viewer\&quot;, \&quot;auth\&quot;: \&quot;on|off\&quot;, \&quot;ping_interval\&quot;: 25,    \&quot;radio\&quot;: \&quot;&lt;public key&gt;|null\&quot;}. 3. Within 10 s (else 1008) send {\&quot;type\&quot;: \&quot;resume\&quot;, \&quot;cursor\&quot;: \&quot;&lt;cursor&gt;\&quot;} with the cursor of /sync or    of the last event received. The server replays the events after it as    {\&quot;type\&quot;: \&quot;event\&quot;, \&quot;event\&quot;: &lt;SyncEvent&gt;} and then sends    {\&quot;type\&quot;: \&quot;caught_up\&quot;, \&quot;cursor\&quot;: \&quot;&lt;cursor&gt;\&quot;}. Without a usable cursor it    sends {\&quot;type\&quot;: \&quot;resync_required\&quot;, \&quot;cursor\&quot;: \&quot;&lt;head&gt;\&quot;, \&quot;reason\&quot;, \&quot;radio\&quot;} first    (as in /sync): keep that cursor, re-read the resources. Nothing is lost or repeated between the    replay and the live events. A replay longer than 20 pages of /sync is    cut with 4008: catch up with /sync, then resume.    Optional fields of resume (revision 3; features ws.notify_mode and    ws.ping_interval): \&quot;mode\&quot;: \&quot;all\&quot; (the default, everything below) or    \&quot;notify\&quot;, and, with \&quot;notify\&quot; only, \&quot;ping_interval\&quot;: &lt;integer seconds&gt;.    As on an older server, an unknown mode gives the full stream and a    ping_interval that is not an integer, or outside notify mode, is    ignored. An older server ignores both fields and streams everything:    check the features, or that caught_up says \&quot;mode\&quot;: \&quot;notify\&quot;.    Revision 5 (feature ws.notify_read_markers), with \&quot;notify\&quot; only:    \&quot;read_markers\&quot;: true (anything else counts as absent). 3a. Notify mode, for a background service that only shows alerts. Use a    notification cursor here, not the cursor of the app&#39;s /sync cache: the    one of the last alert or caught_up/pong of a notify socket, or the    cursor of GET /notifications. The server sends the alerts after the    cursor as {\&quot;type\&quot;: \&quot;notify\&quot;, \&quot;notify\&quot;: &lt;NotifyFrame&gt;} (the items of GET    /notifications?since&#x3D;&lt;cursor&gt;, same rules and device switches; each    with its cursor), then {\&quot;type\&quot;: \&quot;caught_up\&quot;, \&quot;cursor\&quot;, \&quot;mode\&quot;: \&quot;notify\&quot;,    \&quot;ping_interval\&quot;: &lt;s&gt;}. Live: one notify frame per alert, sent once the    message is stored (each with its cursor), and nothing else unasked: no    event, operation, operation.result, device_status or observer_status    frames. A ping is    answered {\&quot;type\&quot;: \&quot;pong\&quot;, \&quot;cursor\&quot;: &lt;cursor&gt;}: the position the alerts    have been sent up to, so a quiet socket keeps a fresh resume point.    Resuming from the newest cursor received gives every alert exactly once    (an alert read meanwhile elsewhere is not sent; de-duplicating by    (radio, message) costs nothing). Without a usable cursor:    resync_required (as above, no alerts replayed) and caught_up; continue    from that cursor. Far behind (more than about 20000 events to scan): the    alerts of the first 20000 or so, then {\&quot;type\&quot;: \&quot;progress\&quot;, \&quot;cursor\&quot;} (how    far they were sent) and close 4008: resume from that cursor (or page    GET /notifications from it). Rules of the alerts are those of GET    /notifications: a room&#39;s re-sent backlog counts as old when it was more    than 15 minutes old on arrival (live frames of the full stream use the    room login time). ping_interval is honoured for paired devices (device    tokens) only, others get 25; it is clamped    to 25..300 s and takes effect after the next server ping; the server    then closes 1008 when a ping stays unanswered for that long, so a dead    peer is noticed within twice it. Behind a proxy with an idle timeout    (nginx&#39;s default is 60 s) keep your own ping frames shorter than that    timeout. A new notify socket of the same paired device closes the older    one with 4010.    Revision 5 (feature ws.notify_settings): caught_up also carries    \&quot;notify_settings\&quot;: {\&quot;enabled\&quot;: &lt;bool&gt;, \&quot;sound\&quot;: &lt;bool&gt;}, the switches the    alerts follow (a paired device&#39;s own, PATCH /notifications/settings;    other clients always true). With enabled false no alert is sent, and    the ones of that time are not sent later either: the cursor moves on.    While connected, a change sends {\&quot;type\&quot;: \&quot;notify_settings\&quot;,    \&quot;notify_settings\&quot;: {\&quot;enabled\&quot;, \&quot;sound\&quot;}} (the state when sent).    Revision 5 (feature ws.notify_read_markers), when the resume asked for    read_markers: caught_up says \&quot;read_markers\&quot;: true, and each read marker    that moves comes as {\&quot;type\&quot;: \&quot;read\&quot;, \&quot;conversation\&quot;: \&quot;&lt;id&gt;\&quot;, \&quot;ts\&quot;:    &lt;unix seconds&gt;, \&quot;cursor\&quot;: \&quot;&lt;cursor&gt;\&quot;}: the missed ones on resume, then    live, in log order with the alerts, each with its cursor (a notification    cursor, as an alert&#39;s). Read markers are the server&#39;s, one per    conversation for all clients: one moved by any client (the web page, the    app) is sent. Clear the alerts of that conversation whose ts is at or    before it. A viewer gets those of conversations it may read only:    channels, and DMs with chat contacts and shared rooms (not prefix    conversations). Keep the highest ts per conversation: the same or a    lower one can come again (a marker set twice, or the one kept under    the sender&#39;s key prefix of a DM). 4. Live frames: event (as above; viewers do not get owner-only types, see    /sync), and for owners {\&quot;type\&quot;: \&quot;operation\&quot;, \&quot;event\&quot;:    \&quot;operation.started|operation.progress|operation.finished\&quot;, \&quot;operation\&quot;:    &lt;Operation&gt;} (&lt;OperationProgress&gt; in operation.progress: with info); the client that started an operation also gets    {\&quot;type\&quot;: \&quot;operation.result\&quot;, \&quot;operation\&quot;: &lt;OperationWithResult&gt;} (never for    sensitive kinds: read those with GET /operations/{id});    {\&quot;type\&quot;: \&quot;device_status\&quot;, \&quot;status\&quot;: {\&quot;connected\&quot;: &lt;bool&gt;}};    revision 10 (feature ws.observer_status), owners only: {\&quot;type\&quot;:    \&quot;observer_status\&quot;, \&quot;status\&quot;: &lt;ObserverLive&gt; plus \&quot;brokers\&quot;: [{\&quot;id\&quot;,    \&quot;connected\&quot;, \&quot;last_error\&quot;}]} when the MQTT observer&#39;s state changes    (not for the packet counters alone; at most every 2 s). Live only, no    replay: read GET /observer when its screen opens and after a reconnect;    brokers not in the frame are not running (disabled or the observer off);    {\&quot;type\&quot;: \&quot;notify\&quot;, \&quot;notify\&quot;: &lt;NotifyFrame&gt;} for an incoming message that    calls for attention (R17: decided on the server from the channel&#39;s mute    and notification profile; every DM; room posts unless the room is muted    or the post is part of the backlog a room re-sends after a login). Live only: not in /sync, no cursor,    nothing replayed after a reconnect (GET /notifications?since&#x3D;). Viewers get only    what they may read; a paired device with notifications off gets none.    {\&quot;type\&quot;: \&quot;ping\&quot;} is answered {\&quot;type\&quot;: \&quot;pong\&quot;}; unexpected frames get    {\&quot;type\&quot;: \&quot;error\&quot;, \&quot;code\&quot;, \&quot;message\&quot;}. The server pings at protocol level    every 25 s and closes 1008 without a pong. Client frames are at most 4096    bytes (1009); one that keeps sending without reading is closed 1008.  Close codes: 1001 server shutting down; 1008 origin or missing pong; 1009 frame too big; 1011 internal error; 1013 busy; 4001 authentication failed or the credential was revoked (do not retry with it); 4008 lagging (the client did not keep up or stopped reading for 10 s: catch up with /sync from the last cursor and resume); 4009 the event log changed (radio swapped or restored: resync); 4010 replaced by a newer notify-mode socket of the same paired device (do not reconnect this one).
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
