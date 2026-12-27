// Analyzer services and the MQTT observer. Of a server (API revision 10,
// features `analyzers.write` and `observer`): owner settings the server keeps,
// this app only edits them. Of a radio of the phone's own: the phone's.

/// The placeholder an analyzer URL template must contain.
const analyzerPlaceholder = '{packetHash}';

/// One packet analyzer service (Settings → Analyzer in the web UI).
class AnalyzerInfo {
  const AnalyzerInfo({
    required this.id,
    required this.name,
    required this.urlTemplate,
    this.isDefault = false,
    this.isDisabled = false,
  });
  final int id;
  final String name;
  final String urlTemplate;

  /// Opened without asking. A switched-off analyzer can still be it.
  final bool isDefault;

  /// Kept in the list, not offered under messages.
  final bool isDisabled;
}

/// What the analyzer form checks before it sends (the server checks too).
/// Returns the reason code the server would give, null when fine.
String? analyzerUrlProblem(String url) {
  final u = url.trim();
  if (u.isEmpty) return 'required';
  if (!u.startsWith('http://') && !u.startsWith('https://')) return 'invalid_scheme';
  if (!u.contains(analyzerPlaceholder)) return 'missing_placeholder';
  return null;
}

class ObserverConfig {
  const ObserverConfig({required this.enabled, required this.iata, this.advertIntervalHours, this.wifiOnly});
  final bool enabled;

  /// Lower-case as the server stores it; empty: flat topics.
  final String iata;

  /// Scheduled flood adverts; 0: never; null: not offered.
  final int? advertIntervalHours;

  /// Publishes only while the phone is on Wi-Fi; null: not offered.
  final bool? wifiOnly;
}

/// The observer's state now (not stored).
class ObserverRunState {
  const ObserverRunState({
    required this.enabled,
    required this.running,
    this.reason,
    this.originId,
    this.packetsSeen = 0,
    this.packetsPublished = 0,
  });
  final bool enabled;
  final bool running;

  /// Why it waits, when not running: a server's text, or a code of a radio.
  final String? reason;

  /// The radio's public key the brokers see; null until the radio is known.
  final String? originId;
  final int packetsSeen;
  final int packetsPublished;
}

class ObserverBrokerInfo {
  const ObserverBrokerInfo({
    required this.id,
    required this.name,
    required this.host,
    this.port,
    this.preset,
    this.tokenAuth = false,
    this.username = '',
    this.hasPassword = false,
    this.useTls = false,
    this.tlsVerify = true,
    this.isDisabled = false,
    this.connected = false,
    this.lastError,
  });
  final int id;
  final String name;
  final String host;
  final int? port;

  /// The preset's id; null for a typed-in broker.
  final String? preset;

  /// The radio signs a login token: username and password are not used.
  final bool tokenAuth;
  final String username;

  /// A password is stored (it is never sent to the app).
  final bool hasPassword;
  final bool useTls;
  final bool tlsVerify;
  final bool isDisabled;
  final bool connected;

  /// A server's text, or a code of a radio.
  final String? lastError;

  String get address => port == null ? host : '$host:$port';
}

/// A broker the server knows how to reach (host, port and TLS are its own).
class ObserverPresetInfo {
  const ObserverPresetInfo({
    required this.id,
    required this.label,
    required this.host,
    this.port,
    this.url,
    this.auth = 'token',
    this.requiresIata = false,
    this.approvalContact,
  });
  final String id;
  final String label;
  final String host;
  final int? port;
  final String? url;

  /// `token` today; other kinds may come.
  final String auth;
  final bool requiresIata;

  /// Optional: whom to send the radio's key to, when the broker wants
  /// approved nodes. Shown only when the server gives it.
  final String? approvalContact;

  /// The broker's host:port; [url] is the analyzer's web page, if any.
  String get address => port == null ? host : '$host:$port';
}

class ObserverState {
  const ObserverState(
      {required this.config, required this.status, required this.brokers, required this.presets, this.brokersFromServer = false});
  final ObserverConfig config;
  final ObserverRunState status;
  final List<ObserverBrokerInfo> brokers;
  final List<ObserverPresetInfo> presets;

  /// The phone has a copy of a server's list: only the switch and the password
  /// of a broker are the phone's own.
  final bool brokersFromServer;
}

/// A broker to add or change. [preset] set: the server takes host, port and
/// TLS from it. [preset] '' on a change: back to a typed-in broker.
/// [password] null: unchanged (a new broker: none); '': cleared.
class ObserverBrokerWrite {
  const ObserverBrokerWrite({
    this.preset,
    this.name,
    this.host,
    this.port,
    this.username,
    this.password,
    this.useTls,
    this.tlsVerify,
    this.isDisabled,
    this.seen,
  });
  final String? preset;
  final String? name;
  final String? host;
  final int? port;
  final String? username;
  final String? password;
  final bool? useTls;
  final bool? tlsVerify;
  final bool? isDisabled;

  /// The broker the user had in front of them. A radio of the phone's own takes
  /// nothing for one that has meanwhile moved; a server is not told.
  final ObserverBrokerInfo? seen;

  @override
  String toString() => 'ObserverBrokerWrite(preset: $preset, password: ${password == null ? 'kept' : '<redacted>'})';
}
