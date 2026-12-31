// Everything the app knows of one radio it talks to directly (stage D1).
// Unlike the server cache (DataDb) this is the only copy: it is never wiped
// by a sync, and its schema changes only by the steps of radio_schema.dart.
//
// Two isolates have it open at once. The engine (service) writes what comes
// from the radio; the UI writes drafts, read markers and new outbox rows.
// See docs/direct-mode-design.md, section 1.
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:mc_protocol/mc_protocol.dart' show MeshPacket, regionKey;
import 'package:path/path.dart' as p;

import 'radio_schema.dart';

part 'radio_db.g.dart';

/// Where the last telemetry of a contact is kept (meta).
String telemetryMeta(String publicKey) => 'telemetry:$publicKey';

/// Key/value: `public_key`, `self` (name, position, limits as JSON),
/// `drained_at`, `contacts_since`, `contacts_full_at`, `dm_retry` (JSON),
/// `auto_ignore`, `channel_resend` (JSON),
/// `unlisted_scope` (the radio's default region when it is not in [Regions]).
class Meta extends Table {
  TextColumn get key => text()();
  TextColumn get value => text().nullable()();

  @override
  Set<Column> get primaryKey => {key};
}

/// Channels of the radio, and those it no longer has but whose messages are
/// kept. The key is in secure storage only.
@DataClassName('ChannelRow')
class Channels extends Table {
  /// `channelIdOf`: the `c:` id without its prefix.
  TextColumn get channelId => text()();
  TextColumn get name => text()();

  /// Null: not on the radio any more.
  IntColumn get slot => integer().nullable()();
  BoolColumn get muted => boolean().withDefault(const Constant(false))();
  BoolColumn get favourite => boolean().withDefault(const Constant(false))();
  TextColumn get notifyProfile => text().nullable()();

  /// Region scope of its sends (a name of [Regions]).
  TextColumn get region => text().nullable()();

  @override
  Set<Column> get primaryKey => {channelId};
}

@DataClassName('RadioContactRow')
class RadioContacts extends Table {
  @override
  String get tableName => 'contacts';

  TextColumn get publicKey => text()();
  TextColumn get name => text()();
  IntColumn get type => integer()();
  IntColumn get flags => integer().withDefault(const Constant(0))();

  /// The contact's own clock.
  IntColumn get lastAdvert => integer().nullable()();

  /// This phone's clock.
  IntColumn get lastSeen => integer().nullable()();
  IntColumn get firstSeen => integer().nullable()();
  RealColumn get lat => real().nullable()();
  RealColumn get lon => real().nullable()();

  /// Hex; '' a direct neighbour; null: none, the radio floods.
  TextColumn get path => text().nullable()();
  IntColumn get hops => integer().nullable()();
  IntColumn get hashSize => integer().nullable()();
  BoolColumn get onDevice => boolean().withDefault(const Constant(true))();
  BoolColumn get blocked => boolean().withDefault(const Constant(false))();
  BoolColumn get ignored => boolean().withDefault(const Constant(false))();
  BoolColumn get isProtected => boolean().named('protected').withDefault(const Constant(false))();
  BoolColumn get noAutoFlood => boolean().withDefault(const Constant(false))();

  /// The radio's clock at the contact's last change: an advert, a message or
  /// an edit by another app.
  IntColumn get lastMod => integer().nullable()();

  /// The same clock at this app's own last edit, which does not say that the
  /// contact was heard.
  IntColumn get editedMod => integer().nullable()();

  /// Heard, not on the radio, waiting for the user's word.
  BoolColumn get pending => boolean().withDefault(const Constant(false))();
  BoolColumn get muted => boolean().withDefault(const Constant(false))();

  /// The retries of a message changed its path on the radio: the primary saved
  /// one is to be put back. Set before the change, so that nothing is forgotten.
  BoolColumn get pathTried => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {publicKey};
}

/// Paths the user saved for a contact, tried in order by the retries.
@DataClassName('SavedPathRow')
@TableIndex(name: 'saved_paths_route', columns: {#publicKey, #path, #hashSize}, unique: true)
class SavedPaths extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get publicKey => text()();
  TextColumn get path => text()();
  IntColumn get hashSize => integer()();
  TextColumn get label => text().withDefault(const Constant(''))();
  BoolColumn get isPrimary => boolean().withDefault(const Constant(false))();
  IntColumn get sort => integer().withDefault(const Constant(0))();
}

@DataClassName('RegionRow')
class Regions extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// The key follows from the name, as in mc-webui.
  TextColumn get name => text().unique()();

  /// The radio's own default, as it last said.
  BoolColumn get isDefault => boolean().withDefault(const Constant(false))();
}

