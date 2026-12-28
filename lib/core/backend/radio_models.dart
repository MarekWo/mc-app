// Models of the own radio, mesh probes, telemetry and repeaters (stage 4.5),
// part of the MeshBackend boundary (ADR-002).
import 'dart:convert';

import 'mesh_models.dart' show validPosition;

/// Who may ask the radio for one kind of telemetry.
enum TelemetryMode {
  nobody,
  /// Contacts with the matching permission flag.
  contacts,
  everyone;

  static TelemetryMode? of(String? v) {
    for (final m in values) {
      if (m.name == v) return m;
    }
    return null;
  }
}

/// Whether adverts carry the radio's position (firmware advert_loc_policy).
enum AdvertLocation {
  none,
  share,

  /// The position stored in the radio's preferences.
  prefs;

  static AdvertLocation? of(String? v) {
    for (final m in values) {
      if (m.name == v) return m;
    }
    return null;
  }
}

/// LoRa parameters of the radio.
class RadioParams {
  const RadioParams({required this.freq, required this.bw, required this.sf, required this.cr});

  /// MHz.
  final double freq;

  /// kHz.
  final double bw;
  final int sf;

  /// 5 to 8 (4/5 to 4/8).
  final int cr;

  @override
  bool operator ==(Object other) =>
      other is RadioParams &&
      (other.freq - freq).abs() < 0.0005 &&
      (other.bw - bw).abs() < 0.0005 &&
      other.sf == sf &&
      other.cr == cr;

  @override
  int get hashCode => Object.hash((freq * 1000).round(), (bw * 1000).round(), sf, cr);

  String get label => '${trimNum(freq, 3)} MHz · BW ${trimNum(bw, 1)} · SF$sf · CR $cr';
}

/// 869.618 -> "869.618", 250.0 -> "250".
String trimNum(double v, int decimals) {
  var s = v.toStringAsFixed(decimals);
  if (s.contains('.')) s = s.replaceFirst(RegExp(r'\.?0+$'), '');
  return s;
}

/// A regional preset (the web UI's RADIO_PRESETS, static/js/app.js).
class RadioPreset {
  const RadioPreset(this.label, this.params);
  final String label;
  final RadioParams params;
}

const radioPresets = <RadioPreset>[
  RadioPreset('Australia', RadioParams(freq: 915.800, bw: 250, sf: 10, cr: 5)),
  RadioPreset('Australia (Narrow)', RadioParams(freq: 916.575, bw: 62.5, sf: 7, cr: 8)),
  RadioPreset('Australia: SA, WA', RadioParams(freq: 923.125, bw: 62.5, sf: 8, cr: 8)),
  RadioPreset('Australia: QLD', RadioParams(freq: 923.125, bw: 62.5, sf: 8, cr: 5)),
  RadioPreset('EU/UK (Narrow)', RadioParams(freq: 869.618, bw: 62.5, sf: 8, cr: 8)),
  RadioPreset('EU/UK (Deprecated)', RadioParams(freq: 869.525, bw: 250, sf: 11, cr: 5)),
  RadioPreset('Czech Republic (Narrow)', RadioParams(freq: 869.432, bw: 62.5, sf: 7, cr: 8)),
  RadioPreset('EU 433MHz (Long Range)', RadioParams(freq: 433.650, bw: 250, sf: 11, cr: 5)),
  RadioPreset('New Zealand', RadioParams(freq: 917.375, bw: 250, sf: 11, cr: 5)),
  RadioPreset('New Zealand (Narrow)', RadioParams(freq: 917.375, bw: 62.5, sf: 7, cr: 5)),
  RadioPreset('Portugal 433', RadioParams(freq: 433.375, bw: 62.5, sf: 9, cr: 6)),
  RadioPreset('Portugal 868', RadioParams(freq: 869.618, bw: 62.5, sf: 7, cr: 6)),
  RadioPreset('Switzerland', RadioParams(freq: 869.618, bw: 62.5, sf: 8, cr: 8)),
  RadioPreset('USA/Canada (Recommended)', RadioParams(freq: 910.525, bw: 62.5, sf: 7, cr: 5)),
  RadioPreset('Vietnam (Narrow)', RadioParams(freq: 920.250, bw: 62.5, sf: 8, cr: 5)),
  RadioPreset('Vietnam (Deprecated)', RadioParams(freq: 920.250, bw: 250, sf: 11, cr: 5)),
];

