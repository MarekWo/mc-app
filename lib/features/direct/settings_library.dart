// Settings that belong to the phone and not to one radio: packet analyzers,
// notification profiles and MQTT brokers, shared by every radio the app talks to directly. Each
// part is the user's own or a copy of a paired server's (library_sync.dart). A
// small file beside config.json. Only the UI writes it; the service reads it
// again whenever a message needs a profile.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:path/path.dart' as p;

import '../../core/backend/mesh_backend.dart';

/// What can come from a server, each on its own.
enum LibraryKind { analyzers, profiles, regions, brokers }

/// Where a part of the library is copied from.
class LibrarySource {
  const LibrarySource({required this.serverId, required this.serverName, required this.at});

  /// The app's id of the paired server.
  final String serverId;
  final String serverName;

  /// Unix seconds of the last copy.
  final int at;
}

/// An MQTT broker for the observer. Its password is in the secure storage.
class LibraryBroker {
  const LibraryBroker({
    required this.id,
    required this.name,
    this.preset,
    this.host = '',
    this.port = 1883,
    this.username = '',
    this.useTls = false,
    this.tlsVerify = true,
    this.isDisabled = false,
    this.wantsPassword = false,
  });

  /// From a server's list.
  LibraryBroker.of(ObserverBrokerInfo b)
      : this(
          id: b.id,
          name: b.name,
          preset: b.preset,
          host: b.host,
          port: b.port ?? 1883,
          username: b.username,
          useTls: b.useTls,
          tlsVerify: b.tlsVerify,
          isDisabled: b.isDisabled,
          wantsPassword: b.preset == null && b.hasPassword,
        );

  final int id;
  final String name;

  /// Set: the rest up to [tlsVerify] is that of the preset.
  final String? preset;
  final String host;
  final int port;
  final String username;
  final bool useTls, tlsVerify;

  /// Off, unless a radio has it switched on for itself.
  final bool isDisabled;

  /// The server has a password for it, which it does not give out.
  final bool wantsPassword;

  /// What it is told apart by, whatever its id and its list.
  String get key => preset != null ? 'preset:$preset' : '${host.toLowerCase()}:$port/$username';

  Map<String, Object?> toJson() => {
        'id': id,
        'name': name,
        'preset': ?preset,
        'host': host,
        'port': port,
        if (username.isNotEmpty) 'username': username,
        if (useTls) 'tls': true,
        if (!tlsVerify) 'anyCertificate': true,
        if (isDisabled) 'disabled': true,
        if (wantsPassword) 'wantsPassword': true,
      };

  static LibraryBroker? fromJson(Object? j) => switch (j) {
        {'id': final int id, 'name': final String name, 'host': final String host, 'port': final int port} => LibraryBroker(
            id: id,
            name: name,
            host: host,
            port: port,
            preset: j['preset'] is String ? j['preset'] as String : null,
            username: j['username'] is String ? j['username'] as String : '',
            useTls: j['tls'] == true,
            tlsVerify: j['anyCertificate'] != true,
            isDisabled: j['disabled'] == true,
            wantsPassword: j['wantsPassword'] == true,
          ),
        _ => null,
      };
}

/// What a server answered for one [LibraryKind]; the others are null.
class LibraryCopy {
  const LibraryCopy({this.analyzers, this.profiles, this.regions, this.brokers});
  final List<AnalyzerInfo>? analyzers;
  final List<NotifyProfile>? profiles;
  final List<String>? regions;
  final List<LibraryBroker>? brokers;
}

class LibraryData {
  const LibraryData(
      {this.analyzers = const [],
      this.profiles = const [],
      this.nextAnalyzer = 1,
      this.regions = const [],
      this.brokers = const [],
      this.nextBroker = 1,
      this.sources = const {}});

  /// What a phone starts with. Later ones (B21) go at the end, with
  /// [presetsVersion] one higher: [_withNewPresets] gives them to phones that
  /// have a library already.
  static const initial = LibraryData(analyzers: [
    AnalyzerInfo(
        id: 1, name: 'Letsmesh Analyzer', urlTemplate: 'https://analyzer.letsmesh.net/packets?packet_hash=$analyzerPlaceholder'),
    AnalyzerInfo(
        id: 2, name: 'MeshCore Analyzer EU', urlTemplate: 'https://meshcore-analyzer.eu/#packets?packet=$analyzerPlaceholder'),
    AnalyzerInfo(
        id: 3, name: 'Meshcore-Polska', urlTemplate: 'https://analyzer.meshcore-polska.pl/#packets?packet=$analyzerPlaceholder'),
    AnalyzerInfo(id: 4, name: 'MarWoj Analyzer', urlTemplate: 'https://analyzer.marwoj.net/#/packets/$analyzerPlaceholder'),
  ], nextAnalyzer: 5);

