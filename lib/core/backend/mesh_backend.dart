// The boundary between the UI and data (ADR-002). Screens depend on this
// interface and these models only, never on HTTP, the generated API client
// or the radio protocol. 1.0 ships one implementation, RemoteBackend (a
// client of mc-server); direct mode will add a second one.
import 'mesh_models.dart';

export 'mesh_models.dart';

/// What kind of conversation a row is.
enum ConversationKind { channel, direct, room, unknown }

class ConversationSummary {
  const ConversationSummary({
    required this.id,
    required this.kind,
    required this.name,
    required this.unreadCount,
    required this.attentionCount,
    required this.muted,
    required this.favorite,
    this.lastText,
    this.lastSender,
    this.lastTs,
  });

  /// `c:<channel id>` or `d:<public key>`.
  final String id;
  final ConversationKind kind;
  final String name;
  final int unreadCount;
  final int attentionCount;
  final bool muted;
  final bool favorite;
  final String? lastText;
  final String? lastSender;

  /// Unix seconds of the last message.
  final int? lastTs;
}

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.conversationId,
    required this.text,
    required this.ts,
    required this.own,
    this.sender,
    this.deliveryStatus,
    this.hops,
    this.canResend = false,
    this.echoes,
  });

  /// `cm:<n>` or `dm:<n>`.
  final String id;
  final String conversationId;
  final String text;

  /// Unix seconds, as received or sent.
  final int ts;
  final bool own;

  /// Channel sender name or room post author; null for a DM from the contact.
  final String? sender;

  /// pending, delivered or failed (own direct messages).
  final String? deliveryStatus;
  final int? hops;

  /// An own channel message the server can send again (same packet).
  final bool canResend;

  /// Copies heard of a channel message.
  final int? echoes;
}

/// Where an own message is that the server has not confirmed yet.
enum OutgoingState {
  /// Being sent; repeats use the same client_id, so it never goes out twice.
  sending,

  /// No answer for a while (no network, server unreachable): "Retry" repeats
  /// with the same id, still safe.
  stalled,

  /// The radio did not answer or refused: it may be on air. Sending again
  /// is a new message (the user decides).
  unknown,

  /// Surely not sent ([OutgoingMessage.error] says why).
  failed,
}

class OutgoingMessage {
  const OutgoingMessage({
    required this.clientId,
    required this.conversationId,
    required this.text,
    required this.createdAt,
    required this.state,
    this.error,
  });

  final String clientId;
  final String conversationId;
  final String text;

  /// Unix milliseconds of the first attempt.
  final int createdAt;
  final OutgoingState state;

  /// v1 error code (or a transport reason) of the last attempt.
  final String? error;
}

/// Text limits of the radio, in UTF-8 bytes (GET /device `limits`). Null
/// fields are not known.
class SendLimits {
  const SendLimits({this.channelMax, this.dmMax, this.hardMax});

  /// What reaches the others in a channel (the radio cuts the rest off).
  final int? channelMax;

  /// What a direct message (or room post) may have.
  final int? dmMax;

  /// What the server accepts at all.
  final int? hardMax;

  /// The limit for a conversation of [kind]; null: not known.
  int? forKind(ConversationKind kind) {
    final k = kind == ConversationKind.channel ? channelMax : dmMax;
    if (k == null) return hardMax;
    if (hardMax == null) return k;
    return k < hardMax! ? k : hardMax;
  }

  Map<String, Object?> toJson() => {'channel': channelMax, 'dm': dmMax, 'hard': hardMax};

  factory SendLimits.fromJson(Map<String, Object?> j) => SendLimits(
        channelMax: j['channel'] as int?,
        dmMax: j['dm'] as int?,
        hardMax: j['hard'] as int?,
      );
}

enum LinkState {
  /// Not trying (no network, or stopped).
  offline,
  connecting,
  live,

  /// The server refused this device's token: pair again.
  authRevoked,
}

class BackendStatus {
  const BackendStatus({
    required this.link,
    this.syncing = false,
    this.lastSyncError,
    this.radio,
  });

  final LinkState link;
  final bool syncing;

  /// A short machine-readable reason of the last failed sync, if any.
  final String? lastSyncError;

  /// Public key of the radio the shown data belongs to.
  final String? radio;

  BackendStatus copyWith({
    LinkState? link,
    bool? syncing,
    String? lastSyncError,
    bool clearError = false,
    String? radio,
  }) =>
      BackendStatus(
        link: link ?? this.link,
        syncing: syncing ?? this.syncing,
        lastSyncError: clearError ? null : (lastSyncError ?? this.lastSyncError),
        radio: radio ?? this.radio,
      );
}