/// LoRa bandwidths the firmware knows (kHz), as the web UI's select.
const radioBandwidths = <double>[7.8, 10.4, 15.6, 20.8, 31.25, 41.7, 62.5, 125, 250, 500];

/// Firmware 1.18 limits (operations.md, device.configure).
abstract final class RadioLimitsFw {
  static const freqMin = 150.0, freqMax = 2500.0;
  static const sfMin = 5, sfMax = 12, crMin = 5, crMax = 8;
  static const txMin = -9;
  static const nameMaxBytes = 31;
}

/// The radio as the server last stored it (GET /device).
class RadioDetails {
  const RadioDetails({
    this.publicKey,
    this.name,
    this.model,
    this.firmware,
    this.connected = false,
    this.lat,
    this.lon,
    this.advertLocation,
    this.hashSize,
    this.params,
    this.txPower,
    this.maxTxPower,
    this.telemetryBase,
    this.telemetryLocation,
    this.telemetryEnvironment,
    this.manualAdd,
    this.multiAcks,
    this.contactsUsed,
    this.contactsMax,
    this.channelsUsed,
    this.channelsMax,
    this.ownPin,
    this.unlistedScope,
    this.hasConsole = false,
  });

  final String? publicKey;
  final String? name;
  final String? model;
  final String? firmware;
  final bool connected;
  final double? lat;
  final double? lon;
  final AdvertLocation? advertLocation;

  /// Bytes per hop of the paths of its sends (1 to 3).
  final int? hashSize;
  final RadioParams? params;
  final int? txPower;
  final int? maxTxPower;
  final TelemetryMode? telemetryBase;
  final TelemetryMode? telemetryLocation;
  final TelemetryMode? telemetryEnvironment;
  final bool? manualAdd;
  final bool? multiAcks;
  final int? contactsUsed;
  final int? contactsMax;
  final int? channelsUsed;
  final int? channelsMax;

  /// A Bluetooth PIN of the user's own is set (never the PIN itself); null:
  /// not told.
  final bool? ownPin;

  /// The radio's default region, set by another app, when it cannot be in the
  /// list of regions (only over a direct connection).
  final String? unlistedScope;

  /// Its firmware has a console of its own (only over a direct connection).
  final bool hasConsole;
}

/// The Wi-Fi of the phone's own radio. The password is never read.
class RadioWifi {
  const RadioWifi({this.ssid = '', this.enabled = false, this.connected = false, this.ip});

  /// '': not set.
  final String ssid;
  final bool enabled, connected;
  final String? ip;
}

/// A packet the radio heard, whatever it was.
class HeardPacketInfo {
  const HeardPacketInfo({
    required this.at,
    required this.snr,
    required this.rssi,
    required this.size,
    this.type,
    this.flood = false,
    this.hops = 0,
    this.path = const [],
    this.scoped = false,
    this.region,
    this.channel,
    this.text,
    this.cut = false,
  });
  final DateTime at;
  final double snr;
  final int rssi;

  /// Bytes on air.
  final int size;

  /// The payload type of the firmware; null: it could not be read.
  final int? type;
  final bool flood;
  final int hops;

  /// Hashes of the hops: those behind it in a flood, else those ahead.
  final List<String> path;

  /// Sent into a region. [region] is its name, when it is one the phone knows.
  final bool scoped;
  final String? region;

  /// Of a channel of this radio, with its text. [text] alone: the name in an advert.
  final String? channel, text;

  /// Its end was lost on the way to the phone.
  final bool cut;
}

/// Counters of the radio (device.stats / GET /device/stats).
class RadioStatsInfo {
  const RadioStatsInfo({
    this.readAt,
    this.batteryMv,
    this.batteryReadAt,
    this.uptimeSecs,
    this.queueLen,
    this.errors,
    this.storageUsedKb,
    this.storageTotalKb,
    this.lastRssi,
    this.lastSnr,
    this.noiseFloor,
    this.txAirSecs,
    this.rxAirSecs,
    this.sent,
    this.recv,
    this.floodTx,
    this.directTx,
    this.floodRx,
    this.directRx,
    this.recvErrors,
  });

  /// Unix seconds of the read (server clock); null: none since the server started.
  final int? readAt;
  final num? batteryMv;