  /// Written to the file; a file without it knows only the first analyzer.
  static const presetsVersion = 2;

  /// The presets of version 2, but for the sites the user has already. Kept
  /// with the next change of the library; until then every reading adds the same.
  static List<AnalyzerInfo> _withNewPresets(List<AnalyzerInfo> had, int next) {
    String host(AnalyzerInfo a) => Uri.tryParse(a.urlTemplate.replaceAll(analyzerPlaceholder, ''))?.host ?? '';
    final hosts = {for (final a in had) host(a)}, names = {for (final a in had) a.name};
    final out = [...had];
    for (final a in initial.analyzers.skip(1)) {
      if (hosts.contains(host(a))) continue;
      out.add(AnalyzerInfo(id: next++, name: names.contains(a.name) ? host(a) : a.name, urlTemplate: a.urlTemplate));
    }
    return out;
  }

  final List<AnalyzerInfo> analyzers;
  final List<NotifyProfile> profiles;

  /// None, or those of [initial] as they were.
  bool get hasFirstAnalyzersOnly => analyzers.every((a) =>
      !a.isDefault && !a.isDisabled && initial.analyzers.any((x) => x.name == a.name && x.urlTemplate == a.urlTemplate));

  /// Ids are never used twice.
  final int nextAnalyzer;

  /// Names copied from a server. Every radio adds them to its own list, which
  /// is the one that counts.
  final List<String> regions;

  final List<LibraryBroker> brokers;
  final int nextBroker;

  /// The parts that come from a server. They are only read here.
  final Map<LibraryKind, LibrarySource> sources;

  LibraryData copyWith(
          {List<AnalyzerInfo>? analyzers,
          List<NotifyProfile>? profiles,
          int? nextAnalyzer,
          List<String>? regions,
          List<LibraryBroker>? brokers,
          int? nextBroker,
          Map<LibraryKind, LibrarySource>? sources}) =>
      LibraryData(
          analyzers: analyzers ?? this.analyzers,
          profiles: profiles ?? this.profiles,
          nextAnalyzer: nextAnalyzer ?? this.nextAnalyzer,
          regions: regions ?? this.regions,
          brokers: brokers ?? this.brokers,
          nextBroker: nextBroker ?? this.nextBroker,
          sources: sources ?? this.sources);

  Map<String, Object?> toJson() => {
        'version': 1,
        'presets': presetsVersion,
        'nextAnalyzer': nextAnalyzer,
        'analyzers': [
          for (final a in analyzers)
            {'id': a.id, 'name': a.name, 'url': a.urlTemplate, if (a.isDefault) 'default': true, if (a.isDisabled) 'disabled': true},
        ],
        'profiles': [
          for (final x in profiles)
            {
              'id': x.id,
              'name': x.name,
              'match': x.matchAll ? 'all' : 'any',
              'rules': [
                for (final r in x.rules) {'type': r.type.name, 'value': ?r.value},
              ],
              if (x.hasUnknownRules) 'unknownRules': true,
            },
        ],
        if (regions.isNotEmpty) 'regions': regions,
        if (nextBroker > 1) 'nextBroker': nextBroker,
        if (brokers.isNotEmpty) 'brokers': [for (final b in brokers) b.toJson()],
        if (sources.isNotEmpty)
          'sources': {
            for (final MapEntry(:key, :value) in sources.entries)
              key.name: {'server': value.serverId, 'name': value.serverName, 'at': value.at},
          },
      };

