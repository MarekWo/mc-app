// Contact cleanup (API revision 14, T30), part of the MeshBackend boundary.
import 'mesh_models.dart' show NodeType;

/// GET /server feature: POST /contacts/cleanup/preview and /contacts/cleanup.
const contactsCleanupFeature = 'contacts.cleanup';

/// GET /server feature: GET / PATCH /contacts/cleanup/settings.
const cleanupNightlyFeature = 'contacts.cleanup.nightly';

/// The server takes this many keys in one cleanup.
const cleanupMaxKeys = 10000;

/// Which contacts, and what the delete does. The names are the API's.
enum CleanupScope {
  /// On the radio: taken off it, still known to the server.
  device,

  /// Known to the server only: forgotten.
  cache,

  /// Both kinds: off the radio and forgotten.
  all,
}

/// All that are set must match. Null, '' or false: off.
class CleanupFilters {
  const CleanupFilters({
    this.nameContains = '',
    this.nameExcludes = '',
    this.types = const {},
    this.notHeardDays,
    this.fartherThanKm,
    this.noPosition = false,
    this.heardOneDay = false,
    this.sameName = false,
  });

  static const maxDays = 36500;
  static const maxKm = 20040;

  final String nameContains;
  final String nameExcludes;

  /// Empty: any type.
  final Set<NodeType> types;
  final int? notHeardDays;
  final double? fartherThanKm;
  final bool noPosition;
  final bool heardOneDay;
  final bool sameName;

  /// As the server sends them (only those that are on).
  factory CleanupFilters.fromJson(Map<Object?, Object?> j) => CleanupFilters(
        nameContains: j['name_contains'] as String? ?? '',
        nameExcludes: j['name_excludes'] as String? ?? '',
        types: {for (final t in j['types'] as List? ?? const []) NodeType.of((t as num?)?.toInt())}
          ..remove(NodeType.unknown),
        notHeardDays: (j['not_heard_days'] as num?)?.toInt(),
        fartherThanKm: (j['farther_than_km'] as num?)?.toDouble(),
        noPosition: j['no_position'] == true,
        heardOneDay: j['heard_one_day'] == true,
        sameName: j['same_name'] == true,
      );

  /// Something narrows the list (the server refuses a cleanup of everything).
  bool get any =>
      nameContains.trim().isNotEmpty ||
      nameExcludes.trim().isNotEmpty ||
      (types.isNotEmpty && types.length < 4) ||
      notHeardDays != null ||
      fartherThanKm != null ||
      noPosition ||
      heardOneDay ||
      sameName;

  /// Only what is on.
  Map<String, Object?> toJson() => {
        if (nameContains.trim().isNotEmpty) 'name_contains': nameContains.trim(),
        if (nameExcludes.trim().isNotEmpty) 'name_excludes': nameExcludes.trim(),
        if (types.isNotEmpty) 'types': [for (final t in types) t.code]..sort(),
        'not_heard_days': ?notHeardDays,
        'farther_than_km': ?fartherThanKm,
        if (noPosition) 'no_position': true,
        if (heardOneDay) 'heard_one_day': true,
        if (sameName) 'same_name': true,
      };
}

/// The server's nightly cleanup, with filters of its own.
class CleanupNightly {
  const CleanupNightly({
    this.enabled = false,
    this.hour = 1,
    this.scope = CleanupScope.device,
    this.filters = const CleanupFilters(),
    this.paused = false,
    this.timezone,
  });
  final bool enabled;

  /// 0 to 23, in [timezone].
  final int hour;
  final CleanupScope scope;
  final CleanupFilters filters;

  /// It was on, and the server's upgrade switched it off (its old settings
  /// could not be carried over safely). Writing enabled clears it.
  final bool paused;
  final String? timezone;
}

class CleanupContact {
  const CleanupContact({
    required this.publicKey,
    required this.name,
    required this.type,
    this.onDevice = false,
    this.firstSeen,
    this.lastSeen,
    this.distanceKm,
    this.reasons = const [],
    this.newerKey,
    this.newerLastSeen,
  });

  final String publicKey;
  final String name;
  final NodeType type;
  final bool onDevice;

  /// Unix seconds, server clock.
  final int? firstSeen;
  final int? lastSeen;

  /// From the radio's own position; null when either is unknown.
  final double? distanceKm;

  /// The filters it matched, by their API names.
  final List<String> reasons;

  /// same_name: the most recently heard contact of this name.
  final String? newerKey;
  final int? newerLastSeen;
}

class CleanupPreview {
  const CleanupPreview({required this.scope, required this.contacts, this.keptBack = 0, this.keptReasons = const {}});
  final CleanupScope scope;

  /// Longest silent first.
  final List<CleanupContact> contacts;

  /// Matched, but never deleted: how many contacts, and how many per reason
  /// (protected, favourite, own_paths, direct_messages, my_repeater,
  /// saved_path, room, blocked, maybe more later; a
  /// contact may count under several).
  final int keptBack;
  final Map<String, int> keptReasons;
}

class CleanupFailure {
  const CleanupFailure({required this.publicKey, required this.name, required this.outcome});
  final String publicKey;
  final String name;

  /// A kept-back reason, not_found, on_device, not_on_device, radio_timeout, ...
  final String outcome;
}

class CleanupResult {
  const CleanupResult({
    required this.deleted,
    this.failed = 0,
    this.failures = const [],
    this.backup,
    this.cancelled = false,
  });
  final int deleted;
  final int failed;

  /// The first ones (the server lists up to 200).
  final List<CleanupFailure> failures;

  /// File name of the database backup made before.
  final String? backup;

  /// Stopped by the user: what was deleted stays deleted.
  final bool cancelled;
}