  /// Unix seconds of the battery value (servers from the beta.14 change on;
  /// older ones do not send it).
  final int? batteryReadAt;
  final num? uptimeSecs;
  final num? queueLen;
  final num? errors;
  final num? storageUsedKb;
  final num? storageTotalKb;
  final num? lastRssi;
  final num? lastSnr;
  final num? noiseFloor;
  final num? txAirSecs;
  final num? rxAirSecs;
  final num? sent;
  final num? recv;
  final num? floodTx;
  final num? directTx;
  final num? floodRx;
  final num? directRx;
  final num? recvErrors;

  /// Share of the uptime spent sending or receiving, in percent.
  double? get airtimePercent {
    final up = uptimeSecs, tx = txAirSecs, rx = rxAirSecs;
    if (up == null || up <= 0 || tx == null || rx == null) return null;
    return (tx + rx) / up * 100;
  }
}

/// The radio's clock against the server's (device.time / device.sync_clock),
/// or the phone's for a radio of its own.
class ClockState {
  const ClockState({this.radioTime, this.serverTime, this.offset, this.outcome});

  /// Unix seconds.
  final int? radioTime;
  final int? serverTime;

  /// Seconds the radio is ahead of the server (negative: behind).
  final int? offset;

  /// Of a sync: set, in_sync, ahead (the radio is ahead: only a reboot
  /// lets it go back; nothing was sent).
  final String? outcome;
}

/// How one field of a radio write went.
class FieldOutcome {
  const FieldOutcome({required this.applied, this.error});
  final bool applied;

  /// radio_rejected, radio_timeout, not_stored, not_connected, radio_changed, failed.
  final String? error;
}

class ConfigureOutcome {
  const ConfigureOutcome({required this.fields, this.name});
  final Map<String, FieldOutcome> fields;

  /// The name the radio has now (it may have shortened it).
  final String? name;

  bool get allApplied => fields.values.every((f) => f.applied);
}

/// A region (flood scope) the server knows.
class RegionInfo {
  const RegionInfo(
      {required this.id, required this.name, this.isDefault = false, this.usedBy = const [], this.fromServer = false});
  final int id;
  final String name;
  final bool isDefault;

  /// Names of the channels that send into it. Only for a radio of the phone's
  /// own, as [fromServer]: it is on the list copied from a paired server.
  final List<String> usedBy;
  final bool fromServer;
}

/// One value of a Cayenne LPP telemetry answer.
class LppValue {
  const LppValue({required this.channel, required this.type, this.value});
  final int channel;

  /// Library type name: temperature, voltage, gps, ...
  final String type;

  /// A number, or a map (gps: latitude, longitude, altitude), or a list.
  final Object? value;
}

/// The last telemetry a contact answered, kept on the phone.
class CachedTelemetry {
  const CachedTelemetry({required this.values, required this.receivedAt});
  final List<LppValue> values;
  final DateTime receivedAt;
}

/// [values] as stored ([{channel, type, value}]); the inverse of [lppOf].
List<Map<String, Object?>> lppToJson(List<LppValue> values) => [
      for (final v in values) {'channel': v.channel, 'type': v.type, 'value': v.value},
    ];

/// LPP values of a server answer ({lpp: [{channel, type, value}]}).
List<LppValue> lppOf(Object? res) {
  final raw = res is Map ? res['lpp'] : res;
  if (raw is! List) return const [];
  return [
    for (final e in raw)
      if (e is Map)
        LppValue(
          channel: (e['channel'] as num?)?.toInt() ?? 0,
          type: '${e['type'] ?? '?'}',
          value: e['value'],
        ),
  ];
}

/// One step of a trace: the node with [hash] heard it with [snr]; the last
/// step has no hash (our own radio heard the way back).
class TraceHop {
  const TraceHop({this.hash, this.snr});
  final String? hash;
  final double? snr;
}

class TraceResult {
  const TraceResult({required this.hops});
  final List<TraceHop> hops;

  /// The TRACE_DATA payload: {path: [{hash?, snr}]}.
  factory TraceResult.of(Object? res) {
    final raw = res is Map ? res['path'] : null;
    return TraceResult(hops: [
      if (raw is List)
        for (final h in raw)
          if (h is Map) TraceHop(hash: h['hash'] as String?, snr: (h['snr'] as num?)?.toDouble()),
    ]);
  }
}