/// One connected server (remote mode) or radio (direct mode, later).
abstract interface class MeshBackend {
  /// Conversations from the local database; emits on every change.
  Stream<List<ConversationSummary>> watchConversations();

  /// Messages of one conversation, oldest first, from the local database.
  Stream<List<ChatMessage>> watchMessages(String conversationId);

  Stream<BackendStatus> watchStatus();

  /// Opens local data and starts following changes. Safe to call offline.
  Future<void> start();

  /// Pull changes now (pull to refresh, network back).
  Future<void> refresh();

  /// Make sure the newest messages of a conversation are stored locally.
  Future<void> loadConversation(String conversationId);

  /// Stores the page of messages older than the oldest stored one. Returns
  /// whether still older ones exist on the server.
  Future<bool> loadOlder(String conversationId);

  /// Own messages of a conversation not confirmed by the server yet.
  Stream<List<OutgoingMessage>> watchOutgoing(String conversationId);

  /// Sends a message (kept and repeated safely until the server answers).
  Future<void> send(String conversationId, String text);

  /// Tries an outgoing message again: the same id when it is stalled, a new
  /// one when it failed or may have gone out (the user said so).
  Future<void> retryOutgoing(String clientId);

  Future<void> discardOutgoing(String clientId);

  /// Sends an own channel message's packet again. Returns null on success,
  /// else the error code.
  Future<String?> resend(String messageId);

  /// Marks a conversation read up to [messageId] (the newest message shown).
  Future<void> markRead(String conversationId, String messageId);

  /// Text limits of the current radio; cached for offline use.
  Future<SendLimits?> sendLimits();

  // ---- contacts (stage 4.4). Writes throw [ActionFailed].

  /// Contacts from the local database (empty until [refreshContacts] ran
  /// once); kept current from contact events afterwards.
  Stream<List<Contact>> watchContacts();
  Stream<Contact?> watchContact(String publicKey);

  /// Reads every contact again (last heard is not an event).
  Future<void> refreshContacts();

  /// Who this device is on the server (owner writes, viewer reads).
  Future<DeviceRole> role();

  /// The server's radio (name, key, position); cached for offline use.
  Future<OwnRadio?> ownRadio();

  Future<void> setFavourite(String publicKey, bool on);
  Future<void> setContactState(String publicKey, {bool? protected, bool? ignored, bool? blocked});

  /// Adds from a link / QR ([ContactInvite.uri]) or a key and a name.
  /// [toCache]: known to the server only, not put on the radio.
  Future<Contact> addContact(ContactInvite invite, {bool toCache = false});

  /// [scope]: device (off the radio, kept in the cache), cache, all.
  Future<void> deleteContact(String publicKey, String scope);
  Future<void> pushToRadio(String publicKey);
  Future<void> moveToCache(String publicKey);

  /// Sends the contact's last advert to direct neighbours (zero hop).
  Future<void> shareAdvert(String publicKey);
  Future<ContactLink> contactLink(String publicKey);

  Future<void> setPath(String publicKey, String path, int hashSize);
  Future<void> resetPath(String publicKey);
  Future<List<SavedPath>> savedPaths(String publicKey);
  Future<void> addSavedPath(String publicKey, String path, int hashSize,
      {String? label, bool primary = false});
  Future<void> setPrimaryPath(String publicKey, int pathId);
  Future<void> deleteSavedPath(String publicKey, int pathId);
  Future<void> applySavedPath(String publicKey, int pathId);

  Future<List<PendingContact>> pendingContacts();

  /// Outcome per key: approved, on_device, contacts_full, ...
  Future<Map<String, String>> approvePending(List<String> keys);
  Future<void> rejectPending(List<String> keys);
  Future<AutoAddPolicy> autoAddPolicy();
  Future<AutoAddPolicy> setAutoAddPolicy({
    bool? manual,
    Map<String, bool>? types,
    bool? overwriteOldest,
    bool setHopLimit = false,
    int? hopLimit,
    bool? autoIgnore,
  });

  // ---- rooms

  Future<List<RoomInfo>> rooms();

  /// [password] null: the saved one. Throws [ActionFailed] (RadioTimeout:
  /// wrong password or the room did not answer).
  Future<void> loginRoom(String publicKey, String? password, {bool save = false});
  Future<void> logoutRoom(String publicKey);

  Future<void> dispose();
}
