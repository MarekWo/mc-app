// MeshBackend for a radio the app talks to directly. It reads the radio's
// database and asks the engine in the service isolate; it never opens the
// radio itself. See docs/direct-mode-design.md.
import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart' show BooleanExpressionOperators;
import 'package:mc_protocol/mc_protocol.dart' show LinkTrouble, maxTextBytes;
import 'package:uuid/uuid.dart';

import '../../core/backend/mesh_backend.dart';
import '../../core/log.dart';
import 'db/radio_db.dart';
import 'engine/engine_port.dart';
import 'engine/radio_engine.dart';
import 'link_trouble.dart';
import 'unsupported_backend.dart';

class DirectBackend extends UnsupportedBackend {
  DirectBackend({
    required this.publicKey,
    required this.db,
    required EnginePort port,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now {
    _engine = EngineClient(port, publicKey, onLink: _onLink, onChanged: db.changedElsewhere);
  }

  final String publicKey;
  final RadioDb db;
  final DateTime Function() _clock;
  late final EngineClient _engine;
  final _log = Log('direct');

  late BackendStatus _current = BackendStatus(link: LinkState.offline, radio: publicKey);
  final _status = StreamController<BackendStatus>.broadcast();
  final _timers = <Timer>{};
  bool _disposed = false;

  // ------------------------------------------------------------ link

  void _onLink(EngineLink? link, LinkTrouble? trouble) {
    final before = _current.link;
    _emit(BackendStatus(
      link: switch (link) {
        null || EngineLink.wrongRadio => LinkState.offline,
        EngineLink.connecting => LinkState.connecting,
        EngineLink.syncing || EngineLink.live => LinkState.live,
      },
      syncing: link == EngineLink.syncing,
      lastSyncError: link == EngineLink.wrongRadio ? wrongRadioCode : trouble?.code,
      radio: publicKey,
    ));
    // An engine that has just come may have missed the kick of a send.
    if (link != null && before == LinkState.offline) _engine.kick();
  }

  /// No service runs, so no engine either.
  void engineGone() => _onLink(null, null);

  /// The UI is back in the foreground: notices sent meanwhile may be lost.
  void attach() {
    db.changedElsewhere();
    _engine.attach();
  }

  void _emit(BackendStatus s) {
    _current = s;
    if (!_disposed) _status.add(s);
  }

  @override
  Stream<BackendStatus> watchStatus() => Stream.multi((c) {
        // Listening first: with `yield` a change in between would be lost.
        final sub = _status.stream.listen(c.add, onDone: c.close);
        c.onCancel = sub.cancel;
        c.add(_current);
      });

  @override
  Future<void> start() async {
    for (final r in await db.outboxIn(OutboxState.waiting)) {
      _stallLater(r.clientId, r.createdAt);
    }
    attach();
  }

  @override
  Future<void> refresh() async {
    try {
      await _engine.call(EngineCall.refresh);
    } on ActionFailed catch (e) {
      _log.i('refresh_failed', {'reason': e.code});
      // Why there is no link says more than that there is none.
      final known = _current.lastSyncError?.startsWith('link_') ?? false;
      if (!_disposed && !known) _emit(_current.copyWith(lastSyncError: e.code));
    }
  }

  // ------------------------------------------------------------ what it can do

  static const _capabilities = Capabilities({});

  /// The same for every radio, so screens need not wait for the backend.
  static const capabilitiesOfRadio = _capabilities;

  /// Stage D1: reading and simple sending, which every connection has.
  @override
  Capabilities get capabilities => _capabilities;
  @override
  Future<Capabilities> loadCapabilities() async => _capabilities;

  /// The radio is the user's own.
  @override
  Future<DeviceRole> role() async => DeviceRole.owner;
  @override
  Future<WebUiSupport> webUiSupport() async => WebUiSupport.none;
  @override
  Future<List<RoomInfo>> rooms() async => const [];
  @override
  Future<List<PendingContact>> pendingContacts() async => const [];

  // ------------------------------------------------------------ reading

  @override
  Stream<List<ConversationSummary>> watchConversations() => db.watchConversationInfos().map((rows) => [
        for (final r in rows)
          ConversationSummary(
            id: r.id,
            kind: r.id.startsWith('c:')
                ? ConversationKind.channel
                : r.contactType == NodeType.room.code
                    ? ConversationKind.room
                    : ConversationKind.direct,
            name: r.name,
            unreadCount: r.unread,
            attentionCount: r.muted ? 0 : r.unread,
            muted: r.muted,
            favorite: r.favourite,
            lastText: r.lastText,
            lastSender: r.lastSender,
            lastTs: r.lastTs,
            readTs: r.readTs,
            notifyProfile: r.notifyProfile,
          ),
      ]);

  @override
  Stream<List<ChatMessage>> watchMessages(String conversationId) =>
      db.watchMessageRows(conversationId).map((rows) => rows.map(_message).toList());

  static ChatMessage _message(RadioMessageRow r) => ChatMessage(
        id: '${r.conversation.startsWith('c:') ? 'cm' : 'dm'}:${r.n}',
        conversationId: r.conversation,
        text: r.body,
        ts: r.ts,
        own: r.own,
        sender: r.sender,
        deliveryStatus: r.deliveryStatus,
        hops: r.own ? null : r.hops,
        snr: r.snr,
        hashSize: r.hashSize,
        region: r.region,
        packetHash: r.packetHash,
        txtType: r.txtType,
        deliveryAttempt: r.deliveryAttempt,
        deliveryMaxAttempts: r.deliveryMaxAttempts,
        deliveryPath: r.deliveryPath,
        deliveryHashSize: r.deliveryHashSize,
        rssi: r.rssi,
      );

  /// What is stored; the copies heard come with [Cap.messageDetails] (D3).
  @override
  Future<MessageDetails> messageDetails(String messageId) async {
    final r = await _rowOf(messageId);
    if (r == null) throw const ActionFailed('not_found');
    return MessageDetails(message: _message(r), echoes: const [], senderTs: r.senderTs);
  }

  /// Everything is on the phone already.
  @override
  Future<void> loadConversation(String conversationId) async {}
  @override
  Future<bool> loadOlder(String conversationId) async => false;
  @override
  Future<bool> loadUntil(String conversationId, String messageId, {int maxMessages = 3000}) async =>
      await _rowOf(messageId) != null;

  Future<RadioMessageRow?> _rowOf(String messageId) async {
    final n = int.tryParse(messageId.substring(messageId.indexOf(':') + 1));
    return n == null ? null : db.message(n);
  }

  @override
  Future<void> markRead(String conversationId, String messageId) async {
    final r = await _rowOf(messageId);
    if (r != null && r.conversation == conversationId) await db.markReadUpTo(conversationId, r.ts, n: r.n);
  }

  @override
  Future<void> markReadAt(String conversationId, int ts) => db.markReadUpTo(conversationId, ts);

  // ------------------------------------------------------------ sending

  @override
  Stream<List<OutgoingMessage>> watchOutgoing(String conversationId) =>
      db.watchOutbox(conversationId).map((rows) => [
            for (final r in rows)
              OutgoingMessage(
                clientId: r.clientId,
                conversationId: r.conversation,
                text: r.body,
                createdAt: r.createdAt,
                state: switch (r.state) {
                  OutboxState.waiting || OutboxState.taken => OutgoingState.sending,
                  OutboxState.stalled => OutgoingState.stalled,
                  OutboxState.unknown => OutgoingState.unknown,
                  _ => OutgoingState.failed,
                },
                error: r.error,
              ),
          ]);

  @override
  Future<void> send(String conversationId, String text) async {
    final id = const Uuid().v4(), now = _clock().millisecondsSinceEpoch;
    await db.into(db.radioOutbox).insert(RadioOutboxCompanion.insert(
        clientId: id, conversation: conversationId, body: text, createdAt: now, state: OutboxState.waiting));
    _engine.kick();
    _stallLater(id, now);
  }

  /// With no service nobody else would stop the waiting.
  void _stallLater(String clientId, int createdAt) {
    final wait = DateTime.fromMillisecondsSinceEpoch(createdAt).add(outboxStaleAfter).difference(_clock());
    late final Timer t;
    t = Timer(wait.isNegative ? Duration.zero : wait, () async {
      _timers.remove(t);
      if (_disposed) return;
      // Tried again meanwhile: a younger row has its own timer.
      final due = _clock().subtract(outboxStaleAfter).millisecondsSinceEpoch;
      for (final r in await db.outboxIn(OutboxState.waiting)) {
        if (r.clientId == clientId && r.createdAt <= due) {
          await db.moveOutbox(clientId, from: {OutboxState.waiting}, to: OutboxState.stalled, error: 'radio_offline');
        }
      }
    });
    _timers.add(t);
  }

  @override
  Future<void> retryOutgoing(String clientId) async {
    final now = _clock().millisecondsSinceEpoch;
    if (await db.moveOutbox(clientId,
        from: {OutboxState.stalled, OutboxState.failed, OutboxState.unknown}, to: OutboxState.waiting, createdAt: now)) {
      _engine.kick();
      _stallLater(clientId, now);
    }
  }

  @override
  Future<void> discardOutgoing(String clientId) =>
      (db.delete(db.radioOutbox)..where((t) => t.clientId.equals(clientId) & t.state.equals(OutboxState.taken).not()))
          .go();

  @override
  Future<String?> draft(String conversationId) => db.draft(conversationId);
  @override
  Future<void> saveDraft(String conversationId, String text) => db.setDraft(conversationId, text);
  @override
  Stream<Map<String, String>> watchDrafts() => db.watchDrafts();

  /// The firmware's 160 bytes. In a channel the radio's name and ": " count;
  /// a direct message leaves 2 bytes, which repeats after the third need.
  @override
  Future<SendLimits?> sendLimits() async {
    final name = (await _self())?['name'];
    return SendLimits(
        channelMax: name is String ? maxTextBytes - utf8.encode(name).length - 2 : null, dmMax: maxTextBytes - 2);
  }

  Future<Map<String, Object?>?> _self() async {
    final raw = await db.getMeta('self');
    return raw == null ? null : (jsonDecode(raw) as Map).cast<String, Object?>();
  }

  @override
  Future<OwnRadio?> ownRadio() async {
    final s = await _self();
    return OwnRadio(
        publicKey: publicKey, name: s?['name'] as String?, lat: s?['lat'] as double?, lon: s?['lon'] as double?);
  }

  // ------------------------------------------------------------ contacts

  @override
  Stream<List<Contact>> watchContacts() => db.watchContactRows().map((l) => l.map(_contact).toList());
  @override
  Stream<Contact?> watchContact(String publicKey) =>
      db.watchContactRow(publicKey).map((r) => r == null ? null : _contact(r));
  @override
  Future<void> refreshContacts() => refresh();

  static Contact _contact(RadioContactRow r) => Contact(
        publicKey: r.publicKey,
        name: r.name,
        type: NodeType.of(r.type),
        flags: r.flags,
        lastSeen: r.lastSeen,
        lastAdvert: r.lastAdvert,
        firstSeen: r.firstSeen,
        lat: r.lat,
        lon: r.lon,
        path: r.path,
        outPathLen: r.hops,
        hashSize: r.hashSize,
        onDevice: r.onDevice,
        blocked: r.blocked,
        ignored: r.ignored,
        protected: r.isProtected,
        noAutoFlood: r.noAutoFlood,
        conversationId: 'd:${r.publicKey}',
      );

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    for (final t in _timers) {
      t.cancel();
    }
    await _engine.dispose();
    // Not awaited: a paused listener (Riverpod) would keep it from ending.
    unawaited(_status.close());
    await db.close().timeout(const Duration(seconds: 2), onTimeout: () {});
  }
}