class PingResult {
  const PingResult({this.name, this.hash, this.snrThere, this.snrBack, this.rttMs});
  final String? name;
  final String? hash;

  /// What the neighbour heard of us, and we of it (dB).
  final double? snrThere;
  final double? snrBack;
  final int? rttMs;

  factory PingResult.of(Object? res) {
    final m = res is Map ? res : const {};
    return PingResult(
      name: m['name'] as String?,
      hash: m['hash'] as String?,
      snrThere: (m['snr_there'] as num?)?.toDouble(),
      snrBack: (m['snr_back'] as num?)?.toDouble(),
      rttMs: (m['rtt_ms'] as num?)?.toInt(),
    );
  }
}

/// An operation on the mesh that is running: its [result] (throws
/// ActionFailed, `cancelled` when cancelled), and [cancel] for kinds that
/// only wait.
/// One step of a running operation (`operation.progress` info); the members
/// depend on the kind. repeater.settings.*: [field] and its [status].
class OpProgress {
  const OpProgress({this.done, this.total, this.field, this.status, this.phase, this.deleted, this.failed});
  final int? done;
  final int? total;
  final String? field;
  final String? status;

  /// Contact cleanup: `backup`, then `delete`, with the counts so far.
  final String? phase;
  final int? deleted;
  final int? failed;

  factory OpProgress.of(Object? info) {
    final m = info is Map ? info : const {};
    int? n(Object? v) => v is num ? v.toInt() : null;
    return OpProgress(
      done: n(m['done']),
      total: n(m['total']),
      field: m['field'] is String ? m['field'] as String : null,
      status: m['status'] is String ? m['status'] as String : null,
      phase: m['phase'] is String ? m['phase'] as String : null,
      deleted: n(m['deleted']),
      failed: n(m['failed']),
    );
  }
}

class MeshOp<T> {
  MeshOp({
    required this.id,
    required this.result,
    required this.cancellable,
    required this.cancel,
    Stream<OpProgress>? progress,
  })  : progress = progress ?? const Stream.empty(),
        startedAt = DateTime.now() {
    // A page closed before the answer: no unhandled error (listeners that
    // await [result] still get it).
    result.ignore();
  }
  final String id;
  final Future<T> result;
  final bool cancellable;
  final DateTime startedAt;

  /// Stops the server's wait (not the firmware); the result then fails with
  /// `cancelled`.
  final Future<void> Function() cancel;

  /// Steps as the server reports them, while the app's socket is live; may
  /// say nothing (the result is what counts).
  final Stream<OpProgress> progress;
}

/// A repeater or room server the owner may administer.
class RepeaterInfo {
  const RepeaterInfo({
    required this.publicKey,
    required this.name,
    this.isRoom = false,
    this.listed = false,
    this.hasPassword = false,
    this.lastLoginAt,
    this.lastLoginRole,
    this.loggedIn = false,
    this.isAdmin = false,
    this.stale = false,
    this.loggedInAt,
    this.permissions,
    bool? sessionKnown,
  }) : sessionKnown = sessionKnown ?? listed;

  final String publicKey;
  final String name;
  final bool isRoom;

  /// In the server's "My Repeaters" list (else only a contact on the radio).
  final bool listed;
  final bool hasPassword;
  final int? lastLoginAt;

  /// admin or guest.
  final String? lastLoginRole;
  final bool loggedIn;
  final bool isAdmin;

  /// The radio reconnected since the login: the node usually still knows
  /// us; log in again when it does not answer.
  final bool stale;
  final int? loggedInAt;

  /// The ACL byte the node granted (null: old firmware or no session).
  final int? permissions;

  /// The server told this session (listed, or in /repeaters/sessions); else
  /// the app knows only what it did itself.
  final bool sessionKnown;

  /// The role of the session; null when not logged in.
  RepeaterRole? get role => loggedIn ? RepeaterRole.of(isAdmin: isAdmin, permissions: permissions) : null;
}

/// What a repeater granted at the login: `acl_permissions & 3` (firmware
/// ClientACL). Only an admin gets the CLI, settings, regions and actions; a
/// guest also gets base telemetry only. Every role gets status, telemetry,
/// neighbours and owner info.
enum RepeaterRole {
  guest,
  readOnly,
  readWrite,
  admin;

