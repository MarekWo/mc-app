// MeshBackend for a radio the app talks to directly. It reads the radio's
// database and asks the engine in the service isolate; it never opens the
// radio itself. See docs/direct-mode-design.md.
import 'dart:async';
import 'dart:convert';
import 'dart:math' show Random, max, min;

import 'package:drift/drift.dart' show BooleanExpressionOperators, Value;
import 'package:mc_protocol/mc_protocol.dart'
    show
        AdvertInfo,
        AutoAddBit,
        LinkTrouble,
        MeshPacket,
        NodeRole,
        PayloadType,
        channelPacketLength,
        consoleProtocol,
        fromHex,
        isValidRegionName,
        maxLoggedPacket,
        maxTextBytes,
        regionKey;
import 'package:uuid/uuid.dart';

import '../../core/backend/cli_rules.dart';
import '../../core/backend/bulk_push.dart';
import '../../core/backend/mesh_backend.dart';
import '../../core/log.dart';
import '../notifications/notify_rules.dart';
import 'contact_cleanup.dart';
import 'db/radio_db.dart';
import 'device_secrets.dart';
import 'engine/dm_retry.dart';
import 'engine/engine_port.dart';
import 'engine/radio_engine.dart';
import 'link_trouble.dart';
import 'observer/observer_config.dart';
import 'radio_search.dart';
import 'settings_library.dart';
import 'unsupported_backend.dart';

class DirectBackend extends UnsupportedBackend {
  DirectBackend({
    required this.publicKey,
    required this.db,
    required EnginePort port,
    required this.secrets,
    required this.library,
    this.onQuiet,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now {
    _engine = EngineClient(port, publicKey, onLink: _onLink, onChanged: db.changedElsewhere, onPacket: _onPacket);
    // The chats list shows what a profile lets through.
    _librarySub = library.changes.listen((_) {
      db.changedElsewhere(const ['channels']);
      _regionsNow();
      _brokersChanged();
    });
  }

  final String publicKey;
  final RadioDb db;
  final DeviceSecretStore secrets;

  /// Analyzers and notification profiles of the phone.
  final SettingsLibrary library;
  late final StreamSubscription<void> _librarySub;

  /// A conversation has nothing to tell any more (read, muted, gone): its
  /// notification goes.
  final void Function(String conversation)? onQuiet;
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
    if (link != null && before == LinkState.offline) {
      _engine.kick();
      if (_packetLease != null) _leasePackets();
    }
  }

  /// No service runs, so no engine either.
  void engineGone() {
    _engine.gone();
    _onLink(null, null);
  }

  /// A service runs again and answers, also when it has no engine yet.
  void engineComing() {
    _engine.back();
    attach();
  }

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
    _regionsNow();
    _brokersChanged(); // it may have changed while this was not there
  }

  /// One after the other, and waited for before the database is closed.
  Future<void> _regionWork = Future.value();
  void _regionsNow() => _regionWork = _regionWork.then((_) => _takeRegions());

