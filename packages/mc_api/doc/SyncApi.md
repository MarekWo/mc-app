# mc_api.api.SyncApi

## Load the API package
```dart
import 'package:mc_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**getSync**](SyncApi.md#getsync) | **GET** /api/v1/sync | Events after a cursor
[**openEventStream**](SyncApi.md#openeventstream) | **GET** /api/v1/ws | Live events over a WebSocket


# **getSync**
> SyncPage getSync(since, limit)

Events after a cursor

Event types this list does not name are ignored. message.added / message.updated carry the message conversation; an incoming DM from a sender without a contact names its prefix conversation d:<12 hex> (revision 4). conversation.relinked: stored DMs changed conversation (id the contact key, or '*' for several); data.count is how many. data.moved (revision 4) lists {from, to} conversation pairs: the DMs of from moved to to (a prefix conversation into its contact once the key is known; a deleted contact into its prefix conversation, after contact.deleted). Re-read both conversations and their messages (the message ids stay); drop from when it answers 404. The read marker carries over both ways: d:<prefix> writes dm_pk_<prefix>, which d:<public key> reads too, and d:<prefix> reads the marker of a full key with that prefix. Viewers see these events too (ids only); the conversations stay owner-only.

### Example
```dart
import 'package:mc_api/api.dart';
// TODO Configure API key authorization: browserSession
//defaultApiClient.getAuthentication<ApiKeyAuth>('browserSession').apiKey = 'YOUR_API_KEY';
// uncomment below to setup prefix (e.g. Bearer) for API key, if needed
//defaultApiClient.getAuthentication<ApiKeyAuth>('browserSession').apiKeyPrefix = 'Bearer';
// TODO Configure API key authorization: deviceToken
//defaultApiClient.getAuthentication<ApiKeyAuth>('deviceToken').apiKey = 'YOUR_API_KEY';
// uncomment below to setup prefix (e.g. Bearer) for API key, if needed
//defaultApiClient.getAuthentication<ApiKeyAuth>('deviceToken').apiKeyPrefix = 'Bearer';

final api = McApi().getSyncApi();
final String since = since_example; // String | Cursor from the previous page (at most 256 characters); without it, or with one this server cannot continue: resync_required
final int limit = 56; // int | Events per page