  bool get isAdmin => this == admin;

  /// [isAdmin] wins; else the ACL byte; else the server's role name; else
  /// guest (a repeater before firmware 1.12 tells only admin or not).
  static RepeaterRole of({required bool isAdmin, int? permissions, String? role}) {
    if (isAdmin) return admin;
    if (permissions != null) {
      return switch (permissions & 3) {
        3 => admin,
        2 => readWrite,
        1 => readOnly,
        _ => guest,
      };
    }
    return switch (role) {
      'admin' => admin,
      'read_write' => readWrite,
      'read_only' => readOnly,
      _ => guest,
    };
  }
}

/// The reply of a repeater to one CLI command (`repeater.cli`). The server
/// masks a changed admin password in it.
class RepeaterCliReply {
  const RepeaterCliReply({required this.reply, this.elapsedMs, this.silent = false});
  final String reply;

  /// It was done, and there is nothing to say to it (`reboot`).
  final bool silent;
  final int? elapsedMs;

  factory RepeaterCliReply.of(Object? res) {
    final m = res is Map ? res : const {};
    return RepeaterCliReply(reply: (m['reply'] as String?) ?? '', elapsedMs: (m['elapsed_ms'] as num?)?.toInt(), silent: m['silent'] == true);
  }
}

/// A node the repeater hears directly (`repeater.neighbours`). It carries
/// only a key prefix; the server names it after a contact with that prefix,
/// with the contact's position, when it knows one.
class RepeaterNeighbour {
  const RepeaterNeighbour({required this.prefix, this.name, this.lat, this.lon, this.snr, this.secsAgo});
  final String prefix;
  final String? name;
  final double? lat;
  final double? lon;
  final double? snr;

  /// Since the repeater last heard it.
  final int? secsAgo;

  bool get hasPosition => validPosition(lat, lon);

  factory RepeaterNeighbour.of(Object? v) {
    final m = v is Map ? v : const {};
    final name = (m['name'] as String?)?.trim();
    return RepeaterNeighbour(
      prefix: ((m['prefix'] as String?) ?? '').toLowerCase(),
      name: name == null || name.isEmpty ? null : name,
      lat: (m['lat'] as num?)?.toDouble(),
      lon: (m['lon'] as num?)?.toDouble(),
      snr: (m['snr'] as num?)?.toDouble(),
      secsAgo: (m['secs_ago'] as num?)?.toInt(),
    );
  }
}

/// The repeater's neighbour list. [fetched] is below [total] when answers
/// were lost on air (long lists come in pages).
class RepeaterNeighbours {
  const RepeaterNeighbours({required this.total, required this.fetched, required this.neighbours});
  final int total;
  final int fetched;
  final List<RepeaterNeighbour> neighbours;

  factory RepeaterNeighbours.of(Object? res) {
    final m = res is Map ? res : const {};
    final list = [
      for (final n in (m['neighbours'] as List?) ?? const []) RepeaterNeighbour.of(n),
    ];
    return RepeaterNeighbours(
      total: (m['total'] as num?)?.toInt() ?? list.length,
      fetched: (m['fetched'] as num?)?.toInt() ?? list.length,
      neighbours: list,
    );
  }
}

/// What a repeater said to a command run for the user (`repeater.action`,
/// `repeater.neighbour_remove`): read from its reply, nothing is read back.
/// applied, refused, unsupported (the node does not know the command),
/// failed (a reply that means nothing known), sent (not answered: reboot
/// and poweroff, which the node does not answer).
class RepeaterOutcome {
  const RepeaterOutcome({required this.outcome, this.message});
  final String outcome;

  /// What the node said.
  final String? message;

  bool get applied => outcome == 'applied';

  factory RepeaterOutcome.of(Object? res) {
    final m = res is Map ? res : const {};
    final msg = (m['message'] as String?)?.trim();
    return RepeaterOutcome(
      outcome: (m['outcome'] as String?) ?? 'failed',
      message: msg == null || msg.isEmpty ? null : msg,
    );
  }
}

/// One setting as `repeater.settings.read` got it: [status] value (see
/// [value], as the CLI writes it), unsupported (this firmware or board has
/// none) or failed (see [error]: radio_timeout, not_tried, cancelled...).
class RepeaterSettingRead {
  const RepeaterSettingRead({required this.status, this.value, this.error});
  final String status;
  final String? value;
  final String? error;

