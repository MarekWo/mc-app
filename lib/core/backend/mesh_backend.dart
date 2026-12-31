// The boundary between the UI and data (ADR-002). Screens depend on this
// interface and these models only, never on HTTP, the generated API client
// or the radio protocol. 1.0 ships one implementation, RemoteBackend (a
// client of mc-server); direct mode will add a second one.
import 'capabilities.dart';
import 'channel_models.dart';
import 'cleanup_models.dart';
import 'mesh_models.dart';
import 'message_settings.dart';
import 'notify_models.dart';
import 'observer_models.dart';
import 'radio_models.dart';

export 'capabilities.dart';
export 'channel_models.dart';
export 'cleanup_models.dart';
export 'mesh_models.dart';
export 'message_settings.dart';
export 'notify_models.dart';
export 'observer_models.dart';
export 'radio_models.dart';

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
    this.readTs = 0,
    this.notifyProfile,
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

  /// Read up to (unix seconds, server clock), 0 = never.
  final int readTs;

  /// The channel's notification profile id; null: every message (or muted).
  final String? notifyProfile;

  /// How a channel notifies (also meaningful for rooms: muted or all).
  ChannelNotify get notify => ChannelNotify.of(muted: muted, profile: notifyProfile);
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
    this.snr,
    this.hashSize,
    this.region,
    this.packetHash,
    this.txtType,
    this.deliveryAttempt,
    this.deliveryMaxAttempts,
    this.deliveryPath,
    this.deliveryHashSize,
    this.echoState,
    this.autoResent = false,
    this.rssi,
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

  /// Of the copy the radio decoded (incoming).
  final double? snr;

  /// Bytes per hop of the path, 1 to 3.
  final int? hashSize;

  /// Region the packet was flood-scoped to (a region this server knows).
  final String? region;

  /// For analyzer links; null when the packet is not known.
  final String? packetHash;

  /// 0 plain, 2 room post, 3 a remote CLI command (shown verbatim).
  final int? txtType;

  /// Own direct messages: which attempt was delivered, of how many, and the
  /// route (hex) it took.
  final int? deliveryAttempt;
  final int? deliveryMaxAttempts;
  final String? deliveryPath;
  final int? deliveryHashSize;

  /// Own channel messages (revision 13): waiting, resent, heard or failed
  /// (no repeater heard it after the server's checks); null before.
  final String? echoState;

  /// The server's automatic resend went out (T25).
  final bool autoResent;

  /// dBm of the delivered copy (correlated incoming DMs, revision 13).
  final int? rssi;

  bool get isChannel => id.startsWith('cm:');
}

/// One copy of a channel message the radio heard (GET /messages/{id}/echoes).
class EchoInfo {
  const EchoInfo({this.path, this.snr, this.hops, this.hashSize, this.ts, this.sent = false, this.rssi});

  /// dBm; null on rows before revision 13.
  final int? rssi;

  /// Repeaters it came through (hex, [hashSize] bytes each); '' straight
  /// from the sender; null when the stored one is damaged.
  final String? path;
  final double? snr;
  final int? hops;
  final int? hashSize;

  /// Unix seconds it was heard.
  final int? ts;

  /// A repeat of a message from this radio.
  final bool sent;
}

/// Why no copy of a message is known, although there were some or may have
/// been (over a direct connection to a radio).
enum NoCopies {
  /// No report of the packet is stored: the phone was not connected when it
  /// came, the report got lost, or an older version of the app received it.
  missed,

  /// The radio does not report packets this long.
  tooLong,
}

/// A message as the server has it now, with the copies heard.
class MessageDetails {
  const MessageDetails({required this.message, required this.echoes, this.senderTs, this.hasMore = false, this.noCopies});

  /// Null: the copies are known, or there were none.
  final NoCopies? noCopies;
  final ChatMessage message;
  final List<EchoInfo> echoes;

  /// Unix seconds on the sender's clock (may be far off).
  final int? senderTs;

  /// More than the server lists (it stops at 200).
  final bool hasMore;
}

/// A packet analyzer link of the server (GET /analyzers).
class AnalyzerLink {
  const AnalyzerLink({required this.name, required this.urlTemplate, this.isDefault = false});
  final String name;

  /// `{packetHash}` is replaced with the message's packet hash.
  final String urlTemplate;
  final bool isDefault;

  String urlFor(String packetHash) => urlTemplate.replaceAll('{packetHash}', packetHash);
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

  /// Marks a conversation read up to [ts] (unix seconds, server clock; the
  /// server clamps it to its newest message), without its messages loaded:
  /// the chats list's "Mark as read". Unlike [markRead] it throws
  /// [ActionFailed] when the server refuses or cannot be reached.
  Future<void> markReadAt(String conversationId, int ts);