@DataClassName('RadioMessageRow')
@TableIndex(name: 'messages_by_time', columns: {#conversation, #ts, #n})
@TableIndex(name: 'messages_by_n', columns: {#conversation, #n})
@TableIndex(name: 'messages_ts', columns: {#ts})
@TableIndex(name: 'messages_by_hash', columns: {#packetHash})
class RadioMessages extends Table {
  @override
  String get tableName => 'messages';

  /// Given by this phone, never used twice. The id is `cm:<n>` or `dm:<n>`;
  /// one sequence serves both. Also the row id of the search index.
  IntColumn get n => integer().autoIncrement()();

  /// `c:<channel id>`, `d:<public key>`, or `d:<12 hex>` while the sender's
  /// key is not known.
  TextColumn get conversation => text()();

  /// The same for every repeat of a message (see [dedupKey]).
  TextColumn get dedup => text().unique()();
  TextColumn get body => text()();

  /// Unix seconds, for order and display.
  IntColumn get ts => integer()();

  /// The sender's clock, as in the packet.
  IntColumn get senderTs => integer()();
  BoolColumn get own => boolean().withDefault(const Constant(false))();

  /// Channel sender or room author; null for a direct message.
  TextColumn get sender => text().nullable()();
  IntColumn get txtType => integer().withDefault(const Constant(0))();
  IntColumn get hops => integer().nullable()();
  IntColumn get hashSize => integer().nullable()();
  RealColumn get snr => real().nullable()();
  IntColumn get rssi => integer().nullable()();

  /// The end of the text was lost between the radio and the phone.
  BoolColumn get cut => boolean().withDefault(const Constant(false))();
  TextColumn get region => text().nullable()();
  TextColumn get packetHash => text().nullable()();

  /// The packet of an own message as sent, to send the very same one again;
  /// of another's as first heard (its region is in there). Null: not heard,
  /// as the phone was away or the packet too long for the RX log.
  BlobColumn get rawPacket => blob().nullable()();

  /// Own direct messages: pending, delivered, failed.
  TextColumn get deliveryStatus => text().nullable()();
  IntColumn get deliveryAttempt => integer().nullable()();
  IntColumn get deliveryMaxAttempts => integer().nullable()();
  TextColumn get deliveryPath => text().nullable()();
  IntColumn get deliveryHashSize => integer().nullable()();

  /// Own channel messages: see [EchoState]. Null: sent before it was watched.
  TextColumn get echoState => text().nullable()();

  /// The app sent it once more by itself.
  BoolColumn get autoResent => boolean().withDefault(const Constant(false))();
}

/// Every copy of a message the radio heard, with the way it came.
@DataClassName('CopyRow')
@TableIndex(name: 'copies_by_message', columns: {#message})
class Copies extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get message => integer().references(RadioMessages, #n, onDelete: KeyAction.cascade)();
  TextColumn get path => text()();
  IntColumn get hashSize => integer()();
  RealColumn get snr => real().nullable()();
  IntColumn get rssi => integer().nullable()();
  IntColumn get heardAt => integer()();
}

/// An own direct message that still waits for its answer. Survives a restart.
@DataClassName('DeliveryRow')
class Deliveries extends Table {
  IntColumn get message => integer().references(RadioMessages, #n, onDelete: KeyAction.cascade)();

  /// Attempts made so far, from 0.
  IntColumn get attempt => integer().withDefault(const Constant(0))();

  /// Unix milliseconds: when the next step is due if nothing came.
  IntColumn get dueAt => integer()();

  /// From this attempt on (from 0) the message floods: the contact's path is
  /// dropped before it. Null: never.
  IntColumn get floodFrom => integer().nullable()();

  /// The saved paths to try and from which attempt on, as they were at the first
  /// send: [PathLeg]s as JSON. Null: none.
  TextColumn get legs => text().map(const PathLegs()).nullable()();

  @override
  Set<Column> get primaryKey => {message};
}

/// Codes that acknowledge an own direct message, one per attempt. Kept after
/// "failed", so a late answer still counts.
@DataClassName('AckRow')
class Acks extends Table {
  IntColumn get code => integer()();
  IntColumn get message => integer().references(RadioMessages, #n, onDelete: KeyAction.cascade)();
  IntColumn get attempt => integer()();

  /// Unix milliseconds.
  IntColumn get sentAt => integer()();

  @override
  Set<Column> get primaryKey => {code};
}

/// Own messages the radio has not taken yet.
@DataClassName('RadioOutboxRow')
class RadioOutbox extends Table {
  @override
  String get tableName => 'outbox';

  TextColumn get clientId => text()();
  TextColumn get conversation => text()();
  TextColumn get body => text()();

  /// Unix milliseconds the user sent it (or tried it again).
  IntColumn get createdAt => integer()();

  /// See [OutboxState].
  TextColumn get state => text()();
  TextColumn get error => text().nullable()();

  @override
  Set<Column> get primaryKey => {clientId};
}

@DataClassName('ReadMarkerRow')
class ReadMarkers extends Table {
  TextColumn get conversation => text()();

  /// Read up to this message number and time.
  IntColumn get n => integer()();
  IntColumn get ts => integer()();

  @override
  Set<Column> get primaryKey => {conversation};
}

@DataClassName('RadioDraftRow')
class RadioDrafts extends Table {
  @override
  String get tableName => 'drafts';

  TextColumn get conversation => text()();
  TextColumn get body => text()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {conversation};
}

/// Senders blocked by name, for those with no contact.
@DataClassName('BlockedNameRow')
class BlockedNames extends Table {
  TextColumn get name => text()();

  /// Unix seconds.
  IntColumn get since => integer()();

  @override
  Set<Column> get primaryKey => {name};
}

/// Logins of the radio to other nodes. The row outlives a logout: the node still
/// remembers us. The password is in secure storage only.
@DataClassName('SessionRow')
class Sessions extends Table {
  TextColumn get publicKey => text()();

  /// See `NodeRole`. Null: not logged in.
  TextColumn get role => text().nullable()();

  /// Unix seconds of this phone.
  IntColumn get loginAt => integer().nullable()();

  /// The node's clock at the login.
  IntColumn get serverTs => integer().nullable()();

  /// The latest time the last login sent can carry, by the radio's clock: the
  /// node drops what carries an earlier one.
  IntColumn get floorTs => integer().nullable()();

  /// This phone's clock when something last came from the node.
  IntColumn get heardAt => integer().nullable()();

  /// A room may have stopped sending, or forgotten us: the radio was off since, or
  /// a post got no answer.
  BoolColumn get stale => boolean().withDefault(const Constant(false))();

  /// The user lets the app log in again by itself.
  BoolColumn get autoLogin => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {publicKey};
}

/// From attempt [from] on (from 0) a message goes by the saved path [path].
typedef PathLeg = ({int from, String path, int hashSize});

class PathLegs extends TypeConverter<List<PathLeg>, String> {
  const PathLegs();

  @override
  List<PathLeg> fromSql(String fromDb) => [
        for (final l in jsonDecode(fromDb) as List)
          (from: (l as Map)['from']! as int, path: l['path']! as String, hashSize: l['hashSize']! as int),
      ];

  @override
  String toSql(List<PathLeg> value) =>
      jsonEncode([for (final l in value) {'from': l.from, 'path': l.path, 'hashSize': l.hashSize}]);
}

abstract final class OutboxState {
  /// Waits for the radio. Surely not sent.
  static const waiting = 'waiting';

  /// Waited too long: only the user sends it now. Surely not sent.
  static const stalled = 'stalled';

  /// Given to the radio, no answer yet.
  static const taken = 'taken';

  /// No answer came: it may be on air.
  static const unknown = 'unknown';

  /// Refused. Surely not sent.
  static const failed = 'failed';
}

/// Whether a repeater was heard repeating an own channel message.
abstract final class EchoState {
  /// Nothing yet, and the radio is listened to.
  static const waiting = 'waiting';

  /// Sent once more, and listened for again.
  static const resent = 'resent';
  static const heard = 'heard';

  /// Listened to the end: nobody.
  static const failed = 'failed';

  /// Cannot be told: the link was lost meanwhile, or the radio does not report
  /// packets this long.
  static const unknown = 'unknown';
}

/// What makes two frames the same message: a direct message is repeated with
/// the sender's first timestamp, and one packet can come twice. Only the start
/// of the text counts, because a copy may arrive cut.
///
/// [author] tells the posts of a room apart, whose sender is the room itself.
String dedupKey(String conversation, int senderTs, int txtType, String text, {String? author}) {
  final b = utf8.encode(text);
  final start = b.length > 100 ? b.sublist(0, 100) : b;
  return '$conversation|$senderTs|$txtType|${author ?? ''}|${base64Encode(start)}';
}

/// A conversation as the list shows it.
typedef ConversationInfo = ({
  String id,
  String name,
  int? contactType,
  bool muted,
  bool favourite,
  String? notifyProfile,
  int unread,
  int readTs,
  String? lastText,
  String? lastSender,
  int? lastTs,
});

@DriftDatabase(tables: [
  Meta,
  Channels,
  RadioContacts,
  SavedPaths,
  Regions,
  RadioMessages,
  Copies,
  Deliveries,
  Acks,
  RadioOutbox,
  ReadMarkers,
  RadioDrafts,
  BlockedNames,
  Sessions,
])
class RadioDb extends _$RadioDb {
  RadioDb(super.e);

  /// The file of a radio under [dir]. Both isolates open it this way.
  factory RadioDb.open(Directory dir, String publicKey) =>
      RadioDb(NativeDatabase.createInBackground(fileOf(dir, publicKey), setup: prepareRadioDb));

  /// In this isolate, for tests.
  factory RadioDb.openHere(Directory dir, String publicKey) =>
      RadioDb(NativeDatabase(fileOf(dir, publicKey), setup: prepareRadioDb));

  static File fileOf(Directory dir, String publicKey) => File(p.join(dir.path, 'radio_$publicKey.sqlite'));

  /// The file and what SQLite keeps beside it.
  static Future<void> deleteFiles(Directory dir, String publicKey) async {
    for (final suffix in ['', '-wal', '-shm', '-journal']) {
      final f = File('${fileOf(dir, publicKey).path}$suffix');
      if (await f.exists()) await f.delete();
    }
  }

  @override
  int get schemaVersion => radioSchema.length;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        // prepareRadioDb has done it before drift looks.
        onCreate: (_) async => throw StateError('radio database was not prepared'),
        onUpgrade: (_, from, to) async => throw StateError('radio database at version $from'),
      );

  /// The other isolate changed [tables] (all when null): queries run again.
  void changedElsewhere([Iterable<String>? tables]) {
    final names = tables?.toSet();
    notifyUpdates({
      for (final t in allTables)
        if (names == null || names.contains(t.actualTableName)) TableUpdate.onTable(t),
    });
  }

  // ---- meta

  Future<String?> getMeta(String key) async =>
      (await (select(meta)..where((t) => t.key.equals(key))).getSingleOrNull())?.value;

  Future<int?> getMetaInt(String key) async => int.tryParse(await getMeta(key) ?? '');

  Future<void> setMeta(String key, Object? value) =>
      into(meta).insertOnConflictUpdate(MetaCompanion(key: Value(key), value: Value(value?.toString())));

  // ---- channels

  Future<List<ChannelRow>> channelRows() => select(channels).get();

  /// The channels of the radio by slot; the others keep their messages and
  /// lose their slot.
  Future<void> replaceChannelSlots(Map<int, ({String id, String name})> slots) => transaction(() async {
        await update(channels).write(const ChannelsCompanion(slot: Value(null)));
        // The same channel in two slots: the first one is used.
        for (final e in (slots.entries.toList()..sort((a, b) => b.key.compareTo(a.key)))) {
          await into(channels).insert(
            ChannelsCompanion.insert(channelId: e.value.id, name: e.value.name, slot: Value(e.key)),
            onConflict: DoUpdate((_) => ChannelsCompanion(name: Value(e.value.name), slot: Value(e.key))),
          );
        }
      });

  Future<ChannelRow?> channel(String channelId) =>
      (select(channels)..where((t) => t.channelId.equals(channelId))).getSingleOrNull();

  Future<void> setChannelFavourite(String channelId, bool on) =>
      (update(channels)..where((t) => t.channelId.equals(channelId))).write(ChannelsCompanion(favourite: Value(on)));

  /// Muted, by a profile, or (neither) every message.
  Future<void> setChannelNotify(String channelId, {required bool muted, String? profile}) =>
      (update(channels)..where((t) => t.channelId.equals(channelId)))
          .write(ChannelsCompanion(muted: Value(muted), notifyProfile: Value(profile)));

  /// Channels with [profile] go back to every message. Returns their ids.
  Future<List<String>> dropNotifyProfile(String profile) async => [
        for (final c in await (update(channels)..where((t) => t.notifyProfile.equals(profile)))
            .writeReturning(const ChannelsCompanion(notifyProfile: Value(null))))
          c.channelId,
      ];

  /// Its sends go into region [name]; null: the radio's default.
  Future<void> setChannelRegion(String channelId, String? name) =>
      (update(channels)..where((t) => t.channelId.equals(channelId))).write(ChannelsCompanion(region: Value(name)));

  /// The region of a channel about to be put on the radio. One that is there
  /// already keeps its own.
  Future<void> regionForNewChannel(String channelId, String name, String? region) => into(channels).insert(
        ChannelsCompanion.insert(channelId: channelId, name: name, region: Value(region)),
        onConflict: DoUpdate((_) => ChannelsCompanion(region: Value(region)), where: (t) => t.slot.isNull()),
      );

  // ---- regions

  Future<List<RegionRow>> regionRows() => (select(regions)..orderBy([(t) => OrderingTerm(expression: t.id)])).get();

  /// Adds a region and names it on the messages that came from it before.
  /// Null: it is there already.
  Future<RegionRow?> addRegion(String name) => transaction(() async {
        final row = await into(regions).insertReturningOrNull(RegionsCompanion.insert(name: name), mode: InsertMode.insertOrIgnore);
        if (row == null) return null;
        final key = regionKey(name);
        // Only packets with a code; the header byte says which have one.
        final rows = await customSelect(
          "SELECT n, raw_packet FROM messages WHERE region IS NULL AND substr(raw_packet, 1, 1) IN (X'14', X'08', X'17', X'0B')",
          readsFrom: {radioMessages},
        ).get();
        for (final r in rows) {
          if (!(MeshPacket.parse(r.read<Uint8List>('raw_packet'))?.isScopedTo(key) ?? false)) continue;
          await (update(radioMessages)..where((t) => t.n.equals(r.read<int>('n')))).write(RadioMessagesCompanion(region: Value(name)));
        }
        return row;
      });

  /// Null: done. Else why not: a channel of the radio sends into it, or it is
  /// the radio's default. Stored messages keep the name. A channel that is not
  /// on the radio any more forgets it.
  Future<String?> deleteRegion(int id) => transaction(() async {
        final r = await (select(regions)..where((t) => t.id.equals(id))).getSingleOrNull();
        if (r == null) return 'not_known';
        final users = await (select(channels)..where((t) => t.region.equals(r.name))).get();
        if (users.any((c) => c.slot != null)) return 'region_in_use';
        if (r.isDefault) return 'region_default';
        await (update(channels)..where((t) => t.region.equals(r.name))).write(const ChannelsCompanion(region: Value(null)));
        await (delete(regions)..where((t) => t.id.equals(id))).go();
        return null;
      });

  /// The radio's default is region [name] now; null: none, or one not known.
  Future<void> setDefaultRegion(String? name) => transaction(() async {
        await update(regions).write(const RegionsCompanion(isDefault: Value(false)));
        if (name == null) return;
        await addRegion(name);
        await (update(regions)..where((t) => t.name.equals(name))).write(const RegionsCompanion(isDefault: Value(true)));
      });

  /// The known region packet [raw] was sent into.
  Future<String?> regionOf(Uint8List raw) async {
    final p = MeshPacket.parse(raw);
    if (p?.transportCodes == null) return null;
    for (final r in await regionRows()) {
      if (p!.isScopedTo(regionKey(r.name))) return r.name;
    }
    return null;
  }

  /// The channel and everything said in it.
  Future<void> deleteChannel(String channelId) => transaction(() async {
        final c = 'c:$channelId';
        await (delete(radioMessages)..where((t) => t.conversation.equals(c))).go();
        await (delete(readMarkers)..where((t) => t.conversation.equals(c))).go();
        await (delete(radioDrafts)..where((t) => t.conversation.equals(c))).go();
        await (delete(radioOutbox)..where((t) => t.conversation.equals(c))).go();
        await (delete(channels)..where((t) => t.channelId.equals(channelId))).go();
      });

  // ---- blocked names

  Future<List<BlockedNameRow>> blockedNameRows() =>
      (select(blockedNames)..orderBy([(t) => OrderingTerm(expression: t.name.collate(Collate.noCase))])).get();

  Future<void> blockName(String name, int now) =>
      into(blockedNames).insert(BlockedNameRow(name: name, since: now), mode: InsertMode.insertOrIgnore);

  Future<void> unblockName(String name) => (delete(blockedNames)..where((t) => t.name.equals(name))).go();

  /// Blocked as a name, or as the contact who bears it.
  Future<bool> isNameBlocked(String name) async =>
      (await customSelect('SELECT 1 FROM ($_hiddenNames) WHERE name = ? LIMIT 1',
              variables: [Variable.withString(name)], readsFrom: {blockedNames, radioContacts})
          .get())
      .isNotEmpty;

  static const _hiddenNames = 'SELECT name FROM blocked_names UNION SELECT name FROM contacts WHERE blocked = 1';

  // ---- contacts

  /// The app's own marks. They live in columns the engine never writes, so the
  /// UI may set them itself, also without the radio.
  Future<void> setContactMarks(String publicKey,
          {bool? isProtected, bool? ignored, bool? blocked, bool? noAutoFlood, bool? muted}) =>
      (update(radioContacts)..where((t) => t.publicKey.equals(publicKey))).write(RadioContactsCompanion(
        isProtected: isProtected == null ? const Value.absent() : Value(isProtected),
        ignored: ignored == null ? const Value.absent() : Value(ignored),
        blocked: blocked == null ? const Value.absent() : Value(blocked),
        noAutoFlood: noAutoFlood == null ? const Value.absent() : Value(noAutoFlood),
        muted: muted == null ? const Value.absent() : Value(muted),
        // Hidden ones do not wait for anything.
        pending: ignored == true || blocked == true ? const Value(false) : const Value.absent(),
      ));

  Future<List<RadioContactRow>> blockedContactRows() => (select(radioContacts)
        ..where((t) => t.blocked.equals(true))
        ..orderBy([(t) => OrderingTerm(expression: t.name.collate(Collate.noCase))]))
      .get();

  Future<List<RadioContactRow>> pendingRows() => (select(radioContacts)
        ..where((t) => t.pending.equals(true) & t.onDevice.equals(false))
        ..orderBy([(t) => OrderingTerm(expression: t.lastSeen, mode: OrderingMode.desc)]))
      .get();

  /// Not to be asked about again until the node is heard once more.
  Future<void> dropPending(List<String> keys) => transaction(() async {
        for (final k in keys) {
          if ((await contact(k))?.isProtected ?? false) {
            await (update(radioContacts)..where((t) => t.publicKey.equals(k)))
                .write(const RadioContactsCompanion(pending: Value(false)));
            continue;
          }
          await (delete(radioContacts)
                ..where((t) => t.publicKey.equals(k) & t.pending.equals(true) & t.onDevice.equals(false)))
              .go();
        }
      });

  /// Contacts from elsewhere, for the phone. One that is there keeps its place
  /// and its marks; it takes a name and a position from a later advert (both
  /// times are the node's own clock), or a position it had none of.
  Future<({int added, int updated})> takeContacts(List<RadioContactsCompanion> rows) => transaction(() async {
        final old = {
          for (final r in await (select(radioContacts)..where((t) => t.publicKey.isIn([for (final c in rows) c.publicKey.value]))).get())
            r.publicKey: r,
        };
        final fresh = <RadioContactsCompanion>[];
        final changes = <String, RadioContactsCompanion>{};
        for (final c in rows) {
          final o = old[c.publicKey.value];
          if (o == null) {
            fresh.add(c.name.value.isEmpty ? c.copyWith(name: Value(c.publicKey.value.substring(0, 12))) : c);
            continue;
          }
          final later = (c.lastAdvert.value ?? 0) > (o.lastAdvert ?? 0);
          final placed = c.lat.value != null && (later || o.lat == null || (o.lat == 0 && o.lon == 0));
          final name = later && c.name.value.isNotEmpty ? c.name.value : o.name;
          // When this radio heard one it has stays its own word.
          final seen = !o.onDevice && (c.lastSeen.value ?? 0) > (o.lastSeen ?? 0) ? c.lastSeen.value : o.lastSeen;
          final lat = placed ? c.lat.value : o.lat, lon = placed ? c.lon.value : o.lon;
          if (name == o.name && lat == o.lat && lon == o.lon && seen == o.lastSeen && !later) continue;
          changes[o.publicKey] = RadioContactsCompanion(
            name: Value(name),
            lat: Value(lat),
            lon: Value(lon),
            lastSeen: Value(seen),
            lastAdvert: later ? c.lastAdvert : const Value.absent(),
          );
        }
        await batch((b) {
          b.insertAll(radioContacts, fresh);
          for (final e in changes.entries) {
            b.update(radioContacts, e.value, where: (t) => t.publicKey.equals(e.key));
          }
        });
        // Messages of a sender not known until now stand under a piece of its key.
        final unknown = {
          for (final r in await customSelect('''
            SELECT conversation AS c FROM messages WHERE conversation >= 'd:' AND conversation < 'd;' AND length(conversation) = 14
            UNION SELECT conversation FROM outbox WHERE conversation >= 'd:' AND conversation < 'd;' AND length(conversation) = 14
          ''', readsFrom: {radioMessages, radioOutbox}).get())
            r.read<String>('c').substring(2),
        };
        for (final c in fresh) {
          if (unknown.contains(c.publicKey.value.substring(0, 12))) await _relink(c.publicKey.value);
        }
        return (added: fresh.length, updated: changes.length);
      });

  /// Waiting nodes become contacts of the phone; the radio does not have them.
  Future<void> keepPending(List<String> keys) => transaction(() async {
        for (final k in keys) {
          await (update(radioContacts)
                ..where((t) => t.publicKey.equals(k) & t.pending.equals(true) & t.onDevice.equals(false)))
              .write(const RadioContactsCompanion(pending: Value(false)));
        }
      });

  Future<void> deleteContactRow(String publicKey) => transaction(() async {
        final gone =
            await (delete(radioContacts)..where((t) => t.publicKey.equals(publicKey) & t.onDevice.equals(false))).go();
        if (gone == 0) return;
        await (delete(savedPaths)..where((t) => t.publicKey.equals(publicKey))).go();
        await (delete(sessions)..where((t) => t.publicKey.equals(publicKey))).go();
        // It may hold a position.
        await (delete(meta)..where((t) => t.key.equals(telemetryMeta(publicKey)))).go();
      });

  Future<void> deleteContactRows(List<String> publicKeys) => transaction(() async {
        for (final k in publicKeys) {
          await deleteContactRow(k);
        }
      });

  /// A node heard that the radio did not take. [autoIgnore]: a new one is
  /// ignored instead of waiting. Keeps the marks of a known one.
  Future<void> putHeard(RadioContactsCompanion c, {required bool autoIgnore}) => transaction(() async {
        final old = await contact(c.publicKey.value);
        // One the user knows stays among the contacts, as it was marked.
        final asks = old == null || old.pending;
        final row = c.copyWith(
          onDevice: const Value(false),
          pending: asks ? Value(!autoIgnore) : const Value.absent(),
          ignored: asks && autoIgnore ? const Value(true) : const Value.absent(),
        );
        await into(radioContacts).insert(row, onConflict: DoUpdate((_) => row.copyWith(firstSeen: const Value.absent(), flags: const Value.absent())));
        await _relink(c.publicKey.value);
      });

  Future<RadioContactRow?> contact(String publicKey) =>
      (select(radioContacts)..where((t) => t.publicKey.equals(publicKey))).getSingleOrNull();

  Stream<List<RadioContactRow>> watchContactRows() =>
      (select(radioContacts)..orderBy([(t) => OrderingTerm(expression: t.name.collate(Collate.noCase))])).watch();

  Stream<RadioContactRow?> watchContactRow(String publicKey) =>
      (select(radioContacts)..where((t) => t.publicKey.equals(publicKey))).watchSingleOrNull();

  /// The one contact whose key starts with [prefix]; null for none or several.
  Future<RadioContactRow?> contactByPrefix(String prefix) async {
    final rows = await (select(radioContacts)
          ..where((t) => t.publicKey.like('$prefix%'))
          ..limit(2))
        .get();
    return rows.length == 1 ? rows.single : null;
  }

  /// What the radio says of a contact; the app's own marks stay. Messages
  /// stored under its key prefix move to it.
  Future<void> putContact(RadioContactsCompanion c) => transaction(() async {
        // The change time of an own edit is not a time it was heard.
        if (c.lastMod.present && c.lastMod.value != null && (await contact(c.publicKey.value))?.editedMod == c.lastMod.value) {
          c = c.copyWith(lastMod: const Value.absent());
        }
        await into(radioContacts).insert(c, onConflict: DoUpdate((_) => c.copyWith(firstSeen: const Value.absent())));
        await _relink(c.publicKey.value);
      });

  Future<void> _relink(String publicKey) async {
    final from = 'd:${publicKey.substring(0, 12)}', to = 'd:$publicKey';
    await (update(radioOutbox)..where((t) => t.conversation.equals(from)))
        .write(RadioOutboxCompanion(conversation: Value(to)));
    final rows = await (select(radioMessages)..where((t) => t.conversation.equals(from))).get();
    if (rows.isEmpty) return;
    for (final r in rows) {
      final key = to + r.dedup.substring(from.length);
      final there = await (select(radioMessages)..where((t) => t.dedup.equals(key))).getSingleOrNull();
      if (there != null) {
        await (delete(radioMessages)..where((t) => t.n.equals(r.n))).go();
      } else {
        await (update(radioMessages)..where((t) => t.n.equals(r.n)))
            .write(RadioMessagesCompanion(conversation: Value(to), dedup: Value(key)));
      }
    }
    final marker = await (select(readMarkers)..where((t) => t.conversation.equals(from))).getSingleOrNull();
    if (marker != null) {
      await markRead(to, marker.n, marker.ts);
      await (delete(readMarkers)..where((t) => t.conversation.equals(from))).go();
    }
    final draft = await (select(radioDrafts)..where((t) => t.conversation.equals(from))).getSingleOrNull();
    if (draft != null) {
      await into(radioDrafts).insert(draft.copyWith(conversation: to), mode: InsertMode.insertOrIgnore);
      await (delete(radioDrafts)..where((t) => t.conversation.equals(from))).go();
    }
  }

  /// The radio has no path to it any more.
  Future<void> clearPath(String publicKey) => (update(radioContacts)..where((t) => t.publicKey.equals(publicKey)))
      .write(const RadioContactsCompanion(path: Value(null), hops: Value(null), hashSize: Value(null)));

  // ---- saved paths

  /// In the order they are tried, but for the primary one, which goes first.
  Future<List<SavedPathRow>> savedPathRows(String publicKey) => (select(savedPaths)
        ..where((t) => t.publicKey.equals(publicKey))
        ..orderBy([(t) => OrderingTerm(expression: t.sort), (t) => OrderingTerm(expression: t.id)]))
      .get();

  /// The one put back after the retries; the first one when none is marked.
  Future<SavedPathRow?> primaryPath(String publicKey) async {
    final all = await savedPathRows(publicKey);
    return all.where((p) => p.isPrimary).firstOrNull ?? all.firstOrNull;
  }

  /// False: the contact has it already.
  Future<bool> addSavedPath(String publicKey, String path, int hashSize, {String label = '', bool primary = false}) =>
      transaction(() async {
        final all = await savedPathRows(publicKey);
        if (all.any((p) => p.path == path && p.hashSize == hashSize)) return false;
        if (primary) await _noPrimary(publicKey);
        await into(savedPaths).insert(SavedPathsCompanion.insert(
            publicKey: publicKey,
            path: path,
            hashSize: hashSize,
            label: Value(label),
            isPrimary: Value(primary),
            sort: Value(all.isEmpty ? 0 : all.last.sort + 1)));
        return true;
      });

  Future<void> _noPrimary(String publicKey) => (update(savedPaths)..where((t) => t.publicKey.equals(publicKey)))
      .write(const SavedPathsCompanion(isPrimary: Value(false)));

  /// False: the contact has no such path.
  Future<bool> setPrimaryPath(String publicKey, int id) => transaction(() async {
        if (!(await savedPathRows(publicKey)).any((p) => p.id == id)) return false;
        await _noPrimary(publicKey);
        await (update(savedPaths)..where((t) => t.id.equals(id))).write(const SavedPathsCompanion(isPrimary: Value(true)));
        return true;
      });

  Future<bool> deleteSavedPath(String publicKey, int id) async =>
      await (delete(savedPaths)..where((t) => t.id.equals(id) & t.publicKey.equals(publicKey))).go() > 0;

  Future<void> setPathTried(String publicKey, bool on) =>
      (update(radioContacts)..where((t) => t.publicKey.equals(publicKey))).write(RadioContactsCompanion(pathTried: Value(on)));

  /// Messages under way to the contact change its path no more.
  Future<void> dropPathPlans(String publicKey) => (update(deliveries)
        ..where((t) => t.message.isInQuery(selectOnly(radioMessages)
          ..addColumns([radioMessages.n])
          ..where(radioMessages.conversation.equals('d:$publicKey')))))
      .write(const DeliveriesCompanion(legs: Value(null), floodFrom: Value(null)));

  /// Contacts whose path the retries changed, and no message needs it so any more.
  Future<List<String>> pathsToPutBack() async => [
        for (final r in await customSelect(
          '''
          SELECT public_key FROM contacts c WHERE path_tried = 1 AND NOT EXISTS (
            SELECT 1 FROM deliveries d JOIN messages m ON m.n = d.message
             WHERE m.conversation = 'd:' || c.public_key
               AND (d.attempt >= d.flood_from OR d.attempt >= json_extract(d.legs, '\$[0].from')))
          ''',
          readsFrom: {radioContacts, deliveries, radioMessages},
        ).get())
          r.read<String>('public_key'),
      ];

  Future<Set<String>> keysOnDevice() async {
    final q = selectOnly(radioContacts)
      ..addColumns([radioContacts.publicKey])
      ..where(radioContacts.onDevice.equals(true));
    return {for (final r in await q.get()) r.read(radioContacts.publicKey)!};
  }

  Future<List<RadioContactRow>> onDeviceRows() =>
      (select(radioContacts)..where((t) => t.onDevice.equals(true))).get();

  /// On the radio, or known to the phone; not those that wait for an answer.
  Future<List<RadioContactRow>> knownContactRows() =>
      (select(radioContacts)..where((t) => t.onDevice.equals(true) | t.pending.equals(false))).get();

  /// Keys of contacts written with, or about to be.
  Future<Set<String>> contactsWithMessages() async => {
        for (final r in await customSelect(
          '''
          SELECT DISTINCT substr(conversation, 3) AS k FROM messages WHERE conversation >= 'd:' AND conversation < 'd;'
          UNION SELECT substr(conversation, 3) FROM outbox WHERE conversation >= 'd:' AND conversation < 'd;'
          ''',
          readsFrom: {radioMessages, radioOutbox},
        ).get())
          r.read<String>('k'),
      };

  Future<List<SavedPathRow>> allSavedPaths() => select(savedPaths).get();

  Future<void> setOffDevice(String publicKey) => (update(radioContacts)..where((t) => t.publicKey.equals(publicKey)))
      .write(const RadioContactsCompanion(onDevice: Value(false)));

  // ---- sessions

  Future<SessionRow?> session(String publicKey) =>
      (select(sessions)..where((t) => t.publicKey.equals(publicKey))).getSingleOrNull();

  Future<List<SessionRow>> sessionRows() => select(sessions).get();

  Future<bool> hasSessions() async =>
      (await (select(sessions)
                ..where((t) => t.role.isNotNull())
                ..limit(1))
              .get())
          .isNotEmpty;

  /// Only the engine writes this, [sessionHeard] and [staleSessions].
  Future<void> loggedIn(String publicKey, {required String role, required int at, int? serverTs}) {
    final row = SessionsCompanion.insert(
      publicKey: publicKey,
      role: Value(role),
      loginAt: Value(at),
      serverTs: Value(serverTs),
      heardAt: Value(at),
      stale: const Value(false),
    );
    return into(sessions).insert(row, onConflict: DoUpdate((_) => row));
  }

  /// The node may have seen this time from us.
  Future<void> raiseFloor(String publicKey, int ts) => transaction(() async {
        if (((await session(publicKey))?.floorTs ?? 0) >= ts) return;
        final row = SessionsCompanion.insert(publicKey: publicKey, floorTs: Value(ts));
        await into(sessions).insert(row, onConflict: DoUpdate((_) => row));
      });

  Future<void> sessionHeard(String publicKey, int at) =>
      (update(sessions)..where((t) => t.publicKey.equals(publicKey) & t.role.isNotNull()))
          .write(SessionsCompanion(heardAt: Value(at), stale: const Value(false)));

  /// Nodes last heard before [time] may have given us up. How many are new.
  Future<int> staleSessions(int time) => (update(sessions)
        ..where((t) =>
            t.role.isNotNull() &
            t.stale.equals(false) &
            _isRoom(t) &
            coalesce([t.heardAt, t.loginAt]).isSmallerThanValue(time)))
      .write(const SessionsCompanion(stale: Value(true)));

  /// Nothing came from the room since [sent], when a post went out. False: there
  /// is no login, something came, or it was marked already.
  Future<bool> staleSession(String publicKey, int sent) async =>
      await (update(sessions)
                ..where((t) =>
                    t.publicKey.equals(publicKey) &
                    t.role.isNotNull() &
                    t.stale.equals(false) &
                    _isRoom(t) &
                    t.heardAt.isSmallerOrEqualValue(sent)))
              .write(const SessionsCompanion(stale: Value(true))) >
          0;

  /// Only a room sends by itself; a repeater waits for our questions.
  Expression<bool> _isRoom($SessionsTable t) => t.publicKey.isInQuery(selectOnly(radioContacts)
    ..addColumns([radioContacts.publicKey])
    ..where(radioContacts.type.equals(3)));

  Future<void> endSession(String publicKey) => (update(sessions)..where((t) => t.publicKey.equals(publicKey))).write(
      const SessionsCompanion(role: Value(null), loginAt: Value(null), stale: Value(false), autoLogin: Value(false)));

  Future<void> setAutoLogin(String publicKey, bool on) {
    final row = SessionsCompanion.insert(publicKey: publicKey, autoLogin: Value(on));
    return into(sessions).insert(row, onConflict: DoUpdate((_) => row));
  }

  Future<List<RadioContactRow>> roomRows() => (select(radioContacts)
        ..where((t) => t.type.equals(3) & t.onDevice.equals(true) & t.blocked.equals(false))
        ..orderBy([(t) => OrderingTerm(expression: t.name.collate(Collate.noCase))]))
      .get();

  Future<List<RadioContactRow>> repeaterRows() =>
      (select(radioContacts)..where((t) => t.type.equals(2) & t.blocked.equals(false))).get();

  /// Of the rooms on the radio, the longest unheard first.
  Future<List<SessionRow>> autoLoginSessions() async {
    final rooms = {for (final r in await roomRows()) r.publicKey};
    return (await (select(sessions)
              ..where((t) => t.autoLogin.equals(true))
              ..orderBy([(t) => OrderingTerm(expression: t.heardAt)]))
            .get())
        .where((s) => rooms.contains(s.publicKey))
        .toList();
  }

  // ---- messages

  /// Stores a message unless it is there already. Null: it was. A whole copy
  /// replaces the text of a cut one.
  Future<RadioMessageRow?> storeMessage(RadioMessagesCompanion m) => transaction(() async {
        final old = await (select(radioMessages)..where((t) => t.dedup.equals(m.dedup.value))).getSingleOrNull();
        if (old == null) return into(radioMessages).insertReturning(m);
        if (old.cut && utf8.encode(m.body.value).length > utf8.encode(old.body).length) {
          await (update(radioMessages)..where((t) => t.n.equals(old.n)))
              .write(RadioMessagesCompanion(body: m.body, cut: m.cut));
        }
        return null;
      });

  Future<RadioMessageRow?> message(int n) =>
      (select(radioMessages)..where((t) => t.n.equals(n))).getSingleOrNull();

  /// Oldest first.
  /// Without those of blocked senders; they come back when unblocked.
  /// With the number of copies heard of each. The newest [limit]: it is read
  /// again at every change. The packets of others stay out.
  Stream<List<(RadioMessageRow, int)>> watchMessageRows(String conversation, {required int limit}) => customSelect(
        'SELECT $_listColumns, (SELECT COUNT(*) FROM copies c WHERE c.message = m.n) AS heard '
        'FROM messages m WHERE conversation = ? AND NOT ($_hidden) ORDER BY ts DESC, n DESC LIMIT ?',
        variables: [Variable.withString(conversation), Variable.withInt(limit)],
        readsFrom: {radioMessages, radioContacts, blockedNames, copies},
      ).watch().map((rows) => [for (final r in rows.reversed) (radioMessages.map(r.data), r.read<int>('heard'))]);

  late final _listColumns = [
    for (final c in radioMessages.$columns)
      c.name == radioMessages.rawPacket.name
          ? 'CASE WHEN m.own = 1 THEN m.raw_packet END AS raw_packet'
          : 'm."${c.name}"',
  ].join(', ');

  /// How many messages a conversation has, from message [n] on when given.
  Future<int> messageCount(String conversation, {int? from}) async => (await customSelect(
        'SELECT COUNT(*) AS c FROM messages m WHERE conversation = ?'
        '${from == null ? '' : ' AND (ts, n) >= (SELECT ts, n FROM messages WHERE n = ?)'}',
        variables: [Variable.withString(conversation), if (from != null) Variable.withInt(from)],
      ).getSingle())
          .read<int>('c');

  Future<int> unreadCount(String conversation) async => (await customSelect(
        'SELECT COUNT(*) AS c FROM messages m WHERE conversation = ? AND own = 0 '
        'AND n > COALESCE((SELECT r.n FROM read_markers r WHERE r.conversation = m.conversation), 0)',
        variables: [Variable.withString(conversation)],
      ).getSingle())
          .read<int>('c');

  /// A conversation the chats list does not show either.
  static const _hiddenChat =
      "EXISTS (SELECT 1 FROM contacts h WHERE h.blocked = 1 AND m.conversation = 'd:' || h.public_key)";

  /// Messages that match [expression], the last stored first, from below number
  /// [before]. With the text as the index has it, matches between [open] and
  /// [close]. Walks the index backwards, so a common word costs no more than a
  /// rare one.
  Future<List<(RadioMessageRow, String)>> searchMessages(String expression,
          {String? conversation, int? before, required int limit, required String open, required String close}) async =>
      [
        for (final r in await customSelect(
          '''
          SELECT m.*, highlight(messages_fts, 0, ?, ?) AS marked
            FROM messages_fts CROSS JOIN messages m ON m.n = messages_fts.rowid
           WHERE messages_fts MATCH ?
             ${before == null ? '' : 'AND messages_fts.rowid < ?'}
             ${conversation == null ? '' : 'AND m.conversation = ?'}
             AND NOT ($_hidden) AND NOT $_hiddenChat
           ORDER BY messages_fts.rowid DESC LIMIT ?
          ''',
          variables: [
            Variable.withString(open),
            Variable.withString(close),
            Variable.withString(expression),
            if (before != null) Variable.withInt(before),
            if (conversation != null) Variable.withString(conversation),
            Variable.withInt(limit),
          ],
          readsFrom: {radioMessages, radioContacts, blockedNames},
        ).get())
          (radioMessages.map(r.data), r.read<String>('marked')),
      ];

  /// The newest unread messages of a conversation, no more than a server looks
  /// at when it counts those that ask for attention.
  Future<List<({String? sender, String body})>> unreadTexts(String conversation) async => [
        for (final r in await customSelect(
          '''
          SELECT sender, body FROM messages m
           WHERE conversation = ? AND own = 0 AND NOT ($_hidden)
             AND n > COALESCE((SELECT r.n FROM read_markers r WHERE r.conversation = m.conversation), 0)
           ORDER BY n DESC LIMIT 500
          ''',
          variables: [Variable.withString(conversation)],
          readsFrom: {radioMessages, radioContacts, blockedNames, readMarkers},
        ).get())
          (sender: r.read<String?>('sender'), body: r.read<String>('body')),
      ];

  // ---- copies heard

  /// In the order heard.
  Future<List<CopyRow>> copyRows(int message) => (select(copies)
        ..where((t) => t.message.equals(message))
        ..orderBy([(t) => OrderingTerm(expression: t.id)]))
      .get();

  /// Stores copies with the message of packet [hash]; [raw] is the first of
  /// them, whole. Null: no such message (yet).
  Future<RadioMessageRow?> storeCopies(String hash, Uint8List raw,
          List<({String path, int hashSize, double snr, int rssi, int at})> heard) =>
      transaction(() async {
        final m = await (select(radioMessages)
              ..where((t) => t.packetHash.equals(hash))
              ..limit(1))
            .getSingleOrNull();
        if (m == null) return null;
        for (final c in heard) {
          await into(copies).insert(CopiesCompanion.insert(
              message: m.n, path: c.path, hashSize: c.hashSize, snr: Value(c.snr), rssi: Value(c.rssi), heardAt: c.at));
        }
        if (!m.own && m.rawPacket == null) {
          await (update(radioMessages)..where((t) => t.n.equals(m.n)))
              .write(RadioMessagesCompanion(rawPacket: Value(raw), region: Value(await regionOf(raw))));
        }
        if (m.own && m.echoState != null) await setEchoState(m.n, EchoState.heard);
        return m;
      });

  // ---- was an own channel message repeated

  /// False: it was not in one of [from] (any but "heard" when null).
  Future<bool> setEchoState(int message, String state, {Set<String>? from, bool auto = false}) async =>
      await (update(radioMessages)
                ..where((t) =>
                    t.n.equals(message) &
                    (from == null
                        ? t.echoState.isNull() | t.echoState.equals(EchoState.heard).not()
                        : t.echoState.isIn(from))))
              .write(RadioMessagesCompanion(
                  echoState: Value(state), autoResent: auto ? const Value(true) : const Value.absent())) >
          0;

  static const _listening = [EchoState.waiting, EchoState.resent];

  /// Nobody listened for a while: what was still open cannot be told any more.
  /// [messages] null: all of them.
  Future<void> loseEchoChecks([Iterable<int>? messages]) => (update(radioMessages)
        ..where((t) =>
            (messages == null ? t.own.equals(true) : t.n.isIn(messages)) & t.echoState.isIn(_listening)))
      .write(const RadioMessagesCompanion(echoState: Value(EchoState.unknown)));

  /// Message m comes from someone blocked.
  static const _hidden = '''
    m.own = 0 AND (CASE WHEN m.conversation < 'd:'
      THEN m.sender IN ($_hiddenNames)
      ELSE EXISTS (SELECT 1 FROM contacts b WHERE b.blocked = 1 AND b.public_key = substr(m.conversation, 3)) END) IS 1
  ''';

  /// The newest sender's timestamp among own messages of a conversation.
  Future<int> lastOwnSenderTs(String conversation) async {
    final m = radioMessages.senderTs.max();
    final q = selectOnly(radioMessages)
      ..addColumns([m])
      ..where(radioMessages.conversation.equals(conversation) & radioMessages.own.equals(true));
    return (await q.getSingle()).read(m) ?? 0;
  }

  /// Channels of the radio and every conversation with messages.
  /// [Meta] too: the radio's name decides which messages mention it. [Sessions]
  /// too: the list of rooms is read again with this one.
  Selectable<ConversationInfo> conversationInfos() => customSelect(
        '''
        WITH conv AS (
          SELECT 'c:' || channel_id AS id, name, NULL AS type, muted, favourite, notify_profile
            FROM channels c
           WHERE slot IS NOT NULL OR EXISTS (SELECT 1 FROM messages m WHERE m.conversation = 'c:' || c.channel_id)
          UNION ALL
          SELECT d.id, COALESCE(k.name, substr(d.id, 3, 12)), COALESCE(k.type, 1), COALESCE(k.muted, 0), COALESCE(k.flags, 0) & 1, NULL
            FROM (SELECT DISTINCT conversation AS id FROM messages WHERE conversation >= 'd:' AND conversation < 'd;') d
            LEFT JOIN contacts k ON k.public_key = substr(d.id, 3)
           WHERE COALESCE(k.blocked, 0) = 0
        )
        SELECT conv.*, COALESCE(r.ts, 0) AS read_ts, l.body, l.sender, l.ts AS last_ts,
               (SELECT COUNT(*) FROM messages m
                 WHERE m.conversation = conv.id AND m.n > COALESCE(r.n, 0) AND m.own = 0 AND NOT ($_hidden)) AS unread
          FROM conv
          LEFT JOIN read_markers r ON r.conversation = conv.id
          LEFT JOIN messages l ON l.n =
               (SELECT n FROM messages m WHERE m.conversation = conv.id AND NOT ($_hidden) ORDER BY m.ts DESC, m.n DESC LIMIT 1)
         ORDER BY l.ts IS NULL, l.ts DESC, conv.name COLLATE NOCASE
        ''',
        readsFrom: {meta, channels, radioMessages, radioContacts, readMarkers, blockedNames, sessions},
      ).map((r) => (
            id: r.read<String>('id'),
            name: r.read<String>('name'),
            contactType: r.read<int?>('type'),
            muted: r.read<bool>('muted'),
            favourite: r.read<bool>('favourite'),
            notifyProfile: r.read<String?>('notify_profile'),
            unread: r.read<int>('unread'),
            readTs: r.read<int>('read_ts'),
            lastText: r.read<String?>('body'),
            lastSender: r.read<String?>('sender'),
            lastTs: r.read<int?>('last_ts'),
          ));

  /// Markers only move forward.
  Future<void> markRead(String conversation, int n, int ts) => into(readMarkers).insert(
        ReadMarkersCompanion.insert(conversation: conversation, n: n, ts: ts),
        onConflict: DoUpdate.withExcluded((old, e) => ReadMarkersCompanion.custom(n: e.n, ts: e.ts),
            where: (old, e) => old.n.isSmallerThan(e.n)),
      );

  /// Marks read everything the screen shows up to a message: it sorts by time
  /// and number, and a later number can carry an earlier time. [n] null: up
  /// to [ts], whole.
  Future<void> markReadUpTo(String conversation, int ts, {int? n}) async {
    final topN = radioMessages.n.max(), topTs = radioMessages.ts.max();
    final shown = n == null
        ? radioMessages.ts.isSmallerOrEqualValue(ts)
        : radioMessages.ts.isSmallerThanValue(ts) |
            (radioMessages.ts.equals(ts) & radioMessages.n.isSmallerOrEqualValue(n));
    final q = selectOnly(radioMessages)
      ..addColumns([topN, topTs])
      ..where(radioMessages.conversation.equals(conversation) & shown);
    final r = await q.getSingle();
    final last = r.read(topN);
    if (last != null) await markRead(conversation, last, r.read(topTs)!);
  }

  // ---- outbox

  Stream<List<RadioOutboxRow>> watchOutbox(String conversation) => (select(radioOutbox)
        ..where((t) => t.conversation.equals(conversation))
        ..orderBy([(t) => OrderingTerm(expression: t.createdAt)]))
      .watch();

  Future<List<RadioOutboxRow>> outboxIn(String state) => (select(radioOutbox)
        ..where((t) => t.state.equals(state))
        ..orderBy([(t) => OrderingTerm(expression: t.createdAt)]))
      .get();

  /// Moves a row on only if it is still in one of [from]: both isolates write
  /// here. False: the other one was first.
  Future<bool> moveOutbox(String clientId, {required Set<String> from, required String to, String? error, int? createdAt}) async =>
      await (update(radioOutbox)..where((t) => t.clientId.equals(clientId) & t.state.isIn(from))).write(
          RadioOutboxCompanion(
              state: Value(to),
              error: Value(error),
              createdAt: createdAt == null ? const Value.absent() : Value(createdAt))) >
      0;

  /// The radio took it: the message replaces the outbox row. For a direct
  /// message [ack] and [dueAt] start its delivery.
  /// [floodFrom], [legs]: see [Deliveries].
  Future<RadioMessageRow> confirmSent(String clientId, RadioMessagesCompanion m,
          {int? ack, int? dueAt, int? floodFrom, List<PathLeg> legs = const [], required int now}) =>
      transaction(() async {
        await (delete(radioOutbox)..where((t) => t.clientId.equals(clientId))).go();
        final row = await into(radioMessages).insertReturning(m);
        if (ack != null && dueAt != null) {
          await into(acks).insertOnConflictUpdate(AckRow(code: ack, message: row.n, attempt: 0, sentAt: now));
          await into(deliveries).insertOnConflictUpdate(DeliveriesCompanion.insert(
              message: Value(row.n), dueAt: dueAt, floodFrom: Value(floodFrom), legs: Value(legs.isEmpty ? null : legs)));
        }
        return row;
      });

  // ---- deliveries

  /// The answer to an own direct message. Null: the code is not known (yet).
  Future<int?> confirmDelivery(int code) => transaction(() async {
        final a = await (select(acks)..where((t) => t.code.equals(code))).getSingleOrNull();
        if (a == null) return null;
        await (update(radioMessages)..where((t) => t.n.equals(a.message))).write(RadioMessagesCompanion(
            deliveryStatus: const Value('delivered'), deliveryAttempt: Value(a.attempt + 1)));
        await (delete(deliveries)..where((t) => t.message.equals(a.message))).go();
        return a.message;
      });

  Future<DeliveryRow?> delivery(int message) =>
      (select(deliveries)..where((t) => t.message.equals(message))).getSingleOrNull();

  /// The message went out once more, as [attempt] (from 0). False: it was
  /// delivered or given up meanwhile; the [ack] is kept all the same, as the
  /// answer may still come.
  Future<bool> nextAttempt(int message,
          {required int attempt, required int ack, required int dueAt, required int now, String? path, int? hashSize}) =>
      transaction(() async {
        await into(acks).insertOnConflictUpdate(AckRow(code: ack, message: message, attempt: attempt, sentAt: now));
        final open = await (update(deliveries)..where((t) => t.message.equals(message)))
            .write(DeliveriesCompanion(attempt: Value(attempt), dueAt: Value(dueAt)));
        if (open == 0) return false;
        await (update(radioMessages)..where((t) => t.n.equals(message))).write(RadioMessagesCompanion(
            deliveryAttempt: Value(attempt + 1), deliveryPath: Value(path), deliveryHashSize: Value(hashSize)));
        return true;
      });

  Future<List<DeliveryRow>> openDeliveries() =>
      (select(deliveries)..orderBy([(t) => OrderingTerm(expression: t.dueAt)])).get();

  /// Own messages of a conversation that still wait for their answer. [until]:
  /// only those stamped up to then.
  Future<List<int>> openDeliveriesOf(String conversation, {int? until}) async {
    final q = selectOnly(deliveries).join([innerJoin(radioMessages, radioMessages.n.equalsExp(deliveries.message))])
      ..addColumns([deliveries.message])
      ..where(radioMessages.conversation.equals(conversation));
    if (until != null) q.where(radioMessages.senderTs.isSmallerOrEqualValue(until));
    return [for (final r in await q.get()) r.read(deliveries.message)!];
  }

  /// False: nothing was open any more.
  Future<bool> failDelivery(int message) => transaction(() async {
        await (update(radioMessages)..where((t) => t.n.equals(message) & t.deliveryStatus.equals('pending')))
            .write(const RadioMessagesCompanion(deliveryStatus: Value('failed')));
        return await (delete(deliveries)..where((t) => t.message.equals(message))).go() > 0;
      });

  // ---- drafts

  Future<String?> draft(String conversation) async =>
      (await (select(radioDrafts)..where((t) => t.conversation.equals(conversation))).getSingleOrNull())?.body;

  Future<void> setDraft(String conversation, String body) async {
    if (body.trim().isEmpty) {
      await (delete(radioDrafts)..where((t) => t.conversation.equals(conversation))).go();
      return;
    }
    await into(radioDrafts).insertOnConflictUpdate(RadioDraftRow(
        conversation: conversation, body: body, updatedAt: DateTime.now().millisecondsSinceEpoch));
  }

  Stream<Map<String, String>> watchDrafts() =>
      select(radioDrafts).watch().map((rows) => {for (final r in rows) r.conversation: r.body});
}
