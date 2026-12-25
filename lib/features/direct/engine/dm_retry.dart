import 'dart:convert';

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

/// How one direct message is tried, decided when it is first sent: with a path
/// N times directly, then M times by flood; without one by flood only. The
/// same rules as mc-webui's for a contact without saved paths (services/
/// direct.py, scenarios 1 and 2).
class RetryPlan {
  const RetryPlan._(this.attempts, this.floodFrom, this.interval);

  factory RetryPlan.of(DmRetrySettings s, {required bool hasPath, required bool keepPath}) {
    if (!hasPath) return RetryPlan._(1 + s[DmRetryField.floodMaxRetries], null, _seconds(s, DmRetryField.floodInterval));
    final direct = 1 + s[DmRetryField.directMaxRetries];
    final flood = keepPath ? 0 : s[DmRetryField.directFloodRetries];
    return RetryPlan._(direct + flood, flood == 0 ? null : direct, _seconds(s, DmRetryField.directInterval));
  }

  static Duration _seconds(DmRetrySettings s, DmRetryField f) => Duration(seconds: s[f]);

  /// Attempts in all, the first send included.
  final int attempts;

  /// The first attempt (from 0) that floods after direct ones failed.
  final int? floodFrom;

  /// The shortest wait after the first send.
  final Duration interval;
}