  bool get hasValue => status == 'value' && value != null;

  factory RepeaterSettingRead.of(Object? res) {
    final m = res is Map ? res : const {};
    return RepeaterSettingRead(
      status: (m['status'] as String?) ?? 'failed',
      value: m['value'] is String ? m['value'] as String : null,
      error: m['error'] as String?,
    );
  }
}

Map<String, RepeaterSettingRead> repeaterSettingsReadOf(Object? res) {
  final m = res is Map ? res : const {};
  final f = m['fields'];
  return {
    if (f is Map)
      for (final e in f.entries)
        if (e.key is String) e.key as String: RepeaterSettingRead.of(e.value),
  };
}

/// One setting as `repeater.settings.write` left it, by the node's reply
/// (nothing is read back): applied, reboot_required, unsupported (may be
/// stored all the same) or failed ([error] radio_timeout: may have been
/// written; refused, with what the node said in [message]).
class RepeaterSettingWritten {
  const RepeaterSettingWritten({required this.status, this.error, this.message});
  final String status;
  final String? error;
  final String? message;

  bool get done => status == 'applied' || status == 'reboot_required';

  factory RepeaterSettingWritten.of(Object? res) {
    final m = res is Map ? res : const {};
    final msg = (m['message'] as String?)?.trim();
    return RepeaterSettingWritten(
      status: (m['status'] as String?) ?? 'failed',
      error: m['error'] as String?,
      message: msg == null || msg.isEmpty ? null : msg,
    );
  }
}

class RepeaterSettingsWritten {
  const RepeaterSettingsWritten({required this.fields, this.savedPassword, this.roomPassword, this.warning});
  final Map<String, RepeaterSettingWritten> fields;

  /// A saved password follows a changed admin password: updated, not_stored;
  /// null nothing to do.
  final String? savedPassword;
  final String? roomPassword;

  /// auto_login_off, auto_login_left_on (a room's password not stored).
  final String? warning;

  factory RepeaterSettingsWritten.of(Object? res) {
    final m = res is Map ? res : const {};
    final f = m['fields'];
    return RepeaterSettingsWritten(
      fields: {
        if (f is Map)
          for (final e in f.entries)
            if (e.key is String) e.key as String: RepeaterSettingWritten.of(e.value),
      },
      savedPassword: m['saved_password'] as String?,
      roomPassword: m['room_password'] as String?,
      warning: m['warning'] as String?,
    );
  }
}

/// One region of a repeater's tree (`repeater.regions.read`), in the order
/// the node lists them: a parent before its children. The root `*` stands
/// for the packets that carry no region scope.
class RepeaterRegion {
  const RepeaterRegion({
    required this.name,
    this.depth = 0,
    this.parent,
    this.floodAllowed = true,
    this.isHome = false,
    this.isRoot = false,
  });
  final String name;
  final int depth;

  /// Null or `*`: at the top level.
  final String? parent;
  final bool floodAllowed;
  final bool isHome;
  final bool isRoot;

  /// The parent's name, '' for the top level.
  String get parentName => parent == null || parent == '*' ? '' : parent!;

  RepeaterRegion copyWith({bool? floodAllowed, bool? isHome}) => RepeaterRegion(
        name: name,
        depth: depth,
        parent: parent,
        floodAllowed: floodAllowed ?? this.floodAllowed,
        isHome: isHome ?? this.isHome,
        isRoot: isRoot,
      );

  factory RepeaterRegion.of(Object? v) {
    final m = v is Map ? v : const {};
    final name = (m['name'] as String?) ?? '';
    return RepeaterRegion(
      name: name,
      depth: (m['depth'] as num?)?.toInt() ?? 0,
      parent: m['parent'] as String?,
      floodAllowed: m['flood_allowed'] != false,
      isHome: m['is_home'] == true,
      isRoot: m['is_root'] == true || name == '*',
    );
  }
}

/// The regions a repeater floods for, as its anonymous request 0x01 gives
/// them (`repeater.regions.anonymous`, no login): names only, no tree, no
/// deny flags, no home or default. `*` when unscoped packets are flooded.
class RepeaterRegionNames {
  const RepeaterRegionNames({required this.regions, this.repeaterTime});
  final List<String> regions;