  /// Entries that make no sense are left out.
  factory LibraryData.fromJson(Map<Object?, Object?> j) {
    final sources = {
      if (j['sources'] case final Map<Object?, Object?> m)
        for (final kind in LibraryKind.values)
          if (m[kind.name] case {'server': final String id, 'name': final String name, 'at': final int at})
            kind: LibrarySource(serverId: id, serverName: name, at: at),
    };
    var analyzers = [
      if (j['analyzers'] case final List<Object?> l)
        for (final a in l)
          if (a case {'id': final int id, 'name': final String name, 'url': final String url})
            AnalyzerInfo(id: id, name: name, urlTemplate: url, isDefault: a['default'] == true, isDisabled: a['disabled'] == true),
    ];
    final savedNext = j['nextAnalyzer'], nextBroker = j['nextBroker'], presets = j['presets'];
    final next = analyzers.fold(savedNext is int ? savedNext : 1, (n, a) => max(n, a.id + 1));
    // A copy of a server's list is the server's.
    if ((presets is int ? presets : 1) < 2 && !sources.containsKey(LibraryKind.analyzers)) {
      analyzers = _withNewPresets(analyzers, next);
    }
    final brokers = [
      if (j['brokers'] case final List<Object?> l)
        for (final b in l) ?LibraryBroker.fromJson(b),
    ];
    return LibraryData(
      analyzers: analyzers,
      profiles: [
        if (j['profiles'] case final List<Object?> l)
          for (final x in l)
            if (x case {'id': final String id, 'name': final String name, 'rules': final List<Object?> rules})
              _profile(id, name, rules, all: x['match'] == 'all', unknown: x['unknownRules'] == true),
      ],
      nextAnalyzer: analyzers.fold(next, (n, a) => max(n, a.id + 1)),
      regions: [
        if (j['regions'] case final List<Object?> l)
          for (final r in l)
            if (r is String) r,
      ],
      brokers: brokers,
      nextBroker: brokers.fold(nextBroker is int ? nextBroker : 1, (n, b) => max(n, b.id + 1)),
      sources: sources,
    );
  }

  static NotifyProfile _profile(String id, String name, List<Object?> raw, {required bool all, required bool unknown}) {
    final rules = [
      for (final r in raw)
        if (r case {'type': final String type})
          if (NotifyRuleType.values.asNameMap()[type] case final t?) NotifyRule(t, r['value'] is String ? r['value'] as String : null),
    ];
    return NotifyProfile(id: id, name: name, rules: rules, matchAll: all, hasUnknownRules: unknown || rules.length != raw.length);
  }
}

class SettingsLibrary {
  SettingsLibrary(this.dir);
  final Directory dir;

  File get _file => File(p.join(dir.path, 'library.json'));
  final _changes = StreamController<void>.broadcast();

  /// After every change made through this object.
  Stream<void> get changes => _changes.stream;

  /// Throws [FileSystemException] when the file is there but cannot be read:
  /// taken for an empty one, the next change would wipe it.
  Future<LibraryData> load() async => await _read() ?? LibraryData.initial;

  /// Null: the file is damaged.
  Future<LibraryData?> _read() async {
    try {
      // Not readAsString: it reports broken UTF-8 as a file that cannot be read.
      return switch (jsonDecode(utf8.decode(await _file.readAsBytes()))) {
        final Map<Object?, Object?> m => LibraryData.fromJson(m),
        _ => null,
      };
    } on PathNotFoundException {
      return LibraryData.initial;
    } on FormatException {
      return null;
    }
  }

  Future<void> _queue = Future.value();

  /// One change after the other: each is made to what the one before left.
  Future<T> _edit<T>(FutureOr<(LibraryData, T)> Function(LibraryData now) change) {
    final done = _queue.then((_) async {
      final now = await _read();
      final before = now ?? LibraryData.initial;
      final (data, out) = await change(before);
      if (identical(data, before)) return out; // nothing to change
      await dir.create(recursive: true);
      // Kept aside, as this write replaces it.
      if (now == null) await _file.copy('${_file.path}.damaged');
      final tmp = File('${_file.path}.tmp');
      await tmp.writeAsString(jsonEncode(data.toJson()), flush: true);
      await tmp.rename(_file.path);
      if (!_changes.isClosed) _changes.add(null);
      return out;
    });
    _queue = done.then<void>((_) {}, onError: (_) {});
    return done;
  }

  // ---- from a server

