/// A paired mc-server, without its secrets (those live in [SecretStore]).
class ServerConfig {
  const ServerConfig({
    required this.id,
    required this.name,
    required this.baseUrl,
    this.proxyUser,
    this.role,
    this.deviceId,
    this.instance,
    this.lastRadio,
    this.authRevoked = false,
    this.webOnly = false,
    this.legacyVersion,
    this.demo = false,
    this.muted = false,
  });

  /// Local id (UUID), also the key of the secrets and of the database files.
  final String id;
  final String name;

  /// `https://host[:port][/prefix]`, no trailing slash, no credentials.
  final String baseUrl;

  /// User name for a reverse proxy's HTTP Basic auth; null: no proxy auth.
  final String? proxyUser;

  /// owner or viewer, as issued with the token.
  final String? role;
  final int? deviceId;

  /// `instance` of GET /server.
  final String? instance;

  /// Public key of the radio whose data was synced last (the database to
  /// open at a cold start).
  final String? lastRadio;

  /// The server refused the token (WebSocket 4001 or HTTP 401): pair again.
  final bool authRevoked;

  /// A 2.x server (no /api/v1), kept only to open its web UI: no token, no
  /// sync, no notifications.
  final bool webOnly;

  /// Version of a [webOnly] server, as it said.
  final String? legacyVersion;

  /// Joined the public demo (a viewer token without a pairing code): when the
  /// token is dropped, one tap joins again.
  final bool demo;

  /// No alerts of this server on this phone (B15). The link stays, and what
  /// comes meanwhile is not caught up afterwards.
  final bool muted;

  /// Paired over /api/v1 and not revoked: sync and notifications run.
  bool get active => !webOnly && !authRevoked;

  ServerConfig copyWith({
    String? name,
    String? baseUrl,
    String? proxyUser,
    bool clearProxyUser = false,
    String? role,
    int? deviceId,
    String? instance,
    String? lastRadio,
    bool? authRevoked,
    bool? webOnly,
    bool? muted,
  }) =>
      ServerConfig(
        id: id,
        name: name ?? this.name,
        baseUrl: baseUrl ?? this.baseUrl,
        proxyUser: clearProxyUser ? null : (proxyUser ?? this.proxyUser),
        role: role ?? this.role,
        deviceId: deviceId ?? this.deviceId,
        instance: instance ?? this.instance,
        lastRadio: lastRadio ?? this.lastRadio,
        authRevoked: authRevoked ?? this.authRevoked,
        webOnly: webOnly ?? this.webOnly,
        legacyVersion: legacyVersion,
        demo: demo,
        muted: muted ?? this.muted,
      );

  Map<String, Object?> toJson() => {
        'id': id,
        'name': name,
        'baseUrl': baseUrl,
        'proxyUser': proxyUser,
        'role': role,
        'deviceId': deviceId,
        'instance': instance,
        'lastRadio': lastRadio,
        'authRevoked': authRevoked,
        if (webOnly) 'webOnly': true,
        if (legacyVersion != null) 'legacyVersion': legacyVersion,
        if (demo) 'demo': true,
        if (muted) 'muted': true,
      };

  factory ServerConfig.fromJson(Map<String, Object?> j) => ServerConfig(
        id: j['id'] as String,
        // Saved before servers could be renamed: every v3 server said
        // "mc-webui", so two servers looked the same. The host reads better.
        name: serverDisplayName(j['name'] as String, j['baseUrl'] as String),
        baseUrl: j['baseUrl'] as String,
        proxyUser: j['proxyUser'] as String?,
        role: j['role'] as String?,
        deviceId: j['deviceId'] as int?,
        instance: j['instance'] as String?,
        lastRadio: j['lastRadio'] as String?,
        authRevoked: (j['authRevoked'] as bool?) ?? false,
        webOnly: (j['webOnly'] as bool?) ?? false,
        legacyVersion: j['legacyVersion'] as String?,
        demo: (j['demo'] as bool?) ?? false,
        muted: j['muted'] == true,
      );
}

/// The name every mc-webui server gives in GET /server unless its owner
/// changed it: it tells two servers apart no better than nothing.
const genericServerName = 'mc-webui';

/// The name a server is listed under when the user did not name it: the
/// server's own name, unless that is the generic one; then the first label of
/// the host (`mc-home` of `mc-home.example.net`; an IP address stays whole).
String serverDisplayName(String serverName, String baseUrl) {
  final name = serverName.trim();
  if (name.isNotEmpty && name != genericServerName) return name;
  final host = Uri.tryParse(baseUrl)?.host ?? '';
  if (host.isEmpty) return name.isEmpty ? genericServerName : name;
  final ipv4 = RegExp(r'^\d+(\.\d+){3}$').hasMatch(host);
  if (ipv4 || host.contains(':') || !host.contains('.')) return host;
  return host.substring(0, host.indexOf('.'));
}

/// Credentials of one server, kept in secure storage only.
class ServerSecrets {
  const ServerSecrets({this.token, this.proxyPassword});

  final String? token;
  final String? proxyPassword;

  @override
  String toString() => 'ServerSecrets(<redacted>)';
}

/// Normalises a typed or scanned server address: adds https:// when no
/// scheme is given, drops a trailing slash, refuses credentials in the URL.
/// Returns null when it is not a usable http(s) address.
String? normalizeBaseUrl(String input) {
  var s = input.trim();
  if (s.isEmpty) return null;
  if (!s.contains('://')) s = 'https://$s';
  final uri = Uri.tryParse(s);
  if (uri == null || !(uri.scheme == 'https' || uri.scheme == 'http')) {
    return null;
  }
  if (uri.host.isEmpty || uri.userInfo.isNotEmpty) return null;
  if (uri.hasQuery || uri.hasFragment) return null;
  var out = uri.toString();
  while (out.endsWith('/')) {
    out = out.substring(0, out.length - 1);
  }
  return out;
}