  /// The message as the server has it now and the copies heard.
  Future<MessageDetails> messageDetails(String messageId);

  /// The copies heard of a channel message (no store; for the echo badge).
  Future<List<EchoInfo>> echoes(String messageId);

  /// The server's packet analyzer links.
  Future<List<AnalyzerLink>> analyzers();

  /// Region scope of a channel's sends; null: none. Throws when the server
  /// cannot be asked.
  Future<String?> channelRegion(String conversationId);

  /// Blocks a sender: the contact [publicKey] when known, else the [name]
  /// (owner only). Their stored messages are dropped.
  Future<void> blockSender({String? name, String? publicKey});

  /// Unsent text of a conversation, kept on the phone; null: none.
  Future<String?> draft(String conversationId);

  /// Keeps [text] as the conversation's draft; blank text removes it.
  Future<void> saveDraft(String conversationId, String text);

  /// Drafts by conversation id (for the conversation list).
  Stream<Map<String, String>> watchDrafts();

  /// Stops the retries of an own direct message (owner). True: stopped (it
  /// turns failed); false: no retry was running any more (delivered, given
  /// up, or only waiting for a late acknowledgement).
  Future<bool> cancelDmRetry(String messageId);

  /// Blocked sender names and contacts (needs the server).
  Future<BlockedList> blocklist();

  /// Unblocks a name (owner); contacts are unblocked with [setContactState].
  /// Their messages come back with the next sync.
  Future<void> unblockName(String name);

  /// The meshcore://channel/add link of a channel with its key and region
  /// scope (owner; not cached: it is kept only as text the user puts in a
  /// draft or a message). Throws [ActionFailed] `key_unknown`.
  Future<String> channelShareUri(String conversationId);

  // ---- channels (stage 4.7). Writes are the owner's and throw [ActionFailed].

  /// The channel of a `c:` conversation as the server has it now.
  Future<ChannelInfo> channelInfo(String conversationId);

  /// The link, key and region scope of a channel (owner; never stored).
  /// Throws [ActionFailed] `key_unknown`.
  Future<ChannelShareInfo> channelShare(String conversationId);

  /// Puts a channel on the radio: [invite] with a key or a #name joins it, a
  /// plain name without a key makes a new private one. [region]: a name of
  /// the server's registry. Returns the conversation id once the sync has
  /// stored it. 409 `channel_exists` comes back as [ActionFailed] with
  /// [ActionFailed.channel].
  Future<String> addChannel(ChannelInvite invite, {String? region});

  /// Takes a channel off the radio; the server deletes its history. True
  /// when the conversation is gone after the sync; false when the channel
  /// stayed (it was in two slots: the server emptied one).
  Future<bool> deleteChannel(String conversationId);

  /// Region scope of a channel's sends: a registry name, or null for none.
  Future<void> setChannelRegion(String conversationId, String? region);

  /// Adds a region to the server's registry (its key comes from the name).
  Future<RegionInfo> addRegion(String name);

  /// Takes a region off the app's list (a radio of the phone's own only).
  /// Throws [ActionFailed] region_in_use (by a channel), region_default,
  /// from_server.
  Future<void> deleteRegion(int id);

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

  /// DM retries keep the contact's path: no reset, no flood at the end
  /// (`no_auto_flood`, T29).
  Future<void> setKeepPath(String publicKey, bool on);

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

  /// Direct mode only: kept as contacts on the phone, not on the radio.
  Future<void> keepPending(List<String> keys);

  /// Direct mode only: contacts of a server kept on the phone, not on the
  /// radio. Those there already only learn what is newer.
  Future<TakenContacts> takeContacts(List<Contact> contacts);
  Future<AutoAddPolicy> autoAddPolicy();

  /// The server's DM retry settings (GET /settings, dm_retry; T24).
  Future<DmRetrySettings> dmRetry();

  /// Stores [changes] (owner) and answers what the server has now.
  Future<DmRetrySettings> setDmRetry(Map<DmRetryField, int> changes);

  /// The server's automatic channel resend (feature settings.channel_resend).
  Future<ChannelResendSettings> channelResend();

  /// Stores what is given (owner) and answers what the server has now.
  Future<ChannelResendSettings> setChannelResend({bool? enabled, int? delay});
  Future<AutoAddPolicy> setAutoAddPolicy({
    bool? manual,
    Map<String, bool>? types,
    bool? overwriteOldest,
    bool setHopLimit = false,
    int? hopLimit,
    bool? autoIgnore,
  });