  /// Replaces [kind] with what its server has. Unless [linking], only while it
  /// still comes from that server: the user may have changed it meanwhile.
  Future<void> take(LibraryKind kind, LibrarySource source, LibraryCopy copy, {bool linking = false}) => _edit((now) {
        if (!linking && now.sources[kind]?.serverId != source.serverId) return (now, null);
        final all = copy.analyzers;
        return (
          now.copyWith(
            analyzers: all,
            nextAnalyzer: all?.fold<int>(now.nextAnalyzer, (n, a) => max(n, a.id + 1)),
            profiles: copy.profiles,
            regions: copy.regions,
            brokers: copy.brokers,
            nextBroker: copy.brokers?.fold<int>(now.nextBroker, (n, b) => max(n, b.id + 1)),
            sources: {...now.sources, kind: source},
          ),
          null,
        );
      });

  /// The user's own again: the last copy stays, to be changed here.
  Future<void> unlink(LibraryKind kind) =>
      _edit((now) => (now.copyWith(sources: {...now.sources}..remove(kind)), null));

  /// A region the user deleted is not given to the radios again.
  Future<void> dropRegion(String name) => _edit((now) {
        if (!now.regions.contains(name)) return (now, null);
        _mustBeOwn(now, LibraryKind.regions);
        return (now.copyWith(regions: [for (final r in now.regions) if (r != name) r]), null);
      });

  /// The server is not in the app any more.
  Future<void> unlinkServer(String serverId) => _edit((now) => now.sources.values.any((s) => s.serverId == serverId)
      ? (now.copyWith(sources: {...now.sources}..removeWhere((_, s) => s.serverId == serverId)), null)
      : (now, null));

  static void _mustBeOwn(LibraryData now, LibraryKind kind) {
    if (now.sources.containsKey(kind)) throw const ActionFailed('from_server');
  }

  // ---- analyzers

  /// By name, as a server lists them.
  static List<AnalyzerInfo> _sorted(List<AnalyzerInfo> l) =>
      [...l]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

  Future<List<AnalyzerInfo>> analyzers() async => _sorted((await load()).analyzers);

  static ActionFailed _invalid(String field, String reason) => ActionFailed('invalid_request', field: field, reason: reason);

  static AnalyzerInfo _checked(LibraryData now, AnalyzerInfo a) {
    final name = a.name.trim(), url = a.urlTemplate.trim();
    if (name.isEmpty) throw _invalid('name', 'required');
    final problem = analyzerUrlProblem(url);
    if (problem != null) throw _invalid('url_template', problem);
    if (now.analyzers.any((x) => x.id != a.id && x.name == name)) throw _invalid('name', 'taken');
    return AnalyzerInfo(id: a.id, name: name, urlTemplate: url, isDefault: a.isDefault, isDisabled: a.isDisabled);
  }

  Future<AnalyzerInfo> addAnalyzer(String name, String urlTemplate, {bool disabled = false}) => _edit((now) {
        _mustBeOwn(now, LibraryKind.analyzers);
        final a = _checked(now, AnalyzerInfo(id: now.nextAnalyzer, name: name, urlTemplate: urlTemplate, isDisabled: disabled));
        return (now.copyWith(analyzers: [...now.analyzers, a], nextAnalyzer: a.id + 1), a);
      });

  Future<AnalyzerInfo> updateAnalyzer(int id, {String? name, String? urlTemplate, bool? disabled}) => _edit((now) {
        _mustBeOwn(now, LibraryKind.analyzers);
        final old = _analyzer(now, id);
        final a = _checked(
            now,
            AnalyzerInfo(
                id: id,
                name: name ?? old.name,
                urlTemplate: urlTemplate ?? old.urlTemplate,
                isDefault: old.isDefault,
                isDisabled: disabled ?? old.isDisabled));
        return (now.copyWith(analyzers: [for (final x in now.analyzers) x.id == id ? a : x]), a);
      });

  static AnalyzerInfo _analyzer(LibraryData now, int id) =>
      now.analyzers.where((a) => a.id == id).firstOrNull ?? (throw const ActionFailed('not_known'));

  /// Returns those left.
  Future<List<AnalyzerInfo>> deleteAnalyzer(int id) => _edit((now) {
        _mustBeOwn(now, LibraryKind.analyzers);
        _analyzer(now, id);
        final left = [for (final a in now.analyzers) if (a.id != id) a];
        return (now.copyWith(analyzers: left), _sorted(left));
      });

