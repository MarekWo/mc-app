// Deep links into the server's web UI (stage 4.10, API revision 8,
// mc-webui docs/v3/web-ui-deep-links.md). Each is a same-site path with its
// query, given to the sign-on as `next`. Built with Uri so names with spaces
// or diacritics are percent-encoded (the server turns a raw space into `/`).
import 'dart:convert';

/// One screen of the web UI.
class WebLink {
  const WebLink(this.path, {this.ownerOnly = false});

  /// `/path?query`, relative to the server's address.
  final String path;

  /// The page refuses viewers (403 page): hide it from them.
  final bool ownerOnly;

  /// The app look (no web UI navigation). The whole web UI keeps its own.
  bool get embedded => path != '/';

  /// Opened with `/?open=`: the page tells the app when it closes
  /// (`McApp` channel), and the app then leaves the screen.
  bool get closesItself => path.startsWith('/?open=');

  static String _p(String path, [Map<String, String>? q]) =>
      Uri(path: path, queryParameters: (q == null || q.isEmpty) ? null : q).toString();

  // ---- Path Analyzer (viewers too)

  /// One message on the map with its copies; [path]: the copy's route hex.
  static WebLink analyzerMessage(String packetHash, {String? path}) => WebLink(_p('/path-analyzer', {
        'hash': packetHash,
        if (path != null && path.isNotEmpty) 'path': path,
        'view': 'map',
      }));

  /// Messages that went through a repeater: its key's first byte matches
  /// every hash size of the hop (the analyzer matches hex by prefix).
  static WebLink analyzerRepeater(String publicKey, {int days = 7}) => WebLink(_p('/path-analyzer', {
        'token': publicKey.substring(0, publicKey.length < 2 ? publicKey.length : 2).toLowerCase(),
        'days': '$days',
      }));

  /// Messages a contact sent.
  static WebLink analyzerSender(String name, {int days = 7}) =>
      WebLink(_p('/path-analyzer', {'sender': name, 'days': '$days'}));

  static WebLink analyzer({int days = 1}) => WebLink(_p('/path-analyzer', {'days': '$days'}));

  // ---- repeaters (owner)

  /// [tool]: status, telemetry, neighbors, cli, settings, regions, actions.
  static WebLink repeater(String publicKey, {String? tool}) => WebLink(
        _p('/repeaters/manage', {'pubkey': publicKey.toLowerCase(), 'tool': ?tool}),
        ownerOnly: true,
      );

  // ---- contacts, archive (viewers too)

  static const contactCleanup = WebLink('/contacts/manage?section=cleanup');

  /// A day's archive; [channel]: the channel's slot.
  static WebLink archive(DateTime day, {int? channel}) => WebLink(_p('/', {
        'archive': '${day.year.toString().padLeft(4, '0')}-${_two(day.month)}-${_two(day.day)}',
        if (channel != null) 'channel': '$channel',
      }));

  // ---- settings and server admin

  /// Viewers see the templates; changing them needs the owner.
  static const analyzerTemplates = WebLink('/?open=settings&tab=analyzer');
  static const observer = WebLink('/?open=settings&tab=observer', ownerOnly: true);
  static const diagnostics = WebLink('/?open=settings&tab=diagnostics', ownerOnly: true);
  static const systemLog = WebLink('/logs', ownerOnly: true);
  static const console = WebLink('/console', ownerOnly: true);
  static const backups = WebLink('/?open=backups', ownerOnly: true);
  static const updater = WebLink('/?open=updater', ownerOnly: true);

  /// The whole web UI (its chat page).
  static const home = WebLink('/');

  static String _two(int v) => v.toString().padLeft(2, '0');

  @override
  String toString() => 'WebLink($path)';
}

/// The form body of the sign-on POST (`application/x-www-form-urlencoded`).
/// Holds the one-time code: never log it.
List<int> signOnBody({
  required String code,
  required String next,
  String? theme,
  String? lang,
  bool embed = true,
}) {
  final q = Uri(queryParameters: {
    'code': code,
    'next': next,
    'embed': embed ? 'app' : 'off',
    'theme': ?theme,
    'lang': ?lang,
  }).query;
  return utf8.encode(q);
}

/// [url] with the app look's `theme` / `lang` set (a theme or language
/// change while the web UI is open; the page reads and drops them).
String withLook(String url, {String? theme, String? lang}) {
  final u = Uri.parse(url);
  return u.replace(queryParameters: {
    ...u.queryParameters,
    'theme': ?theme,
    'lang': ?lang,
  }).toString();
}

/// Pages that mean "not signed in" or the sign-on's own steps: a back step
/// that lands here leaves the screen instead.
bool isSignOnPage(String url) {
  final p = Uri.tryParse(url)?.path ?? '';
  return p == '/login' || p == '/logout' || p == '/auth/app-signin';
}
