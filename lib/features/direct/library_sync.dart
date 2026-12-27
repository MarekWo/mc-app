// Keeps the parts of the phone's settings library that come from a paired
// server up to date. One way: the server's settings replace the copy, nothing
// goes back. The last copy stays when the server cannot be reached.
import '../../core/backend/mesh_backend.dart';
import '../../core/log.dart';
import '../servers/server_config.dart';
import 'settings_library.dart';

/// Often enough for settings that rarely change.
const librarySyncEvery = Duration(minutes: 10);

class LibrarySync {
  LibrarySync({required this.library, required this.servers, required this.open, DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  final SettingsLibrary library;
  final Future<List<ServerConfig>> Function() servers;

  /// A backend for a few reads, closed afterwards.
  final Future<MeshBackend> Function(ServerConfig server) open;
  final DateTime Function() _clock;
  final _log = Log('library');

  int get _now => _clock().millisecondsSinceEpoch ~/ 1000;

  static Future<LibraryCopy> _read(MeshBackend b, LibraryKind kind) async => switch (kind) {
        LibraryKind.analyzers => LibraryCopy(analyzers: await b.analyzerList()),
        LibraryKind.profiles => LibraryCopy(profiles: await b.notifyProfiles()),
        LibraryKind.regions => LibraryCopy(regions: [for (final r in await b.regions()) r.name]),
        LibraryKind.brokers =>
          LibraryCopy(brokers: [for (final x in (await b.observer()).brokers) LibraryBroker.of(x)]),
      };

  /// From now on [kind] comes from [server]. What was there is replaced only
  /// after the server has answered. Throws [ActionFailed].
  Future<void> link(LibraryKind kind, ServerConfig server) async {
    final b = await open(server);
    try {
      final copy = await _read(b, kind);
      await library.take(kind, LibrarySource(serverId: server.id, serverName: server.name, at: _now), copy, linking: true);
      _log.i('linked', {'kind': kind.name});
    } finally {
      await b.dispose();
    }
  }

  DateTime? _last;
  Future<bool>? _running;

  /// Reads again what comes from servers; not more often than
  /// [librarySyncEvery] unless the user asked ([force]) or the last time failed.
  /// False: not everything could be read. Never throws.
  Future<bool> refresh({bool force = false}) {
    final running = _running;
    if (running != null) return running;
    final last = _last, now = _clock();
    if (!force && last != null && now.difference(last).abs() < librarySyncEvery) return Future.value(true);
    return _running = _refresh().catchError((Object e) {
      _log.i('refresh_failed', {'err': e.runtimeType});
      return false;
    }).then((ok) {
      _last = ok ? now : null;
      _running = null;
      return ok;
    });
  }

  Future<bool> _refresh() async {
    final sources = (await library.load()).sources;
    if (sources.isEmpty) return true;
    var ok = true;
    final known = {for (final s in await servers()) s.id: s};
    final byServer = <String, List<LibraryKind>>{};
    sources.forEach((kind, s) => (byServer[s.serverId] ??= []).add(kind));
    for (final MapEntry(key: id, value: kinds) in byServer.entries) {
      final server = known[id];
      if (server == null) {
        await library.unlinkServer(id); // removed from the app: the copy is the user's now
        continue;
      }
      if (!server.active) {
        ok = false;
        continue;
      }
      final MeshBackend b;
      try {
        b = await open(server);
      } catch (e) {
        _log.i('not_opened', {'err': e.runtimeType});
        ok = false;
        continue;
      }
      try {
        for (final kind in kinds) {
          try {
            final copy = await _read(b, kind);
            await library.take(kind, LibrarySource(serverId: id, serverName: server.name, at: _now), copy);
          } on ActionFailed catch (e) {
            ok = false;
            _log.i('not_refreshed', {'kind': kind.name, 'reason': e.code});
            if (e.isNotReachable) break;
          }
        }
      } finally {
        await b.dispose();
      }
    }
    return ok;
  }
}
