import 'dart:convert';
import 'dart:math' show max, min;

import '../../../core/backend/message_settings.dart';
import '../db/radio_db.dart';

/// The retry settings of a radio, kept on the phone ([RadioDb] meta).
Future<DmRetrySettings> readDmRetry(RadioDb db) async {
  final raw = await db.getMeta(_key);
  if (raw == null) return DmRetrySettings.defaults;
  final Object? j;
  try {
    j = jsonDecode(raw);
  } on FormatException {
    return DmRetrySettings.defaults;
  }
  return DmRetrySettings({
    for (final f in DmRetryField.values)
      if (j is Map && j[f.name] is int) f: (j[f.name] as int).clamp(f.min, f.max),
  });
}

Future<void> writeDmRetry(RadioDb db, DmRetrySettings s) =>
    db.setMeta(_key, jsonEncode({for (final f in DmRetryField.values) f.name: s[f]}));

const _key = 'dm_retry';

/// How one direct message is tried, decided when it is first sent. The same rules
/// as mc-webui's (services/direct.py, scenarios 1 to 4):
///
/// - no path, none saved: by flood;
/// - no path, some saved: by flood, then by each saved one;
/// - a path, none saved: by the path, then by flood;
/// - a path, some saved: by the path, by each other saved one, then by flood.
///
/// The primary saved path goes first. "Keep path" leaves out the flood at the end.
class RetryPlan {
  const RetryPlan._(this.attempts, this.floodFrom, this.interval, [this.legs = const []]);

  /// [path], [hashSize]: what the radio has for the contact now.
  factory RetryPlan.of(DmRetrySettings s,
      {required String? path, int? hashSize, required bool keepPath, List<SavedPathRow> saved = const []}) {
    final first = 1 + s[path == null ? DmRetryField.floodMaxRetries : DmRetryField.directMaxRetries];
    final each = max(1, s[DmRetryField.directMaxRetries]);
    final legs = <PathLeg>[];
    for (final p in [...saved.where((p) => p.isPrimary), ...saved.where((p) => !p.isPrimary)]) {
      if (p.path == path && p.hashSize == hashSize) continue; // tried first
      legs.add((from: first + legs.length * each, path: p.path, hashSize: p.hashSize));
    }
    var attempts = first + legs.length * each;
    int? floodFrom;
    if (path != null && !keepPath) {
      final flood = s[saved.isEmpty ? DmRetryField.directFloodRetries : DmRetryField.floodMaxRetries];
      if (flood > 0) floodFrom = attempts;
      attempts += flood;
    }
    final interval = s[path == null ? DmRetryField.floodInterval : DmRetryField.directInterval];
    // The attempt is one byte of the packet: more of them would repeat packets.
    return RetryPlan._(min(attempts, 256), floodFrom, Duration(seconds: interval), legs);
  }

  /// Attempts in all, the first send included.
  final int attempts;

  /// The first attempt (from 0) that floods after direct ones failed.
  final int? floodFrom;

  /// The shortest wait after the first send.
  final Duration interval;

  /// The saved paths to go through, in order.
  final List<PathLeg> legs;
}
