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
      };

  factory ServerConfig.fromJson(Map<String, Object?> j) => ServerConfig(
        id: j['id'] as String,
        name: j['name'] as String,
        baseUrl: j['baseUrl'] as String,
        proxyUser: j['proxyUser'] as String?,
        role: j['role'] as String?,
        deviceId: j['deviceId'] as int?,
        instance: j['instance'] as String?,
        lastRadio: j['lastRadio'] as String?,
        authRevoked: (j['authRevoked'] as bool?) ?? false,
      );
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
