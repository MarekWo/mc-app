// Notification profiles, message search and paired devices (stage 4.8).
// Plain models of the MeshBackend boundary: no HTTP, no generated client.

/// What a profile rule looks at: the message names this radio, the message
/// contains a text, the sender's name contains a text.
enum NotifyRuleType { mention, text, sender }

class NotifyRule {
  const NotifyRule(this.type, [this.value]);
  final NotifyRuleType type;

  /// The text of a `text` or `sender` rule; null for `mention`.
  final String? value;

  @override
  bool operator ==(Object other) => other is NotifyRule && other.type == type && other.value == value;

  @override
  int get hashCode => Object.hash(type, value);
}

/// A named list of rules shared by every device of a server. A channel with
/// a profile alerts only for messages that pass it (any rule, or all rules
/// when [matchAll]). The server decides; the app only edits and picks them.
class NotifyProfile {
  const NotifyProfile({
    required this.id,
    required this.name,
    required this.rules,
    this.matchAll = false,
    this.hasUnknownRules = false,
  });
  final String id;
  final String name;
  final List<NotifyRule> rules;
  final bool matchAll;

  /// The server has rules of a kind this app does not know (left out of
  /// [rules]): edit it in the web UI, or they would be lost.
  final bool hasUnknownRules;
}

/// Limits of the server (app/domain/notify_rules.py).
const notifyProfileNameMax = 60;
const notifyRuleValueMax = 100;
const notifyRulesMax = 20;
const notifyProfilesMax = 50;

/// Kept for a channel in place of a profile's id: what passes any of the
/// profiles there are, also ones made later (B16). No id looks like this.
const anyNotifyProfile = '*';

/// How a channel notifies: every message, only what passes a profile or any of
/// them, or nothing (muted: the unread count still grows, no alert).
enum ChannelNotifyMode { all, profile, anyProfile, muted }

class ChannelNotify {
  const ChannelNotify.all()
      : mode = ChannelNotifyMode.all,
        profileId = null;
  const ChannelNotify.muted()
      : mode = ChannelNotifyMode.muted,
        profileId = null;
  const ChannelNotify.anyProfile()
      : mode = ChannelNotifyMode.anyProfile,
        profileId = anyNotifyProfile;
  const ChannelNotify.profile(String this.profileId) : mode = ChannelNotifyMode.profile;

  final ChannelNotifyMode mode;
  final String? profileId;

  /// From a conversation's flags (a mute wins, as on the server).
  static ChannelNotify of({required bool muted, String? profile}) {
    if (muted) return const ChannelNotify.muted();
    if (profile == anyNotifyProfile) return const ChannelNotify.anyProfile();
    if (profile != null && profile.isNotEmpty) return ChannelNotify.profile(profile);
    return const ChannelNotify.all();
  }

  @override
  bool operator ==(Object other) => other is ChannelNotify && other.mode == mode && other.profileId == profileId;

  @override
  int get hashCode => Object.hash(mode, profileId);
}

/// One found message (GET /search).
class SearchHit {
  const SearchHit({
    required this.messageId,
    required this.conversationId,
    required this.ts,
    required this.own,
    required this.snippet,
    required this.ranges,
    this.sender,
  });

  final String messageId;

  /// Null for a sent DM whose contact is gone (it cannot be opened).
  final String? conversationId;
  final int ts;
  final bool own;
  final String? sender;

  /// The message, or about 160 characters of it around the first match.
  final String snippet;

  /// What matched in [snippet]: [start, end) in Unicode code points.
  final List<(int, int)> ranges;
}

class SearchResults {
  const SearchResults({required this.hits, this.next, this.truncated = false});
  final List<SearchHit> hits;

  /// For the next page; null: that is all.
  final String? next;

  /// Part of the messages was not searched (a match took too long).
  final bool truncated;
}

/// A device paired with the server (GET /auth/devices, owner).
class PairedDevice {
  const PairedDevice({
    required this.id,
    required this.name,
    required this.owner,
    required this.pairedVia,
    required this.createdAt,
    this.lastSeenAt,
    this.isThis = false,
  });

  final int id;
  final String name;
  final bool owner;

  /// code, password, demo (unknown values as they come).
  final String pairedVia;

  /// Unix seconds.
  final int createdAt;
  final int? lastSeenAt;

  /// The device this app is paired as.
  final bool isThis;
}

/// A one-time pairing code for a new device. The code and the QR are shown
/// once and never stored or logged.
class PairingCode {
  const PairingCode({
    required this.code,
    required this.qrPayload,
    required this.expiresAt,
    required this.owner,
    this.deviceName,
  });

  final String code;

  /// mcwebui://pair?v=1&url=...&code=...
  final String qrPayload;

  /// Unix seconds.
  final int expiresAt;
  final bool owner;
  final String? deviceName;
}

/// State of the latest pairing code.
enum PairingCodeState { pending, used, expired, none }

/// What viewers may do in a room (owner's choice).
enum RoomViewers { hidden, read, post }
