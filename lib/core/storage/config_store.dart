import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import '../../features/direct/device_config.dart';
import '../../features/servers/server_config.dart';
import '../app_language.dart' show normalLanguage;

/// Non-secret app configuration, shared by the UI and the background
/// service isolate. Only the UI writes it; the service re-reads it when told.
class AppConfig {
  const AppConfig({
    this.servers = const [],
    this.devices = const [],
    this.pausedDevice,
    this.notificationsEnabled = false,
    this.diagnosticLog = false,
    this.wrapperImportDone = false,
    this.theme = 'system',
    this.chatSort = 'recent',
    this.imagePreviews = true,
    this.routeMapAllPaths = true,
    this.batteryLinear = true,
    this.batteryVolts = false,
    this.mapLocationAsked = false,
    this.language = 'system',
    this.systemLanguage,
  });

  final List<ServerConfig> servers;

  /// Radios the app talks to directly. A list of its own, so an older build
  /// still reads its servers (it drops this list when it saves; the radios'
  /// histories stay in their files).
  final List<DeviceConfig> devices;

  /// The radio let go while another is being added: it is connected again
  /// afterwards, also when the app was killed in between.
  final String? pausedDevice;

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

  /// The chats list order: recent (newest message first) or name (A-Z).
  final String chatSort;

  /// Show previews of image links in messages. The image comes from its own
  /// host, which then sees the phone's IP address. On by default (web UI).
  final bool imagePreviews;

  /// The route map draws every path of a message, not only the shown one
  /// (the last choice is kept).
  final bool routeMapAllPaths;

  /// The radio's battery in percent: linear between 3.0 and 4.2 V, close to the
  /// MeshCore app, or by the discharge curve of a lithium cell (B4).
  final bool batteryLinear;

  /// The battery over the chats in volts instead of percent (a tap on it; the
  /// last choice is kept).
  final bool batteryVolts;

  /// A map asked for the location permission by itself: it does so once (B6).
  final bool mapLocationAsked;

  /// The app's language: system (the phone's), en or pl (T15).
  final String language;

  /// What the system's per-app language (Android 13+) was when the app last
  /// wrote or read it; null: never. A different value now means it was
  /// changed in the system settings.
  final String? systemLanguage;

  AppConfig copyWith({
    List<ServerConfig>? servers,
    List<DeviceConfig>? devices,
    String? Function()? pausedDevice,
    bool? notificationsEnabled,
    bool? diagnosticLog,
    bool? wrapperImportDone,
    String? theme,
    String? chatSort,
    bool? imagePreviews,
    bool? routeMapAllPaths,
    bool? batteryLinear,
    bool? batteryVolts,
    bool? mapLocationAsked,
    String? language,
    String? systemLanguage,
  }) =>
      AppConfig(
        servers: servers ?? this.servers,
        devices: devices ?? this.devices,
        pausedDevice: pausedDevice == null ? this.pausedDevice : pausedDevice(),
        notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
        diagnosticLog: diagnosticLog ?? this.diagnosticLog,
        wrapperImportDone: wrapperImportDone ?? this.wrapperImportDone,
        theme: theme ?? this.theme,
        chatSort: chatSort ?? this.chatSort,
        imagePreviews: imagePreviews ?? this.imagePreviews,
        routeMapAllPaths: routeMapAllPaths ?? this.routeMapAllPaths,
        batteryLinear: batteryLinear ?? this.batteryLinear,
        batteryVolts: batteryVolts ?? this.batteryVolts,
        mapLocationAsked: mapLocationAsked ?? this.mapLocationAsked,
        language: language ?? this.language,
        systemLanguage: systemLanguage ?? this.systemLanguage,
      );

  ServerConfig? server(String id) {
    for (final s in servers) {
      if (s.id == id) return s;
    }
    return null;
  }

  /// The servers and radios without alerts (B15).
  Set<String> get mutedIds => {
        for (final s in servers)
          if (s.muted) s.id,
        for (final d in devices)
          if (d.muted) d.id,
      };

  /// The radio the service holds a link to.
  DeviceConfig? get activeDevice {
    for (final d in devices) {
      if (d.active) return d;
    }
    return null;
  }

  /// With the radio of [pausedDevice] connected again, unless another one is.
  AppConfig resumed() => pausedDevice == null
      ? this
      : copyWith(
          pausedDevice: () => null,
          devices: devices.any((d) => d.connect) ? null : DeviceConfig.only(devices, pausedDevice));

  DeviceConfig? device(String id) {
    for (final d in devices) {
      if (d.id == id) return d;
    }
    return null;
  }

  Map<String, Object?> toJson() => {
        'version': 1,
        'servers': [for (final s in servers) s.toJson()],
        if (devices.isNotEmpty) 'devices': [for (final d in devices) d.toJson()],
        if (pausedDevice != null) 'pausedDevice': pausedDevice,
        'notificationsEnabled': notificationsEnabled,
        'diagnosticLog': diagnosticLog,
        'wrapperImportDone': wrapperImportDone,
        'theme': theme,
        'chatSort': chatSort,
        'imagePreviews': imagePreviews,
        'routeMapAllPaths': routeMapAllPaths,
        'batteryLinear': batteryLinear,
        'batteryVolts': batteryVolts,
        'mapLocationAsked': mapLocationAsked,
        'language': language,
        'systemLanguage': systemLanguage,
      };

  factory AppConfig.fromJson(Map<String, Object?> j) => AppConfig(
        servers: [
          for (final s in (j['servers'] as List? ?? const []))
            ServerConfig.fromJson((s as Map).cast<String, Object?>()),
        ],
        devices: [
          if (j['devices'] case final List<Object?> l)
            for (final d in l) ?DeviceConfig.fromJson(d),
        ],
        pausedDevice: j['pausedDevice'] is String ? j['pausedDevice'] as String : null,
        notificationsEnabled: (j['notificationsEnabled'] as bool?) ?? false,
        diagnosticLog: (j['diagnosticLog'] as bool?) ?? false,
        wrapperImportDone: (j['wrapperImportDone'] as bool?) ?? false,
        theme: switch (j['theme']) { 'light' => 'light', 'dark' => 'dark', _ => 'system' },
        chatSort: j['chatSort'] == 'name' ? 'name' : 'recent',
        // Missing (configs before 4.8a): on.
        imagePreviews: j['imagePreviews'] != false,
        routeMapAllPaths: j['routeMapAllPaths'] != false,
        batteryLinear: j['batteryLinear'] != false,
        batteryVolts: j['batteryVolts'] == true,
        mapLocationAsked: j['mapLocationAsked'] == true,
        language: normalLanguage(j['language']),
        systemLanguage: j['systemLanguage'] == null ? null : normalLanguage(j['systemLanguage']),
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
