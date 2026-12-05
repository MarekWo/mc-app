import 'server_config.dart';

/// Contents of a pairing QR code shown by the server's web UI:
/// `mcwebui://pair?v=1&url=<server url>&code=<one-time code>`.
class PairingUri {
  const PairingUri({required this.baseUrl, required this.code});

  final String baseUrl;
  final String code;

  /// Null when [raw] is not a pairing code this app understands.
  static PairingUri? parse(String raw) {
    final uri = Uri.tryParse(raw.trim());
    if (uri == null || uri.scheme != 'mcwebui' || uri.host != 'pair') {
      return null;
    }
    final q = uri.queryParameters;
    if (q['v'] != '1') return null;
    final url = normalizeBaseUrl(q['url'] ?? '');
    final code = (q['code'] ?? '').trim();
    if (url == null || code.isEmpty) return null;
    return PairingUri(baseUrl: url, code: code);
  }
}
