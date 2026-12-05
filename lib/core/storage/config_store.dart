import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import '../../features/servers/server_config.dart';

/// Non-secret app configuration, shared by the UI and the background
/// service isolate. Only the UI writes it; the service re-reads it when told.
class AppConfig {
  const AppConfig({this.servers = const [], this.notificationsEnabled = false});

  final List<ServerConfig> servers;

  /// The in-app notifications switch: the background service (and its
  /// persistent notification) runs only while this is on.
  final bool notificationsEnabled;

  AppConfig copyWith({List<ServerConfig>? servers, bool? notificationsEnabled}) =>
      AppConfig(
        servers: servers ?? this.servers,
        notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      );

  ServerConfig? server(String id) {
    for (final s in servers) {
      if (s.id == id) return s;
    }
    return null;
  }

  Map<String, Object?> toJson() => {
        'version': 1,
        'servers': [for (final s in servers) s.toJson()],
        'notificationsEnabled': notificationsEnabled,
      };

  factory AppConfig.fromJson(Map<String, Object?> j) => AppConfig(
        servers: [
          for (final s in (j['servers'] as List? ?? const []))
            ServerConfig.fromJson((s as Map).cast<String, Object?>()),
        ],
        notificationsEnabled: (j['notificationsEnabled'] as bool?) ?? false,
      );
}

class ConfigStore {
  ConfigStore(this.dir);

  /// The app's support directory (path_provider), or a temp dir in tests.
  final Directory dir;

  File get _file => File(p.join(dir.path, 'config.json'));

  Future<AppConfig> load() async {
    try {
      final raw = await _file.readAsString();
      return AppConfig.fromJson((jsonDecode(raw) as Map).cast<String, Object?>());
    } on FileSystemException {
      return const AppConfig();
    } on FormatException {
      return const AppConfig();
    }
  }

  /// Atomic: write a temp file, then rename over the old one.
  Future<void> save(AppConfig config) async {
    await dir.create(recursive: true);
    final tmp = File('${_file.path}.tmp');
    await tmp.writeAsString(jsonEncode(config.toJson()), flush: true);
    await tmp.rename(_file.path);
  }
}
