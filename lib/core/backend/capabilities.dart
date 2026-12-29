// What a connection can do, part of the MeshBackend boundary. The feature
// strings of a server stay inside RemoteBackend.

/// Things a server or a radio may lack. A screen asks before it offers one.
enum Cap {
  // Depend on the server's version (GET /server features).
  repeaterOwnerInfo,

  /// The repeater's clock without a login.
  repeaterClockAnonymous,

  /// The names of a repeater's regions without a login.
  repeaterRegionsAnonymous,

  /// Copies heard of an incoming direct message.
  dmEchoes,

  /// Whether an own channel message was heard, and the automatic resend.
  echoState,
  channelResend,
  contactsCleanup,
  cleanupNightly,

  /// Editing the analyzer list.
  analyzersWrite,
  observer,

  // Every server of the v1 API has these; a radio gets them stage by stage.
  /// The copies heard of a channel message, and message details.
  messageDetails,
  resend,
  cancelDmRetry,
  dmRetrySettings,
  analyzers,
  search,
  blocking,
  contactActions,
  paths,

  /// Several paths kept for a contact, tried in turn.
  savedPaths,
  pendingContacts,
  autoAdd,
  channelActions,
  regions,
  rooms,
  /// The list, a login, status, telemetry, owner and clock.
  repeaters,
  repeaterNeighbours,
  repeaterConsole,

  /// Settings, regions and adverts of a repeater.
  repeaterAdmin,
  probes,
  telemetry,
  radioSettings,
  notifySettings,

  // Only over a direct connection to a radio.
  /// Muting one contact.
  contactMute,
  bluetoothPin,

  /// The console of the radio itself, if its firmware has one, and its Wi-Fi.
  radioConsole,

  /// Giving out and changing the radio's key, and wiping the radio.
  radioIdentity,

  /// Every packet the radio hears, as it comes.
  packetLog,

  /// Rules for which channel messages alert.
  notifyProfiles,

  /// A channel may use all of them at once ([anyNotifyProfile]).
  anyNotifyProfile,

  /// Other devices signed in to the same place, and the roles they have.
  pairedDevices,
}

enum CapState {
  yes,

  /// Never over this connection: hide it, or say so.
  no,

  /// Not known until the server answers.
  unknown,
}

class Capabilities {
  const Capabilities(this._yes, {this._unknown = const {}});

  final Set<Cap> _yes, _unknown;

  CapState of(Cap c) => _yes.contains(c)
      ? CapState.yes
      : _unknown.contains(c)
          ? CapState.unknown
          : CapState.no;

  /// Surely there. Something not known yet is not offered.
  bool has(Cap c) => _yes.contains(c);

  /// Surely not there: a screen hides it. What is only not known yet stays, as
  /// before there were capabilities.
  bool lacks(Cap c) => of(c) == CapState.no;

  static final unknown = Capabilities(const {}, unknown: Cap.values.toSet());
}