  // ---- contact cleanup (owner, feature contacts.cleanup, revision 14)

  /// The contacts the filters match (nothing is changed). Throws
  /// [ActionFailed] own_position_unknown, invalid_request.
  Future<CleanupPreview> previewCleanup(CleanupScope scope, CleanupFilters filters);

  /// Deletes exactly [publicKeys] (at most [cleanupMaxKeys]) after a backup
  /// of the server's database. A cancelled one ends with a result too
  /// ([CleanupResult.cancelled]).
  Future<MeshOp<CleanupResult>> cleanupContacts(CleanupScope scope, List<String> publicKeys);

  /// Puts contacts that are not on the radio there; ignored ones are not ignored
  /// any more. [CleanupResult.deleted]: how many got there.
  Future<MeshOp<CleanupResult>> pushContacts(List<String> publicKeys);

  /// The nightly cleanup (feature contacts.cleanup.nightly).
  Future<CleanupNightly> cleanupNightly();

  /// Stores all of it, the whole filter set too, and answers what the server
  /// has now. It cannot be on without [CleanupFilters.notHeardDays].
  Future<CleanupNightly> setCleanupNightly(
      {required bool enabled, required int hour, required CleanupScope scope, required CleanupFilters filters});

  // ---- rooms

  Future<List<RoomInfo>> rooms();

  /// [password] null: the saved one. Throws [ActionFailed] (RadioTimeout:
  /// wrong password or the room did not answer). False: logged in, but the
  /// password was not saved, as it may not be the right one.
  Future<bool> loginRoom(String publicKey, String? password, {bool save = false});
  Future<void> logoutRoom(String publicKey);

  /// One room as the server has it now.
  Future<RoomInfo> room(String publicKey);

  /// Owner: the room's switches. [password]: a new saved password; ''
  /// forgets the saved one; null leaves it.
  Future<RoomInfo> updateRoom(
    String publicKey, {
    bool? autoLogin,
    bool? muted,
    RoomViewers? viewers,
    String? password,
  });

  // ---- notifications and search (stage 4.8). The server decides which
  // message alerts (one rule set for badges, the web UI and this app's
  // notify frames); the app only edits the settings.

  /// The server's shared notification profiles.
  Future<List<NotifyProfile>> notifyProfiles();

  /// Owner: a new profile ([id] null) or a changed one. Throws
  /// [ActionFailed] profile_exists, too_many_profiles.
  Future<NotifyProfile> saveNotifyProfile(NotifyProfile profile, {String? id});

  /// Owner: deletes a profile; the channels that used it alert for every
  /// message again. Returns their conversation ids.
  Future<List<String>> deleteNotifyProfile(String id);

  /// Owner: marks a channel as a favourite (or not); the conversation list
  /// follows after the sync.
  Future<void> setChannelFavourite(String conversationId, bool on);

  /// Owner: how a channel notifies. The conversation list follows after the
  /// sync.
  Future<void> setChannelNotify(String conversationId, ChannelNotify notify);

  /// No alerts for this contact's messages ([Cap.contactMute]).
  Future<void> setContactMuted(String publicKey, bool on);

  /// Searches the messages this device may read; [conversationId]: only
  /// there. [before]: the [SearchResults.next] of the page before.
  Future<SearchResults> searchMessages(String query, {String? conversationId, String? before, int limit = 50});

  /// Loads older pages of a conversation until [messageId] is stored, up to
  /// [maxMessages]. True when it is stored now.
  Future<bool> loadUntil(String conversationId, String messageId, {int maxMessages = 3000});

  // ---- paired devices (stage 4.8, owner)

  Future<List<PairedDevice>> pairedDevices();

  /// Takes a device's token away (it must pair again).
  Future<void> revokeDevice(int id);

  /// A one-time code (and QR) for a new device.
  Future<PairingCode> issuePairingCode({required bool owner, String? deviceName});
  Future<PairingCodeState> pairingCodeState();
  Future<void> cancelPairingCode();

  // ---- the server's web UI inside the app (stage 4.10)

  /// What the web UI offers (GET /server features); [WebUiSupport.none] for
  /// a server older than revision 8. Throws [ActionFailed] when the server
  /// cannot be reached (not remembered).
  Future<WebUiSupport> webUiSupport();

  /// What this connection can do, as far as it is known now.
  Capabilities get capabilities;

  /// The same, asking the server when it is not known: once, and again after
  /// the link to it came back up (an upgrade restarts the server). Throws
  /// [ActionFailed] when it cannot be reached (not remembered).
  Future<Capabilities> loadCapabilities();