  /// Regions copied from a server join the radio's list. None is taken away:
  /// channels and messages may name it.
  Future<void> _takeRegions() async {
    if (_disposed) return;
    try {
      final names = (await library.load()).regions;
      if (names.isEmpty) return;
      final known = {for (final r in await db.regionRows()) r.name};
      for (final n in names) {
        if (!known.contains(n) && isValidRegionName(n)) await db.addRegion(n);
      }
    } catch (e) {
      if (!_disposed) _log.i('regions_not_taken', {'err': e.runtimeType});
    }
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

  static const _capabilities = Capabilities({
    Cap.messageDetails,
    Cap.dmEchoes,
    Cap.blocking,
    Cap.contactActions,
    Cap.contactsCleanup,
    Cap.paths,
    Cap.savedPaths,
    Cap.pendingContacts,
    Cap.autoAdd,
    Cap.channelActions,
    Cap.cancelDmRetry,
    Cap.dmRetrySettings,
    Cap.notifySettings,
    Cap.contactMute,
    Cap.radioSettings,
    Cap.bluetoothPin,
    Cap.radioConsole,
    Cap.radioIdentity,
    Cap.packetLog,
    Cap.regions,
    Cap.resend,
    Cap.echoState,
    Cap.channelResend,
    Cap.search,
    Cap.notifyProfiles,
    Cap.anyNotifyProfile,
    Cap.analyzers,
    Cap.analyzersWrite,
    Cap.observer,
    Cap.probes,
    Cap.telemetry,
    Cap.rooms,
    Cap.repeaters,
    Cap.repeaterNeighbours,
    Cap.repeaterConsole,
    Cap.repeaterOwnerInfo,
    Cap.repeaterClockAnonymous,
    Cap.repeaterAdmin,
    Cap.repeaterRegionsAnonymous,
  });

  /// The same for every radio, so screens need not wait for the backend.
  static const capabilitiesOfRadio = _capabilities;

  /// Reading and sending are not listed: every connection has them.
  @override
  Capabilities get capabilities => _capabilities;
  @override
  Future<Capabilities> loadCapabilities() async => _capabilities;

  /// The radio is the user's own.
  @override
  Future<DeviceRole> role() async => DeviceRole.owner;
  @override
  Future<WebUiSupport> webUiSupport() async => WebUiSupport.none;

  // ------------------------------------------------------------ reading

  @override
  // The mapping of drift, not Stream.asyncMap: that one does not pass a pause on.
  Stream<List<ConversationSummary>> watchConversations() => db.conversationInfos().asyncMap((r) async {
        final profiles = await _profilesOf(r);
        return ConversationSummary(
          id: r.id,
          kind: r.id.startsWith('c:')
              ? ConversationKind.channel
              : r.contactType == NodeType.room.code
                  ? ConversationKind.room
                  : ConversationKind.direct,
          name: r.name,
          unreadCount: r.unread,
          attentionCount: await _attention(r, profiles),
          muted: r.muted,
          favorite: r.favourite,
          lastText: r.lastText,
          lastSender: r.lastSender,
          lastTs: r.lastTs,
          readTs: r.readTs,
          // One deleted while another radio was open: every message.
          notifyProfile: r.notifyProfile == anyNotifyProfile || profiles.isNotEmpty ? r.notifyProfile : null,
        );
      }).watch();

  /// Empty: none, gone or unreadable, so every message counts.
  Future<List<NotifyProfile>> _profilesOf(ConversationInfo r) async {
    final id = r.notifyProfile;
    if (id == null) return const [];
    try {
      return await library.profilesFor(id);
    } catch (e) {
      _log.i('library_unread', {'err': e.runtimeType});
      return const [];
    }
  }

  /// Unread messages that ask for attention.
  Future<int> _attention(ConversationInfo r, List<NotifyProfile> profiles) async {
    if (r.muted) return 0;
    if (profiles.isEmpty || r.unread == 0 || _disposed) return r.unread;
    final own = (await _self())?['name'] as String? ?? '';
    return (await db.unreadTexts(r.id))
        .where((m) => anyProfileMatches(profiles, sender: m.sender ?? '', text: m.body, ownName: own))
        .length;
  }

  /// Messages of a chat read at first, and added each time the user goes further
  /// back. All unread ones are among them, up to [_mostUnread].
  static const messagePage = 300, _mostUnread = 3000;

  /// How many of the newest are read now, by conversation.
  final _windows = <String, int>{};
  final _grown = StreamController<String>.broadcast(sync: true);

  void _grow(String conversationId, int to) {
    if (to <= (_windows[conversationId] ?? 0) || _disposed) return;
    _windows[conversationId] = to;
    _grown.add(conversationId);
  }

  @override
  Stream<List<ChatMessage>> watchMessages(String conversationId) => Stream.multi((c) {
        StreamSubscription<void>? rows;
        void open() {
          final before = rows;
          rows = db
              .watchMessageRows(conversationId, limit: _windows[conversationId]!)
              .map((rows) => [for (final (r, heard) in rows) _message(r, heard)])
              .listen(c.add, onError: c.addError, onDone: c.close);
          if (c.isPaused) rows!.pause();
          unawaited(before?.cancel());
        }

        final grown = _grown.stream.where((id) => id == conversationId).listen((_) => open());
        c
          ..onPause = (() => rows?.pause())
          ..onResume = (() => rows?.resume())
          ..onCancel = () async {
            await grown.cancel();
            await rows?.cancel();
          };
        unawaited(db.unreadCount(conversationId).then((unread) {
          if (!c.hasListener) return;
          final want = max(messagePage, min(unread + 50, _mostUnread));
          // Growing opens it, unless it is large enough already.
          (_windows[conversationId] ?? 0) < want ? _grow(conversationId, want) : open();
        }).catchError((Object e, StackTrace st) {
          if (c.hasListener) c.addError(e, st);
        }));
      });

  /// [heard]: copies of it. A direct message says so only when there are any,
  /// as most come with none (it is not known then, not zero).
  static ChatMessage _message(RadioMessageRow r, int heard) => ChatMessage(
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
        echoes: r.conversation.startsWith('c:') || heard > 0 ? heard : null,
        txtType: r.txtType,
        deliveryAttempt: r.deliveryAttempt,
        deliveryMaxAttempts: r.deliveryMaxAttempts,
        deliveryPath: r.deliveryPath,
        deliveryHashSize: r.deliveryHashSize,
        rssi: r.rssi,
        canResend: canSendAgain(r),
        echoState: r.echoState,
        autoResent: r.autoResent,
      );

  @override
  Future<MessageDetails> messageDetails(String messageId) async {
    final r = await _rowOf(messageId);
    if (r == null) throw const ActionFailed('not_known');
    final heard = await _copies(r.n);
    return MessageDetails(
      message: _message(r, heard.length),
      echoes: heard,
      senderTs: r.senderTs,
      noCopies: heard.isEmpty && r.conversation.startsWith('c:') ? await _whyNoCopies(r) : null,
    );
  }

  @override
  Future<List<EchoInfo>> echoes(String messageId) async {
    final r = await _rowOf(messageId);
    return r == null ? const [] : _copies(r.n);
  }

  Future<List<EchoInfo>> _copies(int message) async => [
        for (final c in await db.copyRows(message))
          EchoInfo(
              path: c.path, hashSize: c.hashSize, hops: c.path.length ~/ 2 ~/ c.hashSize, snr: c.snr, rssi: c.rssi, ts: c.heardAt),
      ];

  /// A message from someone else was heard at least once, so without a copy
  /// the report is missing. An own one may really have been heard by nobody:
  /// its echo state says whether that is known.
  Future<NoCopies?> _whyNoCopies(RadioMessageRow r) async {
    final text = utf8.encode('${r.sender ?? ''}: ${r.body}').length;
    final path = r.own ? ((await _self())?['hashSize'] as int? ?? 1) : (r.hops ?? 0) * (r.hashSize ?? 1);
    final raw = r.own ? r.rawPacket : null;
    final length = raw == null ? channelPacketLength(text, pathBytes: path) : raw.length + path;
    if (length > maxLoggedPacket) return NoCopies.tooLong;
    final known = r.echoState != null && r.echoState != EchoState.unknown;
    return r.own && known ? null : NoCopies.missed;
  }

  @override
  Future<void> loadConversation(String conversationId) async {}
  @override
  Future<bool> loadOlder(String conversationId) async {
    final now = _windows[conversationId] ?? messagePage, all = await db.messageCount(conversationId);
    if (now >= all) return false;
    _grow(conversationId, now + messagePage);
    return now + messagePage < all;
  }

  @override
  Future<bool> loadUntil(String conversationId, String messageId, {int maxMessages = 3000}) async {
    final r = await _rowOf(messageId);
    if (r == null) return false;
    _grow(conversationId, await db.messageCount(conversationId, from: r.n) + 50);
    return true;
  }

  Future<RadioMessageRow?> _rowOf(String messageId) async {
    final n = int.tryParse(messageId.substring(messageId.indexOf(':') + 1));
    return n == null ? null : db.message(n);
  }

  @override
  Future<void> markRead(String conversationId, String messageId) async {
    final r = await _rowOf(messageId);
    if (r != null && r.conversation == conversationId) await db.markReadUpTo(conversationId, r.ts, n: r.n);
    // Not the notification: the chat is on screen, and opening it took it away.
  }

  @override
  Future<void> markReadAt(String conversationId, int ts) async {
    await db.markReadUpTo(conversationId, ts);
    onQuiet?.call(conversationId);
  }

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

  /// The same packet once more, for repeaters that missed it.
  @override
  Future<String?> resend(String messageId) async {
    final r = await _rowOf(messageId);
    if (r == null) return 'not_known';
    try {
      await _write(EngineCall.resend, {'message': r.n});
      return null;
    } on ActionFailed catch (e) {
      return e.maybeDone ? 'radio_timeout' : e.code;
    }
  }

  @override
  Future<ChannelResendSettings> channelResend() => readChannelResend(db);

  @override
  Future<ChannelResendSettings> setChannelResend({bool? enabled, int? delay}) async {
    final now = await readChannelResend(db);
    await writeChannelResend(db, ChannelResendSettings(enabled: enabled ?? now.enabled, delay: delay ?? now.delay));
    return readChannelResend(db);
  }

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

  /// When it was last heard: by this app, or, for the time it was not there,
  /// what the radio says. Its clock may be wrong: not later than now.
  static int? _heard(RadioContactRow r) {
    final seen = r.lastSeen ?? 0, mod = r.lastMod ?? 0;
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final best = mod > seen && mod <= now + 60 ? mod : seen;
    if (best > 0) return best;
    // The node's own clock says something only while it is not ahead; 0 (never)
    // keeps one from the future off the top of the list.
    return (r.lastAdvert ?? 0) > now + 60 ? 0 : null;
  }

  static Contact _contact(RadioContactRow r) => Contact(
        publicKey: r.publicKey,
        name: r.name,
        type: NodeType.of(r.type),
        flags: r.flags,
        lastSeen: _heard(r),
        lastAdvert: r.lastAdvert,
        firstSeen: r.firstSeen,
        lat: r.lat,
        lon: r.lon,
        path: r.path,
        outPathLen: r.hops,
        hashSize: r.hashSize,
        onDevice: r.onDevice,
        pending: r.pending && !r.onDevice,
        blocked: r.blocked,
        ignored: r.ignored,
        protected: r.isProtected,
        noAutoFlood: r.noAutoFlood,
        muted: r.muted,
        conversationId: 'd:${r.publicKey}',
      );

  int get _seconds => _clock().millisecondsSinceEpoch ~/ 1000;

  /// A change of the radio, made by the engine.
  Future<Object?> _write(String method, [Map<String, Object?> args = const {}]) =>
      _engine.call(method, args: args, write: true);

  @override
  Future<void> setFavourite(String publicKey, bool on) =>
      _write(EngineCall.setFlag, {'key': publicKey, 'bit': ContactFlags.favourite, 'on': on});

  @override
  Future<void> setContactPermission(String publicKey, ContactPermission flag, bool on) => _write(EngineCall.setFlag, {
        'key': publicKey,
        'bit': switch (flag) {
          ContactPermission.telemetryBase => 0x02,
          ContactPermission.telemetryLocation => 0x04,
          ContactPermission.telemetryEnvironment => 0x08,
          ContactPermission.remoteCli => 0x10,
        },
        'on': on,
      });

  /// Marks of the app: they need no radio.
  @override
  Future<void> setContactState(String publicKey, {bool? protected, bool? ignored, bool? blocked}) async {
    final c = await db.contact(publicKey);
    if (c == null) throw const ActionFailed('not_known');
    if ((ignored == true || blocked == true) && (protected ?? c.isProtected)) throw const ActionFailed('protected');
    await db.setContactMarks(publicKey, isProtected: protected, ignored: ignored, blocked: blocked);
    if (blocked == true) onQuiet?.call('d:$publicKey');
  }

  @override
  Future<void> setContactMuted(String publicKey, bool on) async {
    if (await db.contact(publicKey) == null) throw const ActionFailed('not_known');
    await db.setContactMarks(publicKey, muted: on);
    if (on) onQuiet?.call('d:$publicKey');
  }

  @override
  Future<void> setKeepPath(String publicKey, bool on) => db.setContactMarks(publicKey, noAutoFlood: on);

  @override
  Future<void> blockSender({String? name, String? publicKey}) async {
    if (publicKey != null && await db.contact(publicKey) != null) return setContactState(publicKey, blocked: true);
    if (name == null || name.isEmpty) throw const ActionFailed('not_known');
    await db.blockName(name, _seconds);
  }

  @override
  Future<BlockedList> blocklist() async => BlockedList(
        names: [for (final n in await db.blockedNameRows()) BlockedName(name: n.name, since: n.since)],
        contacts: [
          for (final c in await db.blockedContactRows()) BlockedContact(name: c.name, publicKey: c.publicKey),
        ],
      );

  @override
  Future<void> unblockName(String name) => db.unblockName(name);

  Future<Contact> _stored(String publicKey) async {
    final r = await db.contact(publicKey);
    if (r == null) throw const ActionFailed('not_known');
    return _contact(r);
  }

  /// [toCache] is not offered for a radio: a contact added by hand is meant to
  /// be used.
  @override
  Future<Contact> addContact(ContactInvite invite, {bool toCache = false}) async {
    final key = invite.publicKey;
    if (key == null) {
      final hex = invite.uri?.replaceFirst(RegExp('^meshcore://', caseSensitive: false), '') ?? '';
      return _stored(await _write(EngineCall.importAdvert, {'hex': hex.toLowerCase()}) as String);
    }
    final name = invite.name?.trim() ?? '';
    if (name.isEmpty) throw const ActionFailed('invalid_input');
    await _write(EngineCall.addContact, {'key': key, 'name': name, 'type': invite.type.code});
    return _stored(key);
  }

  @override
  Future<void> deleteContact(String publicKey, String scope) async {
    await _notProtected(publicKey);
    if (scope != 'cache') await _write(EngineCall.removeContact, {'key': publicKey});
    if (scope == 'device') return;
    await db.deleteContactRow(publicKey);
    if (await db.contact(publicKey) == null) await secrets.writeNodePassword(this.publicKey, publicKey, null);
  }

  Future<void> _notProtected(String publicKey) async {
    if ((await db.contact(publicKey))?.isProtected ?? false) throw const ActionFailed('protected');
  }

  @override
  Future<void> moveToCache(String publicKey) async {
    await _notProtected(publicKey);
    await _write(EngineCall.removeContact, {'key': publicKey});
  }

  /// [CleanupScope.cache]: contacts only this phone knows.
  @override
  Future<CleanupPreview> previewCleanup(CleanupScope scope, CleanupFilters filters) async {
    final own = await ownRadio();
    return selectCleanup(
      [for (final r in await db.knownContactRows()) _contact(r)],
      filters,
      await cleanupHolds(db, forget: scope != CleanupScope.device),
      scope: scope,
      now: _clock(),
      own: own != null && own.hasPosition ? (lat: own.lat!, lon: own.lon!) : null,
    );
  }

  @override
  Future<MeshOp<CleanupResult>> cleanupContacts(CleanupScope scope, List<String> publicKeys) async =>
      scope == CleanupScope.device ? _moveOff(publicKeys) : _forget(scope, publicKeys);

  MeshOp<CleanupResult> _moveOff(List<String> keys) => _start(EngineCall.moveOff, {'keys': keys}, (r) {
        final m = r! as Map;
        return CleanupResult(
          deleted: m['deleted'] as int,
          failed: m['failed'] as int,
          cancelled: m['cancelled'] == true,
          failures: [
            for (final f in (m['failures'] as List).cast<Map>())
              CleanupFailure(publicKey: '${f['public_key']}', name: f['name'] as String? ?? '', outcome: '${f['outcome']}'),
          ],
        );
      }, limit: const Duration(hours: 1));

  /// Off the radio where they are on it, then out of the phone. What has come to
  /// be kept since the user looked stays.
  Future<MeshOp<CleanupResult>> _forget(CleanupScope scope, List<String> keys) async {
    final holds = await cleanupHolds(db, forget: true);
    final rows = {for (final r in await db.knownContactRows()) r.publicKey: r};
    final failures = <CleanupFailure>[], onRadio = <String>[], here = <String>[];
    for (final k in keys) {
      final r = rows[k];
      final why = holds[k]?.first ??
          (r == null
              ? 'not_found'
              : r.onDevice && scope == CleanupScope.cache
                  ? 'on_device'
                  : null);
      if (why != null) {
        failures.add(CleanupFailure(publicKey: k, name: r?.name ?? '', outcome: why));
      } else {
        (r!.onDevice ? onRadio : here).add(k);
      }
    }
    final off = onRadio.isEmpty ? null : _moveOff(onRadio);
    Future<CleanupResult> run() async {
      CleanupResult? moved;
      try {
        moved = await off?.result;
      } finally {
        // Also when the radio went away half way: what is off it already.
        await _drop(onRadio);
      }
      final stopped = moved?.cancelled ?? false;
      if (!stopped) await _drop(here);
      final all = [...failures, ...?moved?.failures];
      return CleanupResult(
        deleted: (moved?.deleted ?? 0) + (stopped ? 0 : here.length),
        failed: failures.length + (moved?.failed ?? 0),
        failures: all.take(200).toList(),
        cancelled: stopped,
      );
    }

    return MeshOp(
      id: off?.id ?? 'forget-${_clock().microsecondsSinceEpoch}',
      result: run(),
      cancellable: off != null,
      cancel: () async => off?.cancel(),
      progress: off?.progress.map((p) => OpProgress(
          phase: p.phase, done: p.done, total: keys.length, deleted: p.deleted, failed: (p.failed ?? 0) + failures.length)),
    );
  }

  /// Forgets those of [keys] that are not on the radio.
  Future<void> _drop(List<String> keys) async {
    if (keys.isEmpty) return;
    final known = {for (final s in await db.sessionRows()) s.publicKey};
    await db.deleteContactRows(keys);
    for (final k in keys) {
      if (known.contains(k) && await db.contact(k) == null) await secrets.writeNodePassword(publicKey, k, null);
    }
  }

  @override
  Future<MeshOp<CleanupResult>> pushContacts(List<String> publicKeys) async => pushOneByOne(publicKeys,
      push: (key) async {
        if ((await db.contact(key))?.ignored ?? false) await setContactState(key, ignored: false);
        await pushToRadio(key);
      },
      nameOf: (key) async => (await db.contact(key))?.name);

  /// One call per contact: many of them take longer than a call may.
  Future<Map<String, String>> _push(List<String> keys) async {
    final out = <String, String>{};
    for (final k in keys) {
      try {
        out.addAll((await _write(EngineCall.pushContacts, {'keys': [k]}) as Map).cast<String, String>());
      } on ActionFailed catch (e) {
        if (!e.isNotReachable && e.code != 'radio_timeout') {
          out[k] = e.code; // this one only
          continue;
        }
        if (out.isEmpty) rethrow;
        for (final left in keys.skip(out.length)) {
          out[left] = e.code;
        }
        break;
      }
    }
    return out;
  }

  @override
  Future<void> pushToRadio(String publicKey) async {
    final said = (await _push([publicKey]))[publicKey];
    if (said != 'approved' && said != 'on_device') throw ActionFailed(said ?? 'app_internal');
  }

  @override
  Future<void> shareAdvert(String publicKey) => _write(EngineCall.shareAdvert, {'key': publicKey});

  @override
  Future<ContactLink> contactLink(String publicKey) async {
    final c = await _stored(publicKey);
    return ContactLink(uri: ContactInvite.linkFor(c.publicKey, c.name, c.type));
  }

  @override
  Future<void> setPath(String publicKey, String path, int hashSize) =>
      _write(EngineCall.setPath, {'key': publicKey, 'path': path, 'hashSize': hashSize});
  @override
  Future<void> resetPath(String publicKey) => _write(EngineCall.resetPath, {'key': publicKey});

  /// Saved paths are the app's own and need no radio, but for putting one on it.
  @override
  Future<List<SavedPath>> savedPaths(String publicKey) async => [
        for (final p in await db.savedPathRows(publicKey))
          SavedPath(id: p.id, path: p.path, hashSize: p.hashSize, label: p.label, primary: p.isPrimary, order: p.sort),
      ];

  /// As many as mc-webui takes.
  static const maxSavedPaths = 50, maxPathLabel = 50;

  @override
  Future<void> addSavedPath(String publicKey, String path, int hashSize, {String? label, bool primary = false}) async {
    final hex = path.trim().toLowerCase(), name = label?.trim() ?? '';
    final most = const {1: 63, 2: 32, 3: 21}[hashSize];
    if (most == null ||
        !RegExp(r'^[0-9a-f]+$').hasMatch(hex) ||
        hex.length % (2 * hashSize) != 0 ||
        hex.length ~/ (2 * hashSize) > most ||
        name.length > maxPathLabel) {
      throw const ActionFailed('invalid_input');
    }
    if (await db.contact(publicKey) == null) throw const ActionFailed('not_known');
    if ((await db.savedPathRows(publicKey)).length >= maxSavedPaths) throw const ActionFailed('too_many_paths');
    if (!await db.addSavedPath(publicKey, hex, hashSize, label: name, primary: primary)) {
      throw const ActionFailed('duplicate_path');
    }
  }

  @override
  Future<void> setPrimaryPath(String publicKey, int pathId) async {
    if (!await db.setPrimaryPath(publicKey, pathId)) throw const ActionFailed('not_known');
  }

  @override
  Future<void> deleteSavedPath(String publicKey, int pathId) async {
    if (!await db.deleteSavedPath(publicKey, pathId)) throw const ActionFailed('not_known');
  }

  @override
  Future<void> applySavedPath(String publicKey, int pathId) async {
    final p = (await db.savedPathRows(publicKey)).where((p) => p.id == pathId).firstOrNull;
    if (p == null) throw const ActionFailed('not_known');
    await setPath(publicKey, p.path, p.hashSize);
  }

  @override
  Future<List<PendingContact>> pendingContacts() async => [
        for (final r in await db.pendingRows())
          PendingContact(
              publicKey: r.publicKey, name: r.name, type: NodeType.of(r.type), lastAdvert: _heard(r), lat: r.lat, lon: r.lon),
      ];

  @override
  Future<Map<String, String>> approvePending(List<String> keys) => _push(keys);
  @override
  Future<void> rejectPending(List<String> keys) => db.dropPending(keys);

  /// Needs no radio.
  @override
  Future<void> keepPending(List<String> keys) => db.keepPending(keys);

  /// Needs no radio. In parts, so that the engine can write between them.
  @override
  Future<TakenContacts> takeContacts(List<Contact> contacts) async {
    const part = 500;
    final rows = [
      for (final c in contacts)
        if (c.publicKey != publicKey)
          RadioContactsCompanion.insert(
            publicKey: c.publicKey,
            name: c.name.trim(),
            type: c.type == NodeType.unknown ? NodeType.chat.code : c.type.code,
            lastAdvert: Value(c.lastAdvert),
            lastSeen: Value(c.lastSeen),
            firstSeen: Value(c.firstSeen ?? _seconds),
            lat: Value(c.hasPosition ? c.lat : null),
            lon: Value(c.hasPosition ? c.lon : null),
            onDevice: const Value(false),
          ),
    ];
    var added = 0, updated = 0;
    for (var i = 0; i < rows.length; i += part) {
      final done = await db.takeContacts(rows.skip(i).take(part).toList());
      added += done.added;
      updated += done.updated;
    }
    _log.i('contacts_taken', {'of': rows.length, 'added': added, 'updated': updated});
    return (added: added, updated: updated);
  }

  // ------------------------------------------------------------ new nodes

  static const _typeBits = {
    'chat': AutoAddBit.chat,
    'repeater': AutoAddBit.repeater,
    'room': AutoAddBit.room,
    'sensor': AutoAddBit.sensor,
  };

  /// As the firmware works: with manual approval off everything is added, and
  /// the types only make exceptions from manual approval. So "manual" here is
  /// approval on with no type let through.
  Future<AutoAddPolicy> _policy(Map<Object?, Object?> a) async {
    final on = (a['manual']! as int) & 1 != 0;
    final config = a['config'] as int?, hops = a['maxHops'] as int?;
    final types = (config ?? 0) & AutoAddBit.types;
    return AutoAddPolicy(
      manual: on && types == 0,
      supported: config != null,
      types: {for (final e in _typeBits.entries) e.key: !on || types & e.value != 0},
      overwriteOldest: config == null ? null : config & AutoAddBit.overwriteOldest != 0,
      hopLimit: hops == null || hops == 0 ? null : hops - 1,
      autoIgnore: await db.getMeta('auto_ignore') == '1',
    );
  }

  @override
  Future<AutoAddPolicy> autoAddPolicy() async => _policy(await _engine.call(EngineCall.autoAdd) as Map);

  @override
  Future<AutoAddPolicy> setAutoAddPolicy({
    bool? manual,
    Map<String, bool>? types,
    bool? overwriteOldest,
    bool setHopLimit = false,
    int? hopLimit,
    bool? autoIgnore,
  }) async {
    final now = await _engine.call(EngineCall.autoAdd) as Map;
    var on = (now['manual']! as int) & 1;
    var config = now['config'] as int? ?? 0;
    var hops = now['maxHops'] as int? ?? 0;
    if (manual != null) {
      on = manual ? 1 : 0;
      config &= ~AutoAddBit.types & 0xFF;
    }
    if (types != null) {
      var bits = on == 0 ? AutoAddBit.types : config & AutoAddBit.types;
      for (final e in types.entries) {
        final bit = _typeBits[e.key]!;
        bits = e.value ? bits | bit : bits & ~bit;
      }
      on = bits == AutoAddBit.types ? 0 : 1;
      config = (config & ~AutoAddBit.types & 0xFF) | (on == 0 ? 0 : bits);
    }
    if (overwriteOldest != null) {
      config = overwriteOldest ? config | AutoAddBit.overwriteOldest : config & ~AutoAddBit.overwriteOldest & 0xFF;
    }
    if (setHopLimit) hops = hopLimit == null ? 0 : hopLimit + 1;
    final set = await _write(EngineCall.setAutoAdd, {'manual': on, 'config': config, 'maxHops': hops}) as Map;
    if (autoIgnore != null) await db.setMeta('auto_ignore', autoIgnore ? 1 : 0);
    return _policy(set);
  }

  // ------------------------------------------------------------ channels

  static final _publicChannel = channelIdForKey('8b3387e9c5cdea6ac9e5edbaa115cd72');

  Future<ChannelRow> _channelRow(String conversationId) async {
    final r = await db.channel(conversationId.substring(2));
    if (r == null) throw const ActionFailed('not_known');
    return r;
  }

  @override
  Future<ChannelInfo> channelInfo(String conversationId) async {
    final r = await _channelRow(conversationId);
    return ChannelInfo(
        id: r.channelId, conversationId: conversationId, name: r.name, slot: r.slot, region: r.region,
        isPublic: r.channelId == _publicChannel);
  }

  @override
  Future<ChannelShareInfo> channelShare(String conversationId) async {
    final r = await _channelRow(conversationId);
    final key = await secrets.channelKey(publicKey, r.channelId);
    if (key == null) throw const ActionFailed('channel_key_missing');
    return ChannelShareInfo(
        name: r.name, key: key, region: r.region, uri: ChannelInvite.linkFor(r.name, key, region: r.region));
  }

  @override
  Future<String> channelShareUri(String conversationId) async => (await channelShare(conversationId)).uri;

  /// Null: sends use the radio's own default.
  @override
  Future<String?> channelRegion(String conversationId) async => (await db.channel(conversationId.substring(2)))?.region;

  @override
  Future<void> setChannelRegion(String conversationId, String? region) async {
    if (region != null && !(await db.regionRows()).any((r) => r.name == region)) throw const ActionFailed('not_known');
    await db.setChannelRegion(conversationId.substring(2), region);
  }

  static RegionInfo _region(RegionRow r) => RegionInfo(id: r.id, name: r.name, isDefault: r.isDefault);

  @override
  Future<List<RegionInfo>> regions() async {
    await _regionWork; // those of a server that are just being added
    var ofServer = const <String>[];
    try {
      final l = await library.load();
      if (l.sources.containsKey(LibraryKind.regions)) ofServer = l.regions;
    } catch (e) {
      _log.i('library_unread', {'err': e.runtimeType});
    }
    final channels = await db.channelRows();
    return [
      for (final r in await db.regionRows())
        RegionInfo(
          id: r.id,
          name: r.name,
          isDefault: r.isDefault,
          usedBy: [for (final c in channels) if (c.slot != null && c.region == r.name) c.name],
          fromServer: ofServer.contains(r.name),
        ),
    ];
  }

  @override
  Future<void> deleteRegion(int id) async {
    final r = (await regions()).where((r) => r.id == id).firstOrNull;
    if (r == null) throw const ActionFailed('not_known');
    if (r.usedBy.isNotEmpty) throw const ActionFailed('region_in_use');
    if (r.isDefault) throw const ActionFailed('region_default');
    // First the last copy of a server's list, or it would come back from there.
    await library.dropRegion(r.name);
    await _regionWork;
    final why = await db.deleteRegion(id);
    if (why != null) throw ActionFailed(why);
  }

  /// The list is the app's own: no radio is needed.
  @override
  Future<RegionInfo> addRegion(String name) async {
    final n = name.trim();
    if (!isValidRegionName(n)) throw const ActionFailed('invalid_input');
    final r = await db.addRegion(n);
    if (r == null) throw const ActionFailed('region_exists');
    return _region(r);
  }

  /// Kept by the radio, so it is there or it is not: never a warning.
  @override
  Future<String?> setDefaultRegion(int? id) async {
    final r = id == null ? null : (await db.regionRows()).where((r) => r.id == id).firstOrNull;
    if (id != null && r == null) throw const ActionFailed('not_known');
    await _write(EngineCall.setDefaultRegion, {'name': r?.name});
    return null;
  }

  @override
  Future<String> addChannel(ChannelInvite invite, {String? region}) async {
    final name = invite.name.trim();
    var key = invite.key?.toLowerCase();
    if (channelNameError(name, hasKey: key != null) != null || (key != null && channelKeyError(key) != null)) {
      throw const ActionFailed('invalid_input');
    }
    if (invite.hashtag) {
      // Its key comes from the name; another one would be another channel.
      final own = hashtagKeyHex(name);
      if (key != null && key != own) throw const ActionFailed('invalid_input');
      key = own;
    }
    final made = key == null;
    if (key == null) {
      final random = Random.secure();
      key = [for (var i = 0; i < 16; i++) random.nextInt(256).toRadixString(16).padLeft(2, '0')].join();
    }
    // Before the radio has the channel: were the answer lost, the region would
    // be too, and messages would go out without it.
    await db.regionForNewChannel(channelIdForKey(key), name, region);
    final id = await _write(EngineCall.addChannel, {'name': name, 'secret': key, 'unlessNamed': made}) as String;
    return 'c:$id';
  }

  @override
  Future<bool> deleteChannel(String conversationId) async {
    final gone = await _write(EngineCall.deleteChannel, {'id': conversationId.substring(2)}) == true;
    if (gone) onQuiet?.call(conversationId);
    return gone;
  }

  @override
  Future<void> setChannelFavourite(String conversationId, bool on) =>
      db.setChannelFavourite(conversationId.substring(2), on);

  @override
  Future<void> setChannelNotify(String conversationId, ChannelNotify notify) async {
    final muted = notify.mode == ChannelNotifyMode.muted;
    final profile = notify.profileId;
    if (notify.mode == ChannelNotifyMode.profile && (await library.profilesFor(profile!)).isEmpty) throw const ActionFailed('not_known');
    await db.setChannelNotify(conversationId.substring(2), muted: muted, profile: profile);
    if (muted) onQuiet?.call(conversationId);
  }

  // ------------------------------------------------------------ profiles, analyzers: the phone's

  @override
  Future<List<NotifyProfile>> notifyProfiles() => library.profiles();
  @override
  Future<NotifyProfile> saveNotifyProfile(NotifyProfile profile, {String? id}) => library.saveProfile(profile, id: id);

  /// Channels of other radios keep the id, which then means every message.
  @override
  Future<List<String>> deleteNotifyProfile(String id) async {
    await library.deleteProfile(id);
    return [for (final c in await db.dropNotifyProfile(id)) 'c:$c'];
  }

  @override
  Future<List<AnalyzerLink>> analyzers() async => [
        for (final a in await library.analyzers())
          if (!a.isDisabled) AnalyzerLink(name: a.name, urlTemplate: a.urlTemplate, isDefault: a.isDefault),
      ];
  @override
  Future<List<AnalyzerInfo>> analyzerList() => library.analyzers();
  @override
  Future<AnalyzerInfo> createAnalyzer({required String name, required String urlTemplate, bool disabled = false}) =>
      library.addAnalyzer(name, urlTemplate, disabled: disabled);
  @override
  Future<AnalyzerInfo> updateAnalyzer(int id, {String? name, String? urlTemplate, bool? disabled}) =>
      library.updateAnalyzer(id, name: name, urlTemplate: urlTemplate, disabled: disabled);
  @override
  Future<List<AnalyzerInfo>> deleteAnalyzer(int id) => library.deleteAnalyzer(id);
  @override
  Future<List<AnalyzerInfo>> setDefaultAnalyzer(int? id) => library.setDefaultAnalyzer(id);

  // ------------------------------------------------------------ observer

  /// One change after the other, and waited for before the database is closed.
  Future<void> _observerWork = Future.value();
  Future<T> _changeObserver<T>(Future<T> Function() work) {
    final done = _observerWork.then((_) => work());
    _observerWork = done.then<void>((_) {}, onError: (_) {});
    return done;
  }

  /// An engine that is not there reads the settings when it starts.
  Future<void> _tellObserver() async {
    try {
      await _engine.call(EngineCall.loadObserver, timeout: const Duration(seconds: 10));
    } on ActionFailed {
      // the next session
    }
  }

  /// The list may have been replaced: passwords nobody needs go.
  void _brokersChanged() => _changeObserver(() async {
        if (_disposed) return;
        try {
          final keys = {for (final b in (await library.load()).brokers) brokerPasswordKey(b)};
          await secrets.keepBrokerPasswords(keys);
        } catch (e) {
          _log.i('brokers_not_read', {'err': e.runtimeType});
        }
        if (!_disposed) await _tellObserver();
      }).ignore();

  Future<ObserverBrokerInfo> _brokerInfo(LibraryBroker b, RadioObserverConfig config, LibraryData list, [Map<Object?, Object?>? live]) async {
    final preset = observerPreset(b.preset)?.info;
    final hasPassword = b.preset == null && await secrets.brokerPassword(brokerPasswordKey(b)) != null;
    return ObserverBrokerInfo(
      id: b.id,
      name: b.name,
      host: preset?.host ?? b.host,
      port: preset?.port ?? b.port,
      preset: b.preset,
      tokenAuth: preset != null,
      username: b.username,
      hasPassword: hasPassword,
      useTls: preset != null || b.useTls,
      tlsVerify: b.tlsVerify,
      isDisabled: !config.isOn(b, list),
      connected: live?['connected'] == true,
      lastError: brokerObstacle(b, hasPassword: hasPassword) ?? live?['problem'] as String?,
    );
  }

  @override
  Future<ObserverState> observer() async {
    final config = await RadioObserverConfig.read(db);
    final now = await library.load();
    Map<Object?, Object?>? live;
    try {
      live = await _engine.call(EngineCall.observer, timeout: const Duration(seconds: 3)) as Map<Object?, Object?>?;
    } on ActionFailed {
      // no engine: nothing runs
    }
    final states = live?['brokers'] as Map<Object?, Object?>? ?? const {};
    final brokers = [
      for (final b in await library.brokers()) await _brokerInfo(b, config, now, states['${b.id}'] as Map<Object?, Object?>?),
    ];
    return ObserverState(
      config: config.shown,
      status: ObserverRunState(
        enabled: config.enabled,
        running: config.enabled && brokers.any((b) => b.connected),
        reason: live?['present'] != true
            ? ObserverCode.radioAway
            : brokers.every((b) => b.isDisabled)
                ? ObserverCode.noBrokers
                : live?['waitsForWifi'] == true
                    ? ObserverCode.noWifi
                    : null,
        originId: publicKey.toUpperCase(),
        packetsSeen: live?['heard'] as int? ?? 0,
        packetsPublished: live?['published'] as int? ?? 0,
      ),
      brokers: brokers,
      presets: [for (final p in observerPresets) p.info],
      brokersFromServer: now.sources.containsKey(LibraryKind.brokers),
    );
  }

  @override
  Future<ObserverConfig> updateObserver({bool? enabled, String? iata, int? advertIntervalHours, bool? wifiOnly}) =>
      _changeObserver(() async {
        final code = iata?.trim().toLowerCase();
        if (code != null && !RegExp(r'^([a-z]{3})?$').hasMatch(code)) {
          throw const ActionFailed('invalid_request', field: 'iata', reason: 'invalid');
        }
        if (advertIntervalHours != null &&
            (advertIntervalHours < 0 || advertIntervalHours > RadioObserverConfig.maxAdvertHours)) {
          throw const ActionFailed('invalid_request', field: 'advert_interval_hours', reason: 'out_of_range');
        }
        final config = (await RadioObserverConfig.read(db))
            .copyWith(enabled: enabled, iata: code, advertHours: advertIntervalHours, wifiOnly: wifiOnly);
        await config.write(db);
        _log.i('observer_settings',
            {'enabled': ?enabled, 'iata': iata != null, 'advert': ?advertIntervalHours, 'wifi': ?wifiOnly});
        await _tellObserver();
        return config.shown;
      });

  /// The switch counts for this radio alone; it and the password can be set
  /// also when the list comes from a server.
  @override
  Future<ObserverBrokerInfo> saveObserverBroker(ObserverBrokerWrite write, {int? id}) => _changeObserver(() async {
        final w = write;
        LibraryBroker? was;
        final LibraryBroker b;
        if (id != null && w.preset == null && w.name == null && w.host == null && w.port == null &&
            w.username == null && w.useTls == null && w.tlsVerify == null) {
          b = was = (await library.brokers()).where((b) => b.id == id).firstOrNull ?? (throw const ActionFailed('not_known'));
          final seen = w.seen;
          if (seen != null &&
              (seen.preset != b.preset ||
                  b.preset == null &&
                      (seen.host, seen.port, seen.username, seen.useTls, seen.tlsVerify) !=
                          (b.host, b.port, b.username, b.useTls, b.tlsVerify))) {
            throw const ActionFailed('broker_changed');
          }
        } else {
          (was, b) = await library.saveBroker(id, (was, id) => _changedBroker(w, was, id));
        }
        if (b.preset == null) {
          final old = was == null ? null : await secrets.brokerPassword(brokerPasswordKey(was));
          await secrets.writeBrokerPassword(brokerPasswordKey(b), w.password ?? old);
        }
        var config = await RadioObserverConfig.read(db);
        final list = await library.load();
        config = config.withSwitch(b, w.isDisabled == null ? config.isOn(was ?? b, list) : !w.isDisabled!, list, was: was);
        await config.write(db);
        _log.i('observer_broker_saved', {'new': id == null, 'preset': b.preset != null});
        await _tellObserver();
        return _brokerInfo(b, config, list);
      });

  static LibraryBroker _changedBroker(ObserverBrokerWrite w, LibraryBroker? was, int id) {
    Never invalid(String field, String reason) => throw ActionFailed('invalid_request', field: field, reason: reason);
    final wanted = w.preset ?? was?.preset;
    final preset = wanted == null || wanted.isEmpty ? null : wanted;
    final name = w.name?.trim() ?? was?.name ?? '';
    final disabled = was?.isDisabled ?? w.isDisabled ?? false;
    if (preset != null) {
      final info = observerPreset(preset)?.info;
      if (info == null && preset != was?.preset) invalid('preset', 'unknown');
      return LibraryBroker(
          id: id,
          name: name.isEmpty ? info?.label ?? preset : name,
          preset: preset,
          host: info?.host ?? was!.host,
          port: info?.port ?? was!.port,
          useTls: true,
          isDisabled: disabled);
    }
    final typed = was?.preset == null ? was : null;
    final host = w.host?.trim() ?? typed?.host ?? '', port = w.port ?? typed?.port ?? 1883;
    if (name.isEmpty) invalid('name', 'required');
    if (host.isEmpty) invalid('host', 'required');
    if (port < 1 || port > 65535) invalid('port', 'out_of_range');
    final username = w.username?.trim() ?? typed?.username ?? '';
    return LibraryBroker(
        id: id,
        name: name,
        host: host,
        port: port,
        username: username,
        useTls: w.useTls ?? typed?.useTls ?? false,
        tlsVerify: w.tlsVerify ?? typed?.tlsVerify ?? true,
        isDisabled: disabled,
        // Still not typed.
        wantsPassword: typed != null && typed.wantsPassword && w.password == null && host == typed.host && username == typed.username);
  }

  @override
  Future<void> deleteObserverBroker(int id) => library.deleteBroker(id);

  // ------------------------------------------------------------ search

  /// What this phone has stored. Pages go by the order of storing; within a
  /// page the newest is first.
  @override
  Future<SearchResults> searchMessages(String query, {String? conversationId, String? before, int limit = 50}) async {
    final nonce = Random.secure().nextInt(1 << 32).toRadixString(16);
    final open = '\u0002$nonce', close = '\u0003$nonce';
    final found = await db.searchMessages(searchExpression(query),
        conversation: conversationId, before: before == null ? null : int.parse(before), limit: limit + 1, open: open, close: close);
    final page = found.take(limit).toList();
    final next = found.length > limit ? '${page.last.$1.n}' : null;
    page.sort((a, b) => a.$1.ts != b.$1.ts ? b.$1.ts.compareTo(a.$1.ts) : b.$1.n.compareTo(a.$1.n));
    return SearchResults(next: next, hits: [
      for (final (r, marked) in page)
        if (searchSnippet(r.body, marked, open, close) case (:final text, :final ranges))
          SearchHit(
              messageId: '${r.conversation.startsWith('c:') ? 'cm' : 'dm'}:${r.n}',
              conversationId: r.conversation,
              ts: r.ts,
              own: r.own,
              sender: r.sender,
              snippet: text,
              ranges: ranges),
    ]);
  }

  /// A notification may still name a sender the radio did not know then; the
  /// messages have moved to the contact since.
  Future<String> conversationNow(String id) async {
    if (!id.startsWith('d:') || id.length != 2 + 12) return id;
    final c = await db.contactByPrefix(id.substring(2));
    return c == null ? id : 'd:${c.publicKey}';
  }

  // ------------------------------------------------------------ retries

  @override
  Future<DmRetrySettings> dmRetry() => readDmRetry(db);

  @override
  Future<DmRetrySettings> setDmRetry(Map<DmRetryField, int> changes) async {
    final now = await readDmRetry(db);
    await writeDmRetry(db, DmRetrySettings({...now.values, ...changes}));
    return readDmRetry(db);
  }

  @override
  Future<bool> cancelDmRetry(String messageId) async {
    final r = await _rowOf(messageId);
    return r != null && await _write(EngineCall.cancelRetry, {'message': r.n}) == true;
  }

  // ------------------------------------------------------------ the radio

  /// What the radio last said, in a session or after a change.
  @override
  Future<RadioDetails?> radioDetails() async {
    final s = await _self();
    if (s == null) return null;
    final channels = await db.channelRows();
    final telemetry = s['telemetry'] as int?, freq = s['freqKhz'] as int?;
    TelemetryMode? mode(int shift) => telemetry == null ? null : TelemetryMode.values.elementAtOrNull(telemetry >> shift & 3);
    return RadioDetails(
      publicKey: publicKey,
      name: s['name'] as String?,
      model: s['model'] as String?,
      firmware: s['version'] as String?,
      connected: _current.link == LinkState.live,
      lat: s['lat'] as double?,
      lon: s['lon'] as double?,
      hashSize: s['hashSize'] as int?,
      // This firmware knows only yes and no.
      advertLocation: switch (s['advertLocation']) {
        null => null,
        0 => AdvertLocation.none,
        _ => AdvertLocation.share,
      },
      params: freq == null
          ? null
          : RadioParams(freq: freq / 1000, bw: (s['bwHz']! as int) / 1000, sf: s['sf']! as int, cr: s['cr']! as int),
      txPower: s['txPower'] as int?,
      maxTxPower: s['maxTxPower'] as int?,
      telemetryBase: mode(0),
      telemetryLocation: mode(2),
      telemetryEnvironment: mode(4),
      manualAdd: s['manualAdd'] == null ? null : (s['manualAdd']! as int) & 1 != 0,
      multiAcks: s['multiAcks'] == null ? null : s['multiAcks'] != 0,
      ownPin: s['ownPin'] as bool?,
      unlistedScope: await db.getMeta('unlisted_scope'),
      hasConsole: (s['protocol'] as int? ?? 0) >= consoleProtocol,
      contactsUsed: (await db.keysOnDevice()).length,
      contactsMax: s['maxContacts'] as int?,
      channelsUsed: channels.where((c) => c.slot != null).length,
      channelsMax: s['maxChannels'] as int?,
    );
  }

  @override
  Future<ConfigureOutcome> configureRadio({
    String? name,
    double? lat,
    double? lon,
    AdvertLocation? advertLocation,
    int? txPower,
    RadioParams? params,
    int? hashSize,
    TelemetryMode? telemetryBase,
    TelemetryMode? telemetryLocation,
    TelemetryMode? telemetryEnvironment,
  }) async {
    final out = await _write(EngineCall.configure, {
      RadioField.name: ?name,
      RadioField.lat: ?lat,
      RadioField.lon: ?lon,
      RadioField.advertLocation: ?(advertLocation == null ? null : (advertLocation == AdvertLocation.none ? 0 : 1)),
      RadioField.txPower: ?txPower,
      if (params != null)
        RadioField.radio: {
          'freq': (params.freq * 1000).round(),
          'bw': (params.bw * 1000).round(),
          'sf': params.sf,
          'cr': params.cr,
        },
      RadioField.hashSize: ?hashSize,
      RadioField.telemetryBase: ?telemetryBase?.index,
      RadioField.telemetryLocation: ?telemetryLocation?.index,
      RadioField.telemetryEnvironment: ?telemetryEnvironment?.index,
    }) as Map;
    final fields = <String, FieldOutcome>{};
    for (final MapEntry(:key, :value) in (out['fields']! as Map).entries) {
      final k = '$key'.startsWith('telemetry_') ? 'telemetry' : '$key';
      final f = FieldOutcome(applied: value == null, error: value as String?);
      if (fields[k]?.applied ?? true) fields[k] = f;
    }
    return ConfigureOutcome(fields: fields, name: out['name'] as String?);
  }

  @override
  Future<void> setBluetoothPin(int? pin) => _write(EngineCall.setPin, {'pin': pin ?? 0});
  @override
  Future<void> sendAdvert({required bool flood}) => _write(EngineCall.sendAdvert, {'flood': flood});
  @override
  Future<void> rebootRadio() => _write(EngineCall.reboot);

  @override
  Future<MeshOp<RepeaterCliReply>> radioCli(String command, {String? confirmName}) async {
    final line = command.trim();
    if (cliBytes(line) < 2 || cliBytes(line) > maxCliBytes || RegExp(r'[\x00-\x1f\x7f]').hasMatch(line)) {
      throw const ActionFailed('invalid_input');
    }
    if (ownLineNeedsName(line)) await _ownNameGiven(confirmName);
    return MeshOp(
        id: '',
        result: _write(EngineCall.ownConsole, {'line': line}).then(RepeaterCliReply.of),
        cancellable: false,
        cancel: () async {});
  }

  Future<void> _ownNameGiven(String? given) async {
    if (!nodeNameConfirmed(given, (await _self())?['name'] as String?)) throw const ActionFailed('invalid_input');
  }

  @override
  Future<RadioWifi?> radioWifi() async => switch (await _engine.call(EngineCall.wifi)) {
        final Map m => RadioWifi(
            ssid: m['ssid'] as String? ?? '',
            enabled: m['enabled'] == true,
            connected: m['connected'] == true,
            ip: m['ip'] as String?),
        _ => null,
      };

  @override
  Future<void> setRadioWifi({String? ssid, String? password, bool? enabled}) =>
      _write(EngineCall.setWifi, {'ssid': ssid, 'password': password, 'enabled': enabled});

  @override
  Future<String> exportIdentity() async => await _engine.call(EngineCall.exportKey) as String;

  @override
  Future<String> importIdentity(String privateKey) async {
    if (!isPrivateKeyHex(privateKey)) throw const ActionFailed('invalid_key');
    return await _write(EngineCall.importKey, {'hex': privateKey.toLowerCase()}) as String;
  }

  @override
  Future<bool> factoryReset(String confirmName) async {
    await _ownNameGiven(confirmName);
    // Its name is waited for (60 s), then its key (20 s), and what comes before.
    return await _engine.call(EngineCall.factoryReset, write: true, timeout: const Duration(minutes: 3)) == true;
  }

  // ---- what the radio hears

  Timer? _packetLease;
  List<(String, List<int>)> _packetRegions = const [];
  late final _packets = StreamController<HeardPacketInfo>.broadcast(
    onListen: () async {
      _packetLease = Timer.periodic(const Duration(seconds: 20), (_) => _leasePackets());
      _leasePackets();
      final rows = await db.regionRows();
      _packetRegions = [for (final r in rows) (r.name, regionKey(r.name))];
    },
    onCancel: () {
      _packetLease?.cancel();
      _packetLease = null;
      _leasePackets(on: false);
    },
  );

  /// Without a radio there is nothing to hear; it is asked again.
  void _leasePackets({bool on = true}) => _engine
      .call(EngineCall.watchPackets, args: {'on': on}, timeout: const Duration(seconds: 5))
      .ignore();

  void _onPacket(Map<Object?, Object?> m) {
    if (_disposed || !_packets.hasListener) return;
    final raw = fromHex(m['raw']! as String), cut = m['cut'] == true;
    final p = MeshPacket.parse(raw), codes = p?.transportCodes;
    // A trace keeps what it measured there, not hops.
    final len = p == null || p.payloadType == PayloadType.trace ? null : p.pathLen;
    final hex = len == null ? '' : m['raw']! as String;
    final from = codes == null ? 2 : 6;
    _packets.add(HeardPacketInfo(
      at: DateTime.fromMillisecondsSinceEpoch(m['at']! as int),
      snr: (m['snr']! as num).toDouble(),
      rssi: m['rssi']! as int,
      size: raw.length,
      type: p?.payloadType,
      flood: p?.isFlood ?? false,
      hops: len?.hops ?? 0,
      path: [
        if (len != null)
          for (var i = 0; i < len.hops; i++)
            hex.substring((from + i * len.hashSize) * 2, (from + (i + 1) * len.hashSize) * 2),
      ],
      // Codes of zeros: no region.
      scoped: codes != null && (codes[0] != 0 || codes[1] != 0),
      region: codes == null || cut ? null : _packetRegions.where((r) => p!.isScopedTo(r.$2)).firstOrNull?.$1,
      channel: m['channel'] as String?,
      text: m['text'] as String? ?? (cut || p == null ? null : AdvertInfo.parse(raw)?.name),
      cut: cut,
    ));
  }

  @override
  Stream<HeardPacketInfo> watchPackets() => _packets.stream;

  static ClockState _clockOf(Object? c) => switch (c) {
        final Map m => ClockState(
            radioTime: m['radio'] as int?,
            serverTime: m['phone'] as int?,
            offset: m['offset'] as int?,
            outcome: m['outcome'] as String?),
        _ => const ClockState(),
      };

  @override
  Future<ClockState> radioClock() async => _clockOf(await _engine.call(EngineCall.clock));
  @override
  Future<ClockState> syncRadioClock() async => _clockOf(await _write(EngineCall.syncClock));

  @override
  Future<List<LppValue>> ownTelemetry() async => lppOf({'lpp': await _engine.call(EngineCall.ownTelemetry)});

  // ------------------------------------------------------------ the mesh

  MeshOp<T> _start<T>(String method, Map<String, Object?> args, T Function(Object? result) parse,
      {Duration limit = const Duration(minutes: 3), bool write = false}) {
    final w = _engine.start(method, args: args, limit: limit, write: write);
    return MeshOp(
        id: w.id,
        result: w.result.then(parse),
        cancellable: true,
        cancel: w.cancel,
        progress: w.steps.map(OpProgress.of));
  }

  @override
  Future<MeshOp<TraceResult>> trace(String path) async => _start(EngineCall.trace, {
        'hops': [for (final h in path.split(',')) h.trim().toLowerCase()],
      }, TraceResult.of);

  @override
  Future<MeshOp<PingResult>> ping(String publicKey) async {
    final name = (await db.contact(publicKey))?.name;
    return _start(EngineCall.ping, {'key': publicKey}, (r) => PingResult.of({...r! as Map, 'name': name}));
  }

  @override
  Future<MeshOp<List<DiscoveredNode>>> discoverNodes({NodeType? type}) async =>
      _start(EngineCall.discover, {'types': type == null ? 0xFF : 1 << type.code}, DiscoveredNode.listOf);

  @override
  Future<MeshOp<List<LppValue>>> contactTelemetry(String publicKey) async =>
      _start(EngineCall.telemetry, {'key': publicKey}, lppOf);

  // ------------------------------------------------------------ rooms

  Future<RoomInfo> _room(RadioContactRow c) async {
    final s = await db.session(c.publicKey);
    final password = await secrets.nodePassword(publicKey, c.publicKey);
    return RoomInfo(
      publicKey: c.publicKey,
      name: c.name,
      conversationId: 'd:${c.publicKey}',
      canPost: NodeRole.canPost(s?.role),
      loggedIn: s?.role != null,
      role: s?.role,
      stale: s?.stale ?? false,
      hasPassword: password != null && password.isNotEmpty,
      autoLogin: s?.autoLogin ?? false,
      lastLoginAt: s?.loginAt,
      lastHeard: s?.heardAt,
      muted: c.muted,
    );
  }

  @override
  Future<List<RoomInfo>> rooms() async => [for (final c in await db.roomRows()) await _room(c)];

  @override
  Future<RoomInfo> room(String publicKey) async {
    final c = await db.contact(publicKey);
    if (c == null || c.type != NodeType.room.code) throw const ActionFailed('not_known');
    return _room(c);
  }

  @override
  Future<bool> loginRoom(String publicKey, String? password, {bool save = false}) async {
    final r = await _engine
        .start(EngineCall.login, args: _loginArgs(publicKey, NodeType.room, password, save)).result as Map;
    return r['saved'] != false;
  }

  static Map<String, Object?> _loginArgs(String key, NodeType type, String? password, bool save) =>
      {'key': key, 'type': type.code, 'password': ?password, 'save': save};

  /// The room keeps its own list and may go on sending. Works without the radio.
  @override
  Future<void> logoutRoom(String publicKey) => _logout(publicKey);

  Future<void> _logout(String publicKey) async {
    try {
      await _engine.call(EngineCall.logout, args: {'key': publicKey});
    } on ActionFailed catch (e) {
      _log.i('logout_here_only', {'reason': e.code});
    }
    // After the engine: a login under way is over now.
    await db.endSession(publicKey);
  }

  /// There are no viewers.
  @override
  Future<RoomInfo> updateRoom(
    String publicKey, {
    bool? autoLogin,
    bool? muted,
    RoomViewers? viewers,
    String? password,
  }) async {
    await room(publicKey);
    if (muted != null) await setContactMuted(publicKey, muted);
    if (password != null) {
      await secrets.writeNodePassword(this.publicKey, publicKey, password);
      if (password.isEmpty) await db.setAutoLogin(publicKey, false);
    }
    if (autoLogin != null) await db.setAutoLogin(publicKey, autoLogin);
    return room(publicKey);
  }

  // ------------------------------------------------------------ repeaters

  /// Those on the radio. "My repeaters" are the favourites and those logged in to
  /// once, also when they are on the phone only. Rooms have their own tab.
  @override
  Future<List<RepeaterInfo>> repeaters() async {
    final sessions = {for (final s in await db.sessionRows()) s.publicKey: s};
    final out = <RepeaterInfo>[];
    for (final c in await db.repeaterRows()) {
      final s = sessions[c.publicKey];
      final password = await secrets.nodePassword(publicKey, c.publicKey);
      final has = password != null && password.isNotEmpty;
      final mine = c.flags & 1 != 0 || s != null || has;
      if (!c.onDevice && !mine) continue;
      out.add(RepeaterInfo(
        publicKey: c.publicKey,
        name: c.name,
        listed: mine,
        sessionKnown: true,
        hasPassword: has,
        lastLoginAt: s?.loginAt,
        loggedIn: s?.role != null,
        isAdmin: s?.role == NodeRole.admin,
        loggedInAt: s?.loginAt,
        permissions: _rights(s?.role),
      ));
    }
    return out
      ..sort((a, b) {
        if (a.listed != b.listed) return a.listed ? -1 : 1;
        return a.name.toLowerCase().compareTo(b.name.toLowerCase());
      });
  }

  static int? _rights(String? role) => switch (role) {
        NodeRole.admin => 3,
        NodeRole.readWrite => 2,
        NodeRole.readOnly => 1,
        NodeRole.guest => 0,
        _ => null,
      };

  @override
  Future<RepeaterLogin> loginRepeater(String publicKey, String? password, {bool save = false}) async {
    final r = await _engine
        .start(EngineCall.login, args: _loginArgs(publicKey, NodeType.repeater, password, save)).result as Map;
    final role = r['role'] as String?;
    return RepeaterLogin(
      role: role,
      isAdmin: role == NodeRole.admin,
      permissions: _rights(role),
      nodeTime: r['node_time'] as int?,
      passwordSaved: r['saved'] == true,
      warning: r['saved'] == false ? 'not_saved' : null,
    );
  }

  @override
  Future<void> logoutRepeater(String publicKey) => _logout(publicKey);

  @override
  Future<MeshOp<RepeaterStatus>> repeaterStatus(String publicKey) async =>
      _start(EngineCall.nodeStatus, {'key': publicKey}, RepeaterStatus.of);

  /// The same question as to any contact, and kept like its answer.
  @override
  Future<MeshOp<List<LppValue>>> repeaterTelemetry(String publicKey) => contactTelemetry(publicKey);

  @override
  Future<MeshOp<RepeaterClock>> repeaterClock(String publicKey) async =>
      _start(EngineCall.nodeClock, {'key': publicKey}, RepeaterClock.of);

  @override
  Future<MeshOp<RepeaterOwnerInfo>> repeaterOwnerInfo(String publicKey, {bool withVersion = false}) async =>
      _start(EngineCall.nodeOwner, {'key': publicKey, 'version': withVersion}, (r) {
        final o = RepeaterOwnerInfo.of(r, versionAsked: withVersion);
        return RepeaterOwnerInfo(
            name: o.name,
            owner: o.owner,
            firmwareVersion: o.firmwareVersion,
            versionAsked: withVersion,
            versionTooOld: (r! as Map)['too_old'] == true);
      });

  /// They carry only the start of a key: named after the one contact that
  /// has it.
  @override
  Future<MeshOp<RepeaterNeighbours>> repeaterNeighbours(String publicKey) async {
    final op = _start(EngineCall.nodeNeighbours, {'key': publicKey}, (r) => r! as Map, limit: const Duration(minutes: 15));
    return MeshOp(
        id: op.id,
        cancellable: true,
        cancel: op.cancel,
        progress: op.progress,
        result: op.result.then((r) async => RepeaterNeighbours.of({
              ...r,
              'neighbours': [
                for (final n in (r['neighbours']! as List).cast<Map>())
                  if (await db.contactByPrefix('${n['prefix']}') case final c)
                    {...n, 'name': c?.name, if (validPosition(c?.lat, c?.lon)) ...{'lat': c?.lat, 'lon': c?.lon}},
              ],
            })));
  }

  /// Sent as typed but for the blanks around it. Refused here is what the server
  /// refuses.
  @override
  Future<MeshOp<RepeaterCliReply>> repeaterCli(String publicKey, String command, {String? confirmName}) async {
    final line = command.trim();
    if (line.isEmpty || cliBytes(line) > maxCliBytes || RegExp(r'[\x00-\x1f\x7f]').hasMatch(line)) {
      throw const ActionFailed('invalid_input');
    }
    if (cliRefused(line)) throw const ActionFailed('region_load');
    if (cliNeedsName(line)) {
      if (!nodeNameConfirmed(confirmName, (await db.contact(publicKey))?.name)) throw const ActionFailed('invalid_input');
    }
    return _start(EngineCall.console, {'key': publicKey, 'line': line}, RepeaterCliReply.of, write: true);
  }

  // Changing them: the engine checks what is asked before it sends anything.

  @override
  Future<MeshOp<Map<String, RepeaterSettingRead>>> readRepeaterSettings(String publicKey, List<String> fields) async =>
      _start(EngineCall.readNodeSettings, {'key': publicKey, 'fields': fields}, repeaterSettingsReadOf,
          limit: _lines(fields.length));

  @override
  Future<MeshOp<RepeaterSettingsWritten>> writeRepeaterSettings(String publicKey, Map<String, String> values) async =>
      _start(EngineCall.writeNodeSettings, {'key': publicKey, 'values': values}, RepeaterSettingsWritten.of,
          write: true, limit: _lines(values.length));

  /// More than so many lines can take: the wait for the slot, for the answer, and
  /// for a late one.
  static Duration _lines(int n) => Duration(minutes: 3 * n + 1);

  @override
  Future<MeshOp<RepeaterOutcome>> repeaterAction(String publicKey, RepeaterAction action, {String? confirmName}) async =>
      _start(EngineCall.nodeAction, {'key': publicKey, 'action': action.name, 'name': confirmName}, RepeaterOutcome.of,
          write: true);

  @override
  Future<MeshOp<RepeaterOutcome>> discoverRepeaterNeighbours(String publicKey) =>
      repeaterAction(publicKey, RepeaterAction.discoverNeighbours);

  MeshOp<RepeaterOutcome> _removeNeighbours(String publicKey, String prefix) =>
      _start(EngineCall.removeNodeNeighbours, {'key': publicKey, 'prefix': prefix}, RepeaterOutcome.of, write: true);

  /// '' would remove them all.
  @override
  Future<MeshOp<RepeaterOutcome>> removeRepeaterNeighbour(String publicKey, String prefix) async =>
      prefix.isEmpty ? throw const ActionFailed('invalid_input') : _removeNeighbours(publicKey, prefix);

  @override
  Future<MeshOp<RepeaterOutcome>> removeAllRepeaterNeighbours(String publicKey) async => _removeNeighbours(publicKey, '');

  @override
  Future<MeshOp<RepeaterRegions>> repeaterRegions(String publicKey) async =>
      _start(EngineCall.nodeRegions, {'key': publicKey}, RepeaterRegions.of, limit: _lines(2));

  @override
  Future<MeshOp<RepeaterRegionNames>> repeaterRegionsAnonymous(String publicKey) async =>
      _start(EngineCall.nodeRegionNames, {'key': publicKey}, RepeaterRegionNames.of);

  @override
  Future<MeshOp<RegionEditResult>> editRepeaterRegion(String publicKey, RegionEdit action, {String? name, String? parent}) async =>
      _start(EngineCall.editNodeRegion, {'key': publicKey, 'edit': action.name, 'name': name ?? '', 'parent': parent ?? ''},
          RegionEditResult.of,
          write: true, limit: _lines(3));

  @override
  Future<CachedTelemetry?> cachedTelemetry(String publicKey) async {
    final raw = await db.getMeta(telemetryMeta(publicKey));
    if (raw == null) return null;
    final m = jsonDecode(raw) as Map;
    return CachedTelemetry(
        values: lppOf(m), receivedAt: DateTime.fromMillisecondsSinceEpoch((m['at'] as int) * 1000));
  }

  /// The last reading, or a new one when that is over a minute old: asking the
  /// phone's own radio costs next to nothing. Without a link, what there is.
  @override
  Future<RadioStatsInfo?> radioStats({bool fresh = false}) async {
    final raw = await db.getMeta('stats');
    var s = raw == null ? null : (jsonDecode(raw) as Map).cast<String, Object?>();
    if (fresh || s == null || (_seconds - (s['at']! as int)).abs() > 60) {
      try {
        s = (await _engine.call(EngineCall.stats) as Map).cast<String, Object?>();
      } on ActionFailed {
        if (fresh) rethrow;
      }
    }
    if (s == null) return null;
    num? n(String k) => s![k] as num?;
    return RadioStatsInfo(
      readAt: s['at'] as int?,
      batteryMv: n('batteryMv'),
      batteryReadAt: n('batteryMv') == null ? null : s['at'] as int?,
      uptimeSecs: n('uptime'),
      queueLen: n('queue'),
      errors: n('errors'),
      storageUsedKb: n('usedKb'),
      storageTotalKb: n('totalKb'),
      lastRssi: n('rssi'),
      lastSnr: n('snr'),
      noiseFloor: n('noise'),
      txAirSecs: n('txAir'),
      rxAirSecs: n('rxAir'),
      sent: n('sent'),
      recv: n('recv'),
      floodTx: n('floodTx'),
      directTx: n('directTx'),
      floodRx: n('floodRx'),
      directRx: n('directRx'),
      recvErrors: n('recvErrors'),
    );
  }

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    for (final t in _timers) {
      t.cancel();
    }
    _packetLease?.cancel();
    _packetLease = null;
    unawaited(_packets.close());
    unawaited(_grown.close());
    await _librarySub.cancel();
    await _regionWork;
    await _engine.dispose();
    await _observerWork;
    // Not awaited: a paused listener (Riverpod) would keep it from ending.
    unawaited(_status.close());
    await db.close().timeout(const Duration(seconds: 2), onTimeout: () {});
  }
}
