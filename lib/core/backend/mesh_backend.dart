// The boundary between the UI and data (ADR-002). Screens depend on this
// interface and these models only, never on HTTP, the generated API client
// or the radio protocol. 1.0 ships one implementation, RemoteBackend (a
// client of mc-server); direct mode will add a second one.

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

  Future<void> dispose();
}