  /// The repeater's clock in the reply (Unix seconds).
  final int? repeaterTime;

  factory RepeaterRegionNames.of(Object? res) {
    final m = res is Map ? res : const {};
    final list = m['regions'];
    return RepeaterRegionNames(
      regions: [
        if (list is List)
          for (final v in list)
            if (v is String && v.trim().isNotEmpty) v.trim(),
      ],
      repeaterTime: (m['repeater_time'] as num?)?.toInt(),
    );
  }
}

/// A repeater's regions and its default flood scope (two round trips).
class RepeaterRegions {
  const RepeaterRegions({
    required this.entries,
    this.truncated = false,
    this.defaultKnown = true,
    this.defaultScope,
  });
  final List<RepeaterRegion> entries;

  /// The tree did not fit in one reply: the end is missing, the last name
  /// may be cut.
  final bool truncated;

  /// False: the second reply (the default scope) was lost; [defaultScope]
  /// then says nothing.
  final bool defaultKnown;

  /// Null: none (unscoped).
  final String? defaultScope;

  RepeaterRegions copyWith({List<RepeaterRegion>? entries, bool? defaultKnown, String? Function()? defaultScope}) =>
      RepeaterRegions(
        entries: entries ?? this.entries,
        truncated: truncated,
        defaultKnown: defaultKnown ?? this.defaultKnown,
        defaultScope: defaultScope != null ? defaultScope() : this.defaultScope,
      );

  /// The names nested anywhere under [name].
  Set<String> descendantsOf(String name) {
    final children = <String, List<String>>{};
    for (final e in entries) {
      children.putIfAbsent(e.parentName, () => []).add(e.name);
    }
    final found = <String>{};
    final stack = [...?children[name]];
    while (stack.isNotEmpty) {
      final n = stack.removeLast();
      if (!found.add(n)) continue; // never spin on a cycle
      stack.addAll(children[n] ?? const []);
    }
    return found;
  }

  factory RepeaterRegions.of(Object? res) {
    final m = res is Map ? res : const {};
    final scope = (m['default_scope'] as String?)?.trim();
    return RepeaterRegions(
      entries: [for (final e in (m['entries'] as List?) ?? const []) RepeaterRegion.of(e)],
      truncated: m['truncated'] == true,
      defaultKnown: m['default_known'] != false,
      defaultScope: scope == null || scope.isEmpty ? null : scope,
    );
  }
}

/// What `repeater.regions.edit` does (the web UI's Regions pane).
enum RegionEdit {
  add('add'),
  remove('remove'),
  allowFlood('allow_flood'),
  denyFlood('deny_flood'),
  setHome('set_home'),
  move('move'),
  setDefault('set_default'),
  clearDefault('clear_default'),
  save('save');

  const RegionEdit(this.wire);
  final String wire;
}

/// What a region edit came to, by the node's reply (nothing is read back).
class RegionEditResult {
  const RegionEditResult({required this.outcome, this.message, this.unsaved = false, this.floodRestored});

  /// applied, refused, unsupported, failed.
  final String outcome;
  final String? message;

  /// Done in the node's memory only: save keeps it over a reboot.
  final bool unsaved;

  /// A move of a region that denied flood: whether that was put back
  /// (false: the region now allows flood). Null: nothing to put back.
  final bool? floodRestored;

  bool get applied => outcome == 'applied';

  RepeaterOutcome get asOutcome => RepeaterOutcome(outcome: outcome, message: message);

  factory RegionEditResult.of(Object? res) {
    final m = res is Map ? res : const {};
    final msg = (m['message'] as String?)?.trim();
    return RegionEditResult(
      outcome: (m['outcome'] as String?) ?? 'failed',
      message: msg == null || msg.isEmpty ? null : msg,
      unsaved: m['unsaved'] == true,
      floodRestored: m['flood_restored'] as bool?,
    );
  }
}

/// Why [name] is no region name the firmware takes (RegionMap::is_name_char,
/// mc-webui `is_valid_region_name`): 'empty', 'long' (over 30 UTF-8 bytes),
/// 'char' (only `-`, `$`, `#`, digits and bytes from `A` up); null: fine.
String? regionNameError(String name) {
  if (name.isEmpty) return 'empty';
  final bytes = utf8.encode(name);
  if (bytes.length > 30) return 'long';
  for (final b in bytes) {
    if (b == 0x2d || b == 0x24 || b == 0x23) continue;
    if (b >= 0x30 && b <= 0x39) continue;
    if (b >= 0x41) continue;
    return 'char';
  }
  return null;
}