  /// Null: none.
  Future<List<AnalyzerInfo>> setDefaultAnalyzer(int? id) => _edit((now) {
        _mustBeOwn(now, LibraryKind.analyzers);
        if (id != null) _analyzer(now, id);
        final all = [
          for (final a in now.analyzers)
            AnalyzerInfo(id: a.id, name: a.name, urlTemplate: a.urlTemplate, isDefault: a.id == id, isDisabled: a.isDisabled),
        ];
        return (now.copyWith(analyzers: all), _sorted(all));
      });

  // ---- notification profiles

  Future<List<NotifyProfile>> profiles() async => (await load()).profiles;

  /// What a channel with [id] goes by: that profile, or all of them for
  /// [anyNotifyProfile]. Empty: there is none (any more), so every message alerts.
  Future<List<NotifyProfile>> profilesFor(String id) async =>
      [for (final p in await profiles()) if (id == anyNotifyProfile || p.id == id) p];

  /// [id] null: a new one.
  Future<NotifyProfile> saveProfile(NotifyProfile profile, {String? id}) => _edit((now) {
        _mustBeOwn(now, LibraryKind.profiles);
        final name = profile.name.trim();
        final rules = [
          for (final r in profile.rules)
            r.type == NotifyRuleType.mention ? const NotifyRule(NotifyRuleType.mention) : NotifyRule(r.type, r.value?.trim() ?? ''),
        ];
        if (name.isEmpty ||
            name.length > notifyProfileNameMax ||
            rules.isEmpty ||
            rules.length > notifyRulesMax ||
            rules.any((r) => r.value != null && (r.value!.isEmpty || r.value!.length > notifyRuleValueMax))) {
          throw const ActionFailed('invalid_input');
        }
        if (id != null && !now.profiles.any((x) => x.id == id)) throw const ActionFailed('not_known');
        if (now.profiles.any((x) => x.id != id && x.name.toLowerCase() == name.toLowerCase())) {
          throw const ActionFailed('profile_exists');
        }
        if (id == null && now.profiles.length >= notifyProfilesMax) throw const ActionFailed('too_many_profiles');
        final saved = NotifyProfile(id: id ?? _newId(), name: name, rules: rules, matchAll: profile.matchAll);
        return (
          now.copyWith(profiles: id == null ? [...now.profiles, saved] : [for (final x in now.profiles) x.id == id ? saved : x]),
          saved,
        );
      });

  /// A channel of a radio that is not open now may still name a deleted one,
  /// so an id must not come back.
  static String _newId() {
    final random = Random.secure();
    return [for (var i = 0; i < 8; i++) random.nextInt(256).toRadixString(16).padLeft(2, '0')].join();
  }

  Future<void> deleteProfile(String id) => _edit((now) {
        _mustBeOwn(now, LibraryKind.profiles);
        if (!now.profiles.any((x) => x.id == id)) throw const ActionFailed('not_known');
        return (now.copyWith(profiles: [for (final x in now.profiles) if (x.id != id) x]), null);
      });

  // ---- MQTT brokers

  Future<List<LibraryBroker>> brokers() async =>
      [...(await load()).brokers]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

  /// [change] gets the broker with [id], or null and a new id. Returns what
  /// was there before, and the new one.
  Future<(LibraryBroker?, LibraryBroker)> saveBroker(
          int? id, LibraryBroker Function(LibraryBroker? was, int id) change) =>
      _edit((now) {
        _mustBeOwn(now, LibraryKind.brokers);
        final was = id == null ? null : _broker(now, id);
        final b = change(was, id ?? now.nextBroker);
        // Two alike would share a password and a switch.
        if (b.key != was?.key && now.brokers.any((x) => x.id != b.id && x.key == b.key)) {
          throw _invalid(b.preset != null ? 'preset' : 'host', 'duplicate');
        }
        return (
          now.copyWith(
              brokers: was == null ? [...now.brokers, b] : [for (final x in now.brokers) x.id == id ? b : x],
              nextBroker: max(now.nextBroker, b.id + 1)),
          (was, b),
        );
      });

  static LibraryBroker _broker(LibraryData now, int id) =>
      now.brokers.where((b) => b.id == id).firstOrNull ?? (throw const ActionFailed('not_known'));

  Future<void> deleteBroker(int id) => _edit((now) {
        _mustBeOwn(now, LibraryKind.brokers);
        _broker(now, id);
        return (now.copyWith(brokers: [for (final b in now.brokers) if (b.id != id) b]), null);
      });

  void close() => _changes.close();
}