try {
    final response = api.getSync(since, limit);
    print(response);
} on DioException catch (e) {
    print('Exception when calling SyncApi->getSync: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **since** | **String**| Cursor from the previous page (at most 256 characters); without it, or with one this server cannot continue: resync_required | [optional] 
 **limit** | **int**| Events per page | [optional] [default to 500]

### Return type

[**SyncPage**](SyncPage.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **openEventStream**
> Error openEventStream()

Live events over a WebSocket

A WebSocket (JSON text frames). Not callable as plain HTTP (400).  1. Connect to ws(s)://<server>/api/v1/ws. Past a connection limit it closes    1013 (retry later): sockets before their auth frame 8 in all and 4 per    address, 8 per address in all, and the long-lived limit of the server,    of which viewers get half. For a handshake that carries a valid X-MC-Token    (recommended for apps) or session cookie only the last one applies; the    auth frame is needed all the same. A browser page of another origin is closed 1008. 2. With auth on, send within 3 s {\"type\": \"auth\", \"token\": \"<device token>\"}    (apps) or {\"type\": \"auth\", \"csrf\": \"<CSRF value>\"} (a browser page; the    session cookie travels with the handshake). Anything else, a bad    credential or nothing in time: close 4001. With auth off nothing is    needed (an auth frame is ignored). The server answers    {\"type\": \"ready\", \"role\": \"owner|viewer\", \"auth\": \"on|off\", \"ping_interval\": 25,    \"radio\": \"<public key>|null\"}. 3. Within 10 s (else 1008) send {\"type\": \"resume\", \"cursor\": \"<cursor>\"} with the cursor of /sync or    of the last event received. The server replays the events after it as    {\"type\": \"event\", \"event\": <SyncEvent>} and then sends    {\"type\": \"caught_up\", \"cursor\": \"<cursor>\"}. Without a usable cursor it    sends {\"type\": \"resync_required\", \"cursor\": \"<head>\", \"reason\", \"radio\"} first    (as in /sync): keep that cursor, re-read the resources. Nothing is lost or repeated between the    replay and the live events. A replay longer than 20 pages of /sync is    cut with 4008: catch up with /sync, then resume.    Optional fields of resume (revision 3; features ws.notify_mode and    ws.ping_interval): \"mode\": \"all\" (the default, everything below) or    \"notify\", and, with \"notify\" only, \"ping_interval\": <integer seconds>.    As on an older server, an unknown mode gives the full stream and a    ping_interval that is not an integer, or outside notify mode, is    ignored. An older server ignores both fields and streams everything:    check the features, or that caught_up says \"mode\": \"notify\".    Revision 5 (feature ws.notify_read_markers), with \"notify\" only:    \"read_markers\": true (anything else counts as absent). 3a. Notify mode, for a background service that only shows alerts. Use a    notification cursor here, not the cursor of the app's /sync cache: the    one of the last alert or caught_up/pong of a notify socket, or the    cursor of GET /notifications. The server sends the alerts after the    cursor as {\"type\": \"notify\", \"notify\": <NotifyFrame>} (the items of GET    /notifications?since=<cursor>, same rules and device switches; each    with its cursor), then {\"type\": \"caught_up\", \"cursor\", \"mode\": \"notify\",    \"ping_interval\": <s>}. Live: one notify frame per alert, sent once the    message is stored (each with its cursor), and nothing else unasked: no    event, operation, operation.result, device_status or observer_status    frames. A ping is    answered {\"type\": \"pong\", \"cursor\": <cursor>}: the position the alerts    have been sent up to, so a quiet socket keeps a fresh resume point.    Resuming from the newest cursor received gives every alert exactly once    (an alert read meanwhile elsewhere is not sent; de-duplicating by    (radio, message) costs nothing). Without a usable cursor:    resync_required (as above, no alerts replayed) and caught_up; continue    from that cursor. Far behind (more than about 20000 events to scan): the    alerts of the first 20000 or so, then {\"type\": \"progress\", \"cursor\"} (how    far they were sent) and close 4008: resume from that cursor (or page    GET /notifications from it). Rules of the alerts are those of GET    /notifications: a room's re-sent backlog counts as old when it was more    than 15 minutes old on arrival (live frames of the full stream use the    room login time). ping_interval is honoured for paired devices (device    tokens) only, others get 25; it is clamped    to 25..300 s and takes effect after the next server ping; the server    then closes 1008 when a ping stays unanswered for that long, so a dead    peer is noticed within twice it. Behind a proxy with an idle timeout    (nginx's default is 60 s) keep your own ping frames shorter than that    timeout. A new notify socket of the same paired device closes the older    one with 4010.    Revision 5 (feature ws.notify_settings): caught_up also carries    \"notify_settings\": {\"enabled\": <bool>, \"sound\": <bool>}, the switches the    alerts follow (a paired device's own, PATCH /notifications/settings;    other clients always true). With enabled false no alert is sent, and    the ones of that time are not sent later either: the cursor moves on.    While connected, a change sends {\"type\": \"notify_settings\",    \"notify_settings\": {\"enabled\", \"sound\"}} (the state when sent).    Revision 5 (feature ws.notify_read_markers), when the resume asked for    read_markers: caught_up says \"read_markers\": true, and each read marker    that moves comes as {\"type\": \"read\", \"conversation\": \"<id>\", \"ts\":    <unix seconds>, \"cursor\": \"<cursor>\"}: the missed ones on resume, then    live, in log order with the alerts, each with its cursor (a notification    cursor, as an alert's). Read markers are the server's, one per    conversation for all clients: one moved by any client (the web page, the    app) is sent. Clear the alerts of that conversation whose ts is at or    before it. A viewer gets those of conversations it may read only:    channels, and DMs with chat contacts and shared rooms (not prefix    conversations). Keep the highest ts per conversation: the same or a    lower one can come again (a marker set twice, or the one kept under    the sender's key prefix of a DM). 4. Live frames: event (as above; viewers do not get owner-only types, see    /sync), and for owners {\"type\": \"operation\", \"event\":    \"operation.started|operation.progress|operation.finished\", \"operation\":    <Operation>} (<OperationProgress> in operation.progress: with info); the client that started an operation also gets    {\"type\": \"operation.result\", \"operation\": <OperationWithResult>} (never for    sensitive kinds: read those with GET /operations/{id});    {\"type\": \"device_status\", \"status\": {\"connected\": <bool>}};    revision 10 (feature ws.observer_status), owners only: {\"type\":    \"observer_status\", \"status\": <ObserverLive> plus \"brokers\": [{\"id\",    \"connected\", \"last_error\"}]} when the MQTT observer's state changes    (not for the packet counters alone; at most every 2 s). Live only, no    replay: read GET /observer when its screen opens and after a reconnect;    brokers not in the frame are not running (disabled or the observer off);    {\"type\": \"notify\", \"notify\": <NotifyFrame>} for an incoming message that    calls for attention (R17: decided on the server from the channel's mute    and notification profile; every DM; room posts unless the room is muted    or the post is part of the backlog a room re-sends after a login). Live only: not in /sync, no cursor,    nothing replayed after a reconnect (GET /notifications?since=). Viewers get only    what they may read; a paired device with notifications off gets none.    {\"type\": \"ping\"} is answered {\"type\": \"pong\"}; unexpected frames get    {\"type\": \"error\", \"code\", \"message\"}. The server pings at protocol level    every 25 s and closes 1008 without a pong. Client frames are at most 4096    bytes (1009); one that keeps sending without reading is closed 1008.  Close codes: 1001 server shutting down; 1008 origin or missing pong; 1009 frame too big; 1011 internal error; 1013 busy; 4001 authentication failed or the credential was revoked (do not retry with it); 4008 lagging (the client did not keep up or stopped reading for 10 s: catch up with /sync from the last cursor and resume); 4009 the event log changed (radio swapped or restored: resync); 4010 replaced by a newer notify-mode socket of the same paired device (do not reconnect this one).

### Example
```dart
import 'package:mc_api/api.dart';

final api = McApi().getSyncApi();

try {
    final response = api.openEventStream();
    print(response);
} on DioException catch (e) {
    print('Exception when calling SyncApi->openEventStream: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**Error**](Error.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