/// What `repeater.action` runs (the web UI's Actions pane).
enum RepeaterAction {
  zerohopAdvert('zerohop_advert'),
  floodAdvert('flood_advert'),
  clockSync('clock_sync'),
  discoverNeighbours('discover_neighbours'),
  reboot('reboot'),

  /// Needs the node's name (`confirm_name`): it cannot be switched on again
  /// over the mesh.
  poweroff('poweroff');

  const RepeaterAction(this.wire);
  final String wire;
}

class RepeaterLogin {
  const RepeaterLogin(
      {this.role, this.isAdmin = false, this.permissions, this.nodeTime, this.passwordSaved = false, this.warning});
  final String? role;
  final bool isAdmin;

  /// The ACL byte the node granted (null: old firmware).
  final int? permissions;

  RepeaterRole get sessionRole => RepeaterRole.of(isAdmin: isAdmin, permissions: permissions, role: role);

  /// The node's clock at the login (unix seconds).
  final int? nodeTime;
  final bool passwordSaved;

  /// not_saved: save was asked for and not done.
  final String? warning;
}

/// A repeater's status answer (RepeaterStatusResult), the numbers as sent.
class RepeaterStatus {
  const RepeaterStatus(this.values);
  final Map<String, num?> values;
  num? operator [](String k) => values[k];

  factory RepeaterStatus.of(Object? res) {
    final m = res is Map ? res : const {};
    return RepeaterStatus({
      for (final e in m.entries)
        if (e.value is num || e.value == null) '${e.key}': e.value as num?,
    });
  }
}

/// Who runs a repeater, and its firmware: `repeater.owner_info` (request
/// 0x07, any login) gives the version; the anonymous `repeater.owner`
/// (0x02) only the name and owner text.
class RepeaterOwnerInfo {
  const RepeaterOwnerInfo(
      {this.name, this.owner, this.firmwareVersion, this.versionAsked = false, this.versionTooOld = false});
  final String? name;
  final String? owner;
  final String? firmwareVersion;

  /// The request that carries the version was used.
  final bool versionAsked;

  /// The repeater's firmware is too old to tell its version (before 1.12).
  final bool versionTooOld;

  factory RepeaterOwnerInfo.of(Object? res, {bool versionAsked = false}) {
    final m = res is Map ? res : const {};
    String? s(String k) {
      final v = (m[k] as String?)?.replaceAll('\u0000', '').trim();
      return v == null || v.isEmpty ? null : v;
    }

    return RepeaterOwnerInfo(
        name: s('name'), owner: s('owner'), firmwareVersion: s('firmware_version'), versionAsked: versionAsked);
  }
}

class RepeaterClock {
  const RepeaterClock({this.repeaterTime, this.serverTime, this.offset});
  final int? repeaterTime;
  final int? serverTime;
  final int? offset;

  factory RepeaterClock.of(Object? res) {
    final m = res is Map ? res : const {};
    int? i(String k) => (m[k] as num?)?.toInt();
    return RepeaterClock(repeaterTime: i('repeater_time'), serverTime: i('server_time'), offset: i('offset'));
  }
}

/// A permission flag of a contact (contact.flags field names).
enum ContactPermission {
  telemetryBase('telemetry_base'),
  telemetryLocation('telemetry_location'),
  telemetryEnvironment('telemetry_environment'),
  remoteCli('remote_cli');

  const ContactPermission(this.field);
  final String field;
}

/// What one contact may ask of our radio: telemetry (flag bits 0x02, 0x04,
/// 0x08) and remote commands (0x10, firmware 1.18).
class TelemetryPermissions {
  const TelemetryPermissions({this.base = false, this.location = false, this.environment = false, this.remoteCli = false});
  final bool base;
  final bool location;
  final bool environment;
  final bool remoteCli;

  static TelemetryPermissions ofFlags(int flags) => TelemetryPermissions(
        base: flags & 0x02 != 0,
        location: flags & 0x04 != 0,
        environment: flags & 0x08 != 0,
        remoteCli: flags & 0x10 != 0,
      );
}
