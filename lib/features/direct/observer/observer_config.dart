// What the observer of a radio is set to: a switch and a location code of each
// radio (its database), brokers of the phone (settings library), passwords
// (secure storage). Written by the UI, read by the engine.
import 'dart:convert';

import 'package:crypto/crypto.dart' show sha256;

import '../../../core/backend/observer_models.dart';
import '../db/radio_db.dart';
import '../device_secrets.dart';
import '../settings_library.dart';
import 'mqtt.dart';
import 'radio_observer.dart';

/// How to reach a broker the app knows.
class ObserverPreset {
  const ObserverPreset({required this.info, this.webSocketPath, required this.audience});
  final ObserverPresetInfo info;
  final String? webSocketPath;

  /// The radio signs a token for this name.
  final String audience;

  MqttAddress get address => MqttAddress(info.host, info.port!, webSocketPath: webSocketPath);
}

/// The same as in mc-webui (PRESETS in app/observer_auth.py): change both.
const observerPresets = [
  ObserverPreset(
    info: ObserverPresetInfo(
        id: 'meshcore-analyzer-eu',
        label: 'MeshCore Analyzer EU',
        url: 'https://meshcore-analyzer.eu/',
        host: 'mqtt.meshcore-analyzer.eu',
        port: 443,
        requiresIata: true),
    webSocketPath: '/',
    audience: 'mqtt.meshcore-analyzer.eu',
  ),
  ObserverPreset(
    info: ObserverPresetInfo(
        id: 'marwoj-analyzer',
        label: 'MarWoj Analyzer (CoreScope)',
        url: 'https://analyzer.marwoj.net/',
        host: 'mqtt.marwoj.net',
        port: 8883,
        requiresIata: true),
    audience: 'mqtt.marwoj.net',
  ),
];

ObserverPreset? observerPreset(String? id) => observerPresets.where((p) => p.info.id == id).firstOrNull;

/// Codes for the screen, beside those of [BrokerProblem].
abstract final class ObserverCode {
  static const radioAway = 'radio_away';
  static const noBrokers = 'no_brokers';
  static const noWifi = 'no_wifi';

  /// The list comes from a server, which gives no password out.
  static const needsPassword = 'needs_password';
  static const unknownPreset = 'unknown_preset';

  static String of(BrokerProblem p) => switch (p) {
        BrokerProblem.needsIata => 'needs_iata',
        BrokerProblem.cannotSign => 'cannot_sign',
        BrokerProblem.signFailed => 'sign_failed',
        BrokerProblem.radioAway => radioAway,
        BrokerProblem.refused => 'login_refused',
        BrokerProblem.unreachable => 'unreachable',
        BrokerProblem.lost => 'connection_lost',
      };
}

/// Under which its password is kept. A broker that is changed on a server to
/// another address, or to no encryption, does not get the password.
String brokerPasswordKey(LibraryBroker b) =>
    sha256.convert(utf8.encode('${b.key} ${b.useTls} ${b.tlsVerify}')).toString();

/// What each radio has for itself.
class RadioObserverConfig {
  const RadioObserverConfig(
      {this.enabled = false, this.iata = '', this.switched = const {}, this.advertHours = 0, this.wifiOnly = false});
  final bool enabled;

  /// Three lower-case letters, or empty.
  final String iata;

  /// Brokers switched on or off for this radio; the others are as the list
  /// says. By address, and by id within a list: one that is off stays off when
  /// it moves, and when the list becomes the user's own.
  final Map<String, bool> switched;

  /// Hours between scheduled flood adverts; 0: none.
  final int advertHours;
  static const maxAdvertHours = 8760;
  final bool wifiOnly;

  static const _key = 'observer';