  // ---- analyzer and observer settings (API revision 10, owner).
  // Writes throw [ActionFailed]; validation errors carry field and reason.

  /// Every analyzer, switched-off ones too (owner; a viewer gets the enabled ones).
  Future<List<AnalyzerInfo>> analyzerList();
  Future<AnalyzerInfo> createAnalyzer({required String name, required String urlTemplate, bool disabled = false});
  Future<AnalyzerInfo> updateAnalyzer(int id, {String? name, String? urlTemplate, bool? disabled});

  /// Returns the analyzers left.
  Future<List<AnalyzerInfo>> deleteAnalyzer(int id);

  /// [id] null: no default (the app asks which one). Returns all analyzers.
  Future<List<AnalyzerInfo>> setDefaultAnalyzer(int? id);

  /// Settings, live state, brokers and presets in one read.
  Future<ObserverState> observer();
  Future<ObserverConfig> updateObserver({bool? enabled, String? iata, int? advertIntervalHours, bool? wifiOnly});

  /// [id] null adds one.
  Future<ObserverBrokerInfo> saveObserverBroker(ObserverBrokerWrite write, {int? id});
  Future<void> deleteObserverBroker(int id);

  /// A one-time sign-on code for the web view. Throws [ActionFailed]
  /// (too_many_attempts, token_required, network).
  Future<WebSignOnCode> webSignOnCode();

  // ---- own radio, probes, telemetry, repeaters (stage 4.5). Owner only.
  // Every call that sends on air is started by the user; none retries by
  // itself. Failures throw [ActionFailed].

  /// The radio as the server stored it (GET /device).
  Future<RadioDetails?> radioDetails();

  /// The radio's counters; [fresh] asks the radio now (device.stats), else
  /// the server's last read.
  Future<RadioStatsInfo?> radioStats({bool fresh = false});

