// A scripted mc-server for sync tests. Data shapes follow the OpenAPI
// schemas; every answer goes through the generated fromJson, so decoding is
// tested too.
import 'package:dio/dio.dart';
import 'package:mc_api/mc_api.dart';
import 'package:mc_app/features/sync/sync_source.dart';

/// A DioException as Dio throws it for an HTTP error answer.
DioException httpError(int status, Object? body, {String path = '/x'}) {
  final options = RequestOptions(path: path);
  return DioException.badResponse(
    statusCode: status,
    requestOptions: options,
    response: Response(requestOptions: options, statusCode: status, data: body),
  );
}

/// The v1 404 for a resource the server does not have.
DioException notFound() =>
    httpError(404, {'error': {'code': 'not_found', 'message': 'not found'}});

Map<String, dynamic> msgJson(
  String id,
  String conversation,
  String text, {
  int ts = 1000,
  bool own = false,
  String? sender = 'alice',
  Map<String, dynamic>? delivery,
}) =>
    {
      'id': id,
      'kind': id.startsWith('cm:') ? 'channel' : 'direct',
      'conversation': conversation,
      'text': text,
      'ts': ts,
      'own': own,
      'sender': id.startsWith('cm:') ? sender : null,
      'sender_prefix': null,
      'author': null,
      'can_resend': false,
      'delivery': delivery,
      'echoes': null,
      'hash_size': null,
      'hops': 1,
      'packet_hash': null,
      'path_len': 1,
      'region': null,
      'sender_ts': ts,
      'snr': null,
      'txt_type': 0,
    };

Map<String, dynamic> convJson(
  String id,
  String name, {
  int unread = 0,
  Map<String, dynamic>? last,
  String kind = 'channel',
}) =>
    {
      'id': id,
      'kind': kind,
      'name': name,
      'unread_count': unread,
      'attention_count': unread,
      'muted': false,
      'favorite': false,
      'channel': id.startsWith('c:') ? id.substring(2) : null,
      'contact': id.startsWith('d:') ? id.substring(2) : null,
      'contact_prefix': null,
      'last_message': last,
      'notify_profile': null,
      'read_ts': 0,
      'room': null,
    };

Map<String, dynamic> eventJson(String type, String kind, String id, String cursor,
        {String? conversation, Map<String, dynamic>? data}) =>
    {
      'type': type,
      'kind': kind,
      'id': id,
      'cursor': cursor,
      'conversation': conversation,
      'ts': 1,
      'data': data,
    };

Map<String, dynamic> pageJson({
  required String cursor,
  List<Map<String, dynamic>> events = const [],
  bool more = false,
  String? radio = 'aa11',
  bool resync = false,
  String? reason,
}) =>
    {
      'cursor': cursor,
      'events': events,
      'more': more,
      'radio': radio,
      'resync_required': resync,
      'resync_reason': reason,
    };

class FakeSyncSource implements SyncSource {
  /// Pages by the `since` they answer (null key: no cursor).
  final Map<String?, Map<String, dynamic>> pages = {};
  final Map<String, Map<String, dynamic>> messages = {};
  List<Map<String, dynamic>> convs = [];

  final List<String?> syncCalls = [];
  final List<List<String>> idCalls = [];
  int conversationCalls = 0;
  int latestCalls = 0;
  final Map<String, Map<String, dynamic>> contactsByKey = {};
  int contactListCalls = 0;
  final List<String> contactGets = [];

  /// Throw once on the next messagesByIds call.
  bool failNextIds = false;

  /// Conversations the server no longer has: their messages answer 404
  /// not_found (v1 error body).
  final Set<String> gone = {};

  /// Conversations whose messages answer a bare 404 (no v1 body: a proxy).
  final Set<String> bare404 = {};

  final List<String> latestIds = [];

  Map<String, dynamic> blocked = {'names': <Object>[], 'contacts': <Object>[]};
  int blocklistCalls = 0;

  @override
  Future<Blocklist> blocklist() async {
    blocklistCalls++;
    return Blocklist.fromJson(blocked);
  }

  @override
  Future<SyncPage> sync(String? since, {int limit = 500}) async {
    syncCalls.add(since);
    final p = pages[since];
    if (p == null) {
      // Nothing new: the same cursor back.
      return SyncPage.fromJson(pageJson(cursor: since ?? 'head'));
    }
    return SyncPage.fromJson(p);
  }

  @override
  Future<List<Conversation>> conversations() async {
    conversationCalls++;
    return convs.map(Conversation.fromJson).toList();
  }

  @override
  Future<List<Message>> messagesByIds(List<String> ids) async {
    idCalls.add(ids);
    if (failNextIds) {
      failNextIds = false;
      throw StateError('network');
    }
    return [
      for (final id in ids)
        if (messages[id] != null) Message.fromJson(messages[id]!),
    ];
  }

  @override
  Future<MessagePage> latestMessages(String conversationId, {int limit = 50}) async {
    latestCalls++;
    latestIds.add(conversationId);
    if (gone.contains(conversationId)) throw notFound();
    if (bare404.contains(conversationId)) throw httpError(404, '<html>Not Found</html>');
    final list = messages.values
        .where((m) => m['conversation'] == conversationId)
        .toList()
      ..sort((a, b) => (a['ts'] as int).compareTo(b['ts'] as int));
    return MessagePage.fromJson({
      'messages': list.length > limit ? list.sublist(list.length - limit) : list,
      'has_more': false,
      'has_older': false,
    });
  }

  @override
  Future<ContactList> contacts({String? after, int limit = 1000}) async {
    contactListCalls++;
    final keys = contactsByKey.keys.toList()..sort();
    final from = after == null ? keys : keys.where((k) => k.compareTo(after) > 0).toList();
    final page = from.take(limit).toList();
    return ContactList.fromJson({
      'contacts': [for (final k in page) contactsByKey[k]],
      'has_more': from.length > page.length,
    });
  }

  @override
  Future<Contact?> contact(String publicKey) async {
    contactGets.add(publicKey);
    final j = contactsByKey[publicKey];
    return j == null ? null : Contact.fromJson(j);
  }
}

/// A contact as GET /contacts returns it.
Map<String, dynamic> contactJson(String key,
        {String name = 'Node', int type = 1, int flags = 0, double? lat, double? lon, bool onDevice = true, String? path}) =>
    {
      'public_key': key,
      'name': name,
      'type': type,
      'flags': flags,
      'blocked': false,
      'ignored': false,
      'pending': false,
      'protected': false,
      'no_auto_flood': false,
      'on_device': onDevice,
      'conversation': 'd:$key',
      'first_seen': 1,
      'last_seen': 100,
      'last_advert': 90,
      'lat': lat,
      'lon': lon,
      'hash_size': 1,
      'out_path_len': path == null ? null : path.length ~/ 2,
      'path': path,
      'source': 'device',
    };