  static Future<RadioObserverConfig> read(RadioDb db) async {
    final Object? j;
    try {
      j = jsonDecode(await db.getMeta(_key) ?? 'null');
    } on FormatException {
      return const RadioObserverConfig();
    }
    if (j is! Map) return const RadioObserverConfig();
    return RadioObserverConfig(
      enabled: j['enabled'] == true,
      iata: j['iata'] is String ? j['iata'] as String : '',
      switched: {
        if (j['switched'] case final Map<Object?, Object?> m)
          for (final MapEntry(:key, :value) in m.entries)
            if (key is String && value is bool) key: value,
      },
      advertHours: j['advertHours'] is int ? (j['advertHours'] as int).clamp(0, maxAdvertHours) : 0,
      wifiOnly: j['wifiOnly'] == true,
    );
  }

  Future<void> write(RadioDb db) =>
      db.setMeta(_key, jsonEncode({
        'enabled': enabled,
        'iata': iata,
        if (switched.isNotEmpty) 'switched': switched,
        if (advertHours > 0) 'advertHours': advertHours,
        if (wifiOnly) 'wifiOnly': true,
      }));

  RadioObserverConfig copyWith(
          {bool? enabled, String? iata, Map<String, bool>? switched, int? advertHours, bool? wifiOnly}) =>
      RadioObserverConfig(
          enabled: enabled ?? this.enabled,
          iata: iata ?? this.iata,
          switched: switched ?? this.switched,
          advertHours: advertHours ?? this.advertHours,
          wifiOnly: wifiOnly ?? this.wifiOnly);

  /// As the screen shows it.
  ObserverConfig get shown =>
      ObserverConfig(enabled: enabled, iata: iata, advertIntervalHours: advertHours, wifiOnly: wifiOnly);

  static String _idKey(LibraryBroker b, LibraryData list) => '#${b.id}@${list.sources[LibraryKind.brokers]?.serverId ?? ''}';

  bool isOn(LibraryBroker b, LibraryData list) {
    final said = [?switched[_idKey(b, list)], ?switched[b.key]];
    return said.isEmpty ? !b.isDisabled : !said.contains(false);
  }

  RadioObserverConfig withSwitch(LibraryBroker b, bool on, LibraryData list, {LibraryBroker? was}) => copyWith(
      switched: {...switched}
        ..remove(was?.key)
        ..[b.key] = on
        ..[_idKey(b, list)] = on);
}

/// Why a broker is not even tried; null: it is.
String? brokerObstacle(LibraryBroker b, {required bool hasPassword}) {
  if (b.preset != null) return observerPreset(b.preset) == null ? ObserverCode.unknownPreset : null;
  return b.wantsPassword && !hasPassword ? ObserverCode.needsPassword : null;
}

/// Everything together, for the engine.
Future<ObserverSettings> readObserverSettings(
    RadioDb db, Future<LibraryData> Function() library, DeviceSecretStore secrets) async {
  final config = await RadioObserverConfig.read(db);
  if (!config.enabled) return ObserverSettings(iata: config.iata);
  final out = <ObserverBroker>[];
  final list = await library();
  for (final b in list.brokers) {
    if (!config.isOn(b, list)) continue;
    final preset = observerPreset(b.preset);
    final String? password;
    try {
      password = preset == null ? await secrets.brokerPassword(brokerPasswordKey(b)) : null;
    } catch (_) {
      continue; // the others go on; it is read again later
    }
    if (brokerObstacle(b, hasPassword: password != null) != null) continue;
    out.add(preset != null
        ? ObserverBroker(
            id: '${b.id}', address: preset.address, audience: preset.audience, needsIata: preset.info.requiresIata)
        : ObserverBroker(
            id: '${b.id}',
            address: MqttAddress(b.host, b.port, tls: b.useTls, verify: b.tlsVerify),
            username: b.username,
            password: password ?? ''));
  }
  return ObserverSettings(
      enabled: true,
      iata: config.iata,
      brokers: out,
      wifiOnly: config.wifiOnly,
      advertEvery: config.advertHours == 0 ? null : Duration(hours: config.advertHours));
}
