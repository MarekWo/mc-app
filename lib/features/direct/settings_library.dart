// Settings that belong to the phone and not to one radio: packet analyzers and
// notification profiles, shared by every radio the app talks to directly. A
// small file beside config.json. Only the UI writes it; the service reads it
// again whenever a message needs a profile.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:path/path.dart' as p;

import '../../core/backend/mesh_backend.dart';

class LibraryData {
  const LibraryData({this.analyzers = const [], this.profiles = const [], this.nextAnalyzer = 1});

  /// What a phone starts with, as a new server does.
  static const initial = LibraryData(analyzers: [
    AnalyzerInfo(
        id: 1, name: 'Letsmesh Analyzer', urlTemplate: 'https://analyzer.letsmesh.net/packets?packet_hash=$analyzerPlaceholder'),
  ], nextAnalyzer: 2);

  final List<AnalyzerInfo> analyzers;
  final List<NotifyProfile> profiles;

  /// Ids are never used twice.
  final int nextAnalyzer;

  LibraryData copyWith({List<AnalyzerInfo>? analyzers, List<NotifyProfile>? profiles, int? nextAnalyzer}) => LibraryData(
      analyzers: analyzers ?? this.analyzers,
      profiles: profiles ?? this.profiles,
      nextAnalyzer: nextAnalyzer ?? this.nextAnalyzer);

  Map<String, Object?> toJson() => {
        'version': 1,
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
      };

  /// Entries that make no sense are left out.
  factory LibraryData.fromJson(Map<Object?, Object?> j) {
    final analyzers = [
      if (j['analyzers'] case final List<Object?> l)
        for (final a in l)
          if (a case {'id': final int id, 'name': final String name, 'url': final String url})
            AnalyzerInfo(id: id, name: name, urlTemplate: url, isDefault: a['default'] == true, isDisabled: a['disabled'] == true),
    ];
    final next = j['nextAnalyzer'];
    return LibraryData(
      analyzers: analyzers,
      profiles: [
        if (j['profiles'] case final List<Object?> l)
          for (final x in l)
            if (x case {'id': final String id, 'name': final String name, 'rules': final List<Object?> rules})
              _profile(id, name, rules, all: x['match'] == 'all', unknown: x['unknownRules'] == true),
      ],
      nextAnalyzer: analyzers.fold(next is int ? next : 1, (n, a) => max(n, a.id + 1)),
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
      final (data, out) = await change(now ?? LibraryData.initial);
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
        final a = _checked(now, AnalyzerInfo(id: now.nextAnalyzer, name: name, urlTemplate: urlTemplate, isDisabled: disabled));
        return (now.copyWith(analyzers: [...now.analyzers, a], nextAnalyzer: a.id + 1), a);
      });

  Future<AnalyzerInfo> updateAnalyzer(int id, {String? name, String? urlTemplate, bool? disabled}) => _edit((now) {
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
        _analyzer(now, id);
        final left = [for (final a in now.analyzers) if (a.id != id) a];
        return (now.copyWith(analyzers: left), _sorted(left));
      });

  /// Null: none.
  Future<List<AnalyzerInfo>> setDefaultAnalyzer(int? id) => _edit((now) {
        if (id != null) _analyzer(now, id);
        final all = [
          for (final a in now.analyzers)
            AnalyzerInfo(id: a.id, name: a.name, urlTemplate: a.urlTemplate, isDefault: a.id == id, isDisabled: a.isDisabled),
        ];
        return (now.copyWith(analyzers: all), _sorted(all));
      });

  // ---- notification profiles

  Future<List<NotifyProfile>> profiles() async => (await load()).profiles;

  /// Null: there is none (any more), so every message alerts.
  Future<NotifyProfile?> profile(String id) async => (await profiles()).where((x) => x.id == id).firstOrNull;

  /// [id] null: a new one.
  Future<NotifyProfile> saveProfile(NotifyProfile profile, {String? id}) => _edit((now) {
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
        if (!now.profiles.any((x) => x.id == id)) throw const ActionFailed('not_known');
        return (now.copyWith(profiles: [for (final x in now.profiles) if (x.id != id) x]), null);
      });

  void close() => _changes.close();
}