  /// Writes only the given fields (device.configure). Radio parameters and
  /// TX power can cut the radio off the mesh.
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
  });

  Future<void> sendAdvert({required bool flood});
  Future<void> rebootRadio();

  /// Six digits, or null for the radio's own. Counts after its next start
  /// ([Cap.bluetoothPin]).
  Future<void> setBluetoothPin(int? pin);

  // ---- the phone's own radio ([Cap.radioConsole], [Cap.radioIdentity], [Cap.packetLog])

  /// A line for the console of the radio itself, as typed. [confirmName]: see
  /// [ownLineNeedsName].
  Future<MeshOp<RepeaterCliReply>> radioCli(String command, {String? confirmName});

  /// Null: this radio has no Wi-Fi.
  Future<RadioWifi?> radioWifi();

  /// What is null stays. Counts after a reboot. [password] '': none.
  Future<void> setRadioWifi({String? ssid, String? password, bool? enabled});

  /// The private key, 128 hex digits. Whoever has it is this radio.
  Future<String> exportIdentity();

  /// Gives the radio another private key, and answers its new public key. With
  /// another one it is another radio, and this backend has none any more.
  Future<String> importIdentity(String privateKey);

  /// Wipes the radio, which gets a new key too. [confirmName]: its name. False: it
  /// was told to, but has not come back to show that it did.
  Future<bool> factoryReset(String confirmName);

  /// What the radio hears, while someone listens.
  Stream<HeardPacketInfo> watchPackets();
  Future<ClockState> radioClock();
  Future<ClockState> syncRadioClock();

  /// The radio's own telemetry (device.telemetry, local).
  Future<List<LppValue>> ownTelemetry();

  Future<List<RegionInfo>> regions();

  /// [id] null: no default scope. Returns a warning when the server stored
  /// it but the radio did not take it.
  Future<String?> setDefaultRegion(int? id);

  /// Trace along [path] (comma-separated hex hops of 1, 2, 4 or 8 bytes).
  Future<MeshOp<TraceResult>> trace(String path);

  /// One-hop trace to a direct neighbour.
  Future<MeshOp<PingResult>> ping(String publicKey);

  /// Zero-hop discovery of the nodes in range (mesh.discover): [type] only
  /// those of one type, null all. Transmits; answers come for up to 30 s.
  Future<MeshOp<List<DiscoveredNode>>> discoverNodes({NodeType? type});
  /// Asks the contact for its telemetry; an answer is kept on the phone
  /// ([cachedTelemetry]).
  Future<MeshOp<List<LppValue>>> contactTelemetry(String publicKey);

  /// The last telemetry the contact answered; null: none kept.
  Future<CachedTelemetry?> cachedTelemetry(String publicKey);
  /// Sets one permission flag of a contact on the radio.
  Future<void> setContactPermission(String publicKey, ContactPermission flag, bool on);

  /// The server's "My Repeaters" list plus repeaters and rooms on the radio.
  Future<List<RepeaterInfo>> repeaters();

  /// [password] null: the saved one; '' a blank one.
  Future<RepeaterLogin> loginRepeater(String publicKey, String? password, {bool save = false});
  Future<void> logoutRepeater(String publicKey);
  Future<MeshOp<RepeaterStatus>> repeaterStatus(String publicKey);
  Future<MeshOp<List<LppValue>>> repeaterTelemetry(String publicKey);
  Future<MeshOp<RepeaterClock>> repeaterClock(String publicKey);

  /// Name, owner text and, with [withVersion] (the server has
  /// [Cap.repeaterOwnerInfo]), the firmware version: `repeater.owner_info`
  /// needs a login of any role. Without it the anonymous `repeater.owner`:
  /// no login, but a direct route only and few answers per minutes.
  Future<MeshOp<RepeaterOwnerInfo>> repeaterOwnerInfo(String publicKey, {bool withVersion = false});

  /// One line of CLI text to the repeater, sent as typed (`repeater.cli`;
  /// needs an admin login). [confirmName]: the node's name, which the server
  /// wants for commands the node may not come back from (see `cliNeedsName`).
  /// Not read-only: a command that got no reply may have been carried out.
  Future<MeshOp<RepeaterCliReply>> repeaterCli(String publicKey, String command, {String? confirmName});

  /// The nodes the repeater hears directly (`repeater.neighbours`; needs a
  /// login). Names and positions are the server's contacts'.
  Future<MeshOp<RepeaterNeighbours>> repeaterNeighbours(String publicKey);

  /// Removes from the repeater's list every neighbour whose key starts with
  /// [prefix] (hex, an even number of digits, not empty). Needs an admin
  /// login. Not read-only: no reply may mean it was done.
  Future<MeshOp<RepeaterOutcome>> removeRepeaterNeighbour(String publicKey, String prefix);

  /// Empties the repeater's neighbour list (its own call, so no slip of a
  /// prefix can become this). Admin; not read-only.
  Future<MeshOp<RepeaterOutcome>> removeAllRepeaterNeighbours(String publicKey);

  /// Asks the repeater to broadcast a neighbour discovery
  /// (`repeater.action` discover_neighbours; admin). The answers come to the
  /// repeater over the next minute: the list is not read here.
  Future<MeshOp<RepeaterOutcome>> discoverRepeaterNeighbours(String publicKey);

  /// Reads the given settings (`repeater.settings.read`; admin), one round
  /// trip over the mesh each, in order. Never `password` (write-only).
  /// Cancellable: the fields not read yet come back failed (cancelled).
  Future<MeshOp<Map<String, RepeaterSettingRead>>> readRepeaterSettings(String publicKey, List<String> fields);

  /// Writes only the given settings (`repeater.settings.write`; admin), as
  /// the CLI takes them; the admin password goes last. The server checks
  /// every value first and refuses the whole write for one bad value. Not
  /// read-only: a field that got no reply may have been written.
  Future<MeshOp<RepeaterSettingsWritten>> writeRepeaterSettings(String publicKey, Map<String, String> values);

  /// The repeater's region tree and its default flood scope
  /// (`repeater.regions.read`; admin): two round trips over the mesh.
  Future<MeshOp<RepeaterRegions>> repeaterRegions(String publicKey);

  /// The names of the regions the repeater floods for, by its anonymous
  /// request (`repeater.regions.anonymous`; no login, the server has
  /// [Cap.repeaterRegionsAnonymous]). A direct route only, and the node
  /// answers 4 anonymous requests per 3 minutes from everyone together.
  Future<MeshOp<RepeaterRegionNames>> repeaterRegionsAnonymous(String publicKey);

  /// One change of the repeater's regions (`repeater.regions.edit`; admin).
  /// [name]: a name as [repeaterRegions] gave it (the firmware takes a part of
  /// a name for the region it begins), for all but clear_default and save;
  /// [parent] for add and move, '' or null the top level. Not read-only: no
  /// reply may mean it was done. Changes but the default live in the node's
  /// memory until [RegionEdit.save].
  Future<MeshOp<RegionEditResult>> editRepeaterRegion(String publicKey, RegionEdit action,
      {String? name, String? parent});

  /// Runs one of the web UI's actions (`repeater.action`; admin).
  /// [confirmName]: the node's name, which [RepeaterAction.poweroff] needs.
  Future<MeshOp<RepeaterOutcome>> repeaterAction(String publicKey, RepeaterAction action, {String? confirmName});

  Future<void> dispose();
}
