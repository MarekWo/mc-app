import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import '../../features/servers/server_config.dart';

/// Non-secret app configuration, shared by the UI and the background
/// service isolate. Only the UI writes it; the service re-reads it when told.
class AppConfig {
  const AppConfig({
    this.servers = const [],
    this.notificationsEnabled = false,
    this.diagnosticLog = false,
    this.wrapperImportDone = false,
    this.theme = 'system',
  });

  final List<ServerConfig> servers;

  /// The in-app notifications switch: the background service (and its
  /// persistent notification) runs only while this is on.
  final bool notificationsEnabled;

  /// Write the app's log to files (Settings; for measurements and bug
  /// reports). Off by default.
  final bool diagnosticLog;

  /// The addresses saved by the old WebView app were offered (or there were
  /// none): do not look again.
  final bool wrapperImportDone;

  /// system, light or dark.
  final String theme;

  AppConfig copyWith({
    List<ServerConfig>? servers,
    bool? notificationsEnabled,
    bool? diagnosticLog,
    bool? wrapperImportDone,
    String? theme,
  }) =>
      AppConfig(
        servers: servers ?? this.servers,
        notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
        diagnosticLog: diagnosticLog ?? this.diagnosticLog,
        wrapperImportDone: wrapperImportDone ?? this.wrapperImportDone,
        theme: theme ?? this.theme,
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
        'diagnosticLog': diagnosticLog,
        'wrapperImportDone': wrapperImportDone,
        'theme': theme,
      };

  factory AppConfig.fromJson(Map<String, Object?> j) => AppConfig(
        servers: [
          for (final s in (j['servers'] as List? ?? const []))
            ServerConfig.fromJson((s as Map).cast<String, Object?>()),
        ],
        notificationsEnabled: (j['notificationsEnabled'] as bool?) ?? false,
        diagnosticLog: (j['diagnosticLog'] as bool?) ?? false,
        wrapperImportDone: (j['wrapperImportDone'] as bool?) ?? false,
        theme: switch (j['theme']) { 'light' => 'light', 'dark' => 'dark', _ => 'system' },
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
