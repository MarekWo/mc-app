// Which contacts a cleanup of the radio picks, and which it never touches. The
// rules are those of `app/domain/contact_cleanup.py` in mc-webui; change both
// together. Here they only move from the radio to the phone, so unlike there
// - no filter at all is allowed: everything but what is kept back;
// - a blocked contact goes too, as it stays blocked on the phone;
// - a newer contact of the same name counts only when it is on the radio.
import '../../core/backend/mesh_backend.dart';
import 'db/radio_db.dart';

/// Why contacts stay on the radio, by key, in the server's words.
Future<Map<String, List<String>>> cleanupHolds(RadioDb db) async {
  final messages = await db.contactsWithMessages();
  final paths = await db.allSavedPaths();
  final own = {for (final p in paths) p.publicKey};
  final hops = {
    for (final p in paths)
      for (var i = 0; i + p.hashSize * 2 <= p.path.length; i += p.hashSize * 2) p.path.substring(i, i + p.hashSize * 2),
  };
  final sessions = await db.sessionRows();
  final rooms = {for (final s in sessions) if (s.role != null || s.autoLogin) s.publicKey};
  final known = {for (final s in sessions) s.publicKey};
  final out = <String, List<String>>{};
  for (final c in await db.onDeviceRows()) {
    final type = NodeType.of(c.type), key = c.publicKey;
    final why = [
      if (c.isProtected) 'protected',
      if (c.flags & 1 != 0) 'favourite',
      if (messages.contains(key)) 'direct_messages',
      if (own.contains(key)) 'own_paths',
      // Chats never forward: a hop that looks like one is another node.
      if ((type == NodeType.repeater || type == NodeType.room) &&
          [2, 4, 6].any((n) => hops.contains(key.substring(0, n))))
        'saved_path',
      if (type == NodeType.repeater && known.contains(key)) 'my_repeater',
      if (type == NodeType.room && rooms.contains(key)) 'room',
    ];
    if (why.isNotEmpty) out[key] = why;
  }
  return out;
}

/// What a cleanup would take off the radio, the longest silent first. [nodes]:
/// the contacts on the radio. A date, position or name that is not known never
/// makes one match.
CleanupPreview selectCleanup(List<Contact> nodes, CleanupFilters f, Map<String, List<String>> holds,
    {required DateTime now, ({double lat, double lon})? own}) {
  final far = f.fartherThanKm;
  if (far != null && own == null) throw const ActionFailed('own_position_unknown');
  final contains = f.nameContains.trim().toLowerCase(), excludes = f.nameExcludes.trim().toLowerCase();
  final seconds = now.millisecondsSinceEpoch ~/ 1000;
  final newest = <String, Contact>{};
  for (final c in nodes) {
    final name = c.name.trim(), seen = c.lastSeen;
    if (name.isEmpty || seen == null || seen == 0) continue;
    if (seen > (newest[name]?.lastSeen ?? 0)) newest[name] = c;
  }
  final out = <CleanupContact>[], reasons = <String, int>{};
  var kept = 0;
  for (final c in nodes) {
    final name = c.name.toLowerCase();
    // 0: it was never heard, for the lists.
    final seen = c.lastSeen == 0 ? null : c.lastSeen;
    final away = own != null && c.hasPosition ? distanceKm(own.lat, own.lon, c.lat!, c.lon!) : null;
    final newer = f.sameName ? newest[c.name.trim()] : null;
    if (f.types.isNotEmpty && !f.types.contains(c.type) ||
        contains.isNotEmpty && !name.contains(contains) ||
        excludes.isNotEmpty && name.contains(excludes) ||
        f.notHeardDays != null && (seen == null || seconds - seen <= f.notHeardDays! * 86400) ||
        f.noPosition && c.hasPosition ||
        f.heardOneDay && !_oneDay(c.firstSeen, seen, now) ||
        far != null && (away == null || away <= far) ||
        f.sameName && (newer == null || seen == null || newer.lastSeen! <= seen)) {
      continue;
    }
    if (holds[c.publicKey] case final why?) {
      kept++;
      for (final w in why) {
        reasons[w] = (reasons[w] ?? 0) + 1;
      }
      continue;
    }
    out.add(CleanupContact(
      publicKey: c.publicKey,
      name: c.name,
      type: c.type,
      onDevice: true,
      firstSeen: c.firstSeen,
      lastSeen: seen,
      distanceKm: away,
      reasons: f.toJson().keys.toList(),
      newerKey: newer?.publicKey,
      newerLastSeen: newer?.lastSeen,
    ));
  }
  out.sort((a, b) {
    final d = (a.lastSeen ?? 0) - (b.lastSeen ?? 0);
    return d != 0 ? d : a.publicKey.compareTo(b.publicKey);
  });
  return CleanupPreview(scope: CleanupScope.device, contacts: out, keptBack: kept, keptReasons: reasons);
}

/// Heard for the first and the last time on one day, which is over.
bool _oneDay(int? first, int? last, DateTime now) {
  if (first == null || last == null) return false;
  DateTime day(DateTime t) => DateTime(t.year, t.month, t.day);
  DateTime of(int s) => day(DateTime.fromMillisecondsSinceEpoch(s * 1000));
  return of(first) == of(last) && of(last).isBefore(day(now));
}
