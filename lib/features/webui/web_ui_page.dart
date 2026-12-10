// The server's own web UI in an embedded WebView: the "hybrid" screens for
// what mc-app does not do natively (stage 4.10), the "Full web UI", and the
// fallback for a 2.x server (ADR-005 point 3).
//
// Sign-on (API revision 8): with [WebUiPage.signOn] the view is signed in
// from the device token. A one-time code is form-POSTed to the server's
// sign-in page with `next`, `embed=app`, the theme and the language; the
// server answers 302 to `next` with its session cookie. Before that,
// `POST /logout` ends any older session of this view (the server keeps an
// owner session over a viewer code, so a device that is a viewer now would
// otherwise stay owner here; the app's own idea of its role may be stale). The view is
// covered until the target page has started, so neither step shows.
// Without [WebUiPage.signOn] (older server): the web UI's own login.
//
// A reverse proxy's HTTP Basic challenge is answered with the stored proxy
// login. Codes are never logged or shown; nothing here logs a URL.
import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../core/backend/mesh_backend.dart';
import '../../core/log.dart';
import '../../l10n/app_localizations.dart';
import 'sign_on_flow.dart';
import 'web_links.dart';

/// Gets a fresh one-time sign-on code (throws [ActionFailed]).
typedef SignOnCodeSource = Future<WebSignOnCode> Function();

class WebUiPage extends StatefulWidget {
  const WebUiPage({
    super.key,
    required this.baseUrl,
    required this.title,
    this.proxyUser,
    this.proxyPassword,
    this.path,
    this.signOn,
    this.closesItself = false,
    this.embed = true,
  });

  final String baseUrl;
  final String title;
  final String? proxyUser;
  final String? proxyPassword;

  /// Page to open first, relative to [baseUrl] (`/repeaters/manage?pubkey=..`).
  final String? path;

  /// Null: no sign-on (server older than revision 8), the web UI's own login.
  final SignOnCodeSource? signOn;

  /// A `/?open=` screen: its close button returns to the app.
  final bool closesItself;

  /// The app look (`embed=app`); false: the whole web UI with its menu.
  final bool embed;

  @override
  State<WebUiPage> createState() => _WebUiPageState();
}

class _WebUiPageState extends State<WebUiPage> {
  late final WebViewController _web;
  final _log = Log('webui');
  int _progress = 0;
  String? _error;

  /// The sign-on gave no code (shown until the next try).
  String? _signOnError;
  /// Proxy challenges answered per view: the stored login goes once per
  /// view, a refused one is asked from the user.
  final _mainAuth = _AuthTries();
  late final String _host = Uri.parse(widget.baseUrl).host;

  late final SignOnFlow _flow = SignOnFlow(enabled: widget.signOn != null, next: _next);
  bool _goingBack = false;

  /// Uncovers the view when a sign-on step gets no page in time.
  Timer? _watchdog;
  bool _askingLogin = false;

  /// Where the logout left the view, the one page before the screen in its
  /// history: Back reaching it leaves the screen.
  String? _beforeLanding;
  bool _closing = false;
  bool _started = false;
  String? _theme;
  String? _lang;

  String get _next => widget.path ?? '/';

  @override
  void initState() {
    super.initState();
    _web = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..addJavaScriptChannel('McApp', onMessageReceived: _onAppMessage)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (p) {
            if (mounted) setState(() => _progress = p);
          },
          onPageStarted: _onPageStarted,
          onPageFinished: _onPageFinished,
          onWebResourceError: (e) {
            if (mounted && (e.isForMainFrame ?? true)) {
              _log.i('load_error', {'type': e.errorType?.name});
              setState(() {
                _error = e.description;
                _flow.loadFailed();
              });
            }
          },
          onHttpAuthRequest: (req) => _onAuth(req, _mainAuth),
          onNavigationRequest: (r) {
            // Frames inside a page load as they are; only the page itself leaves.
            if (!r.isMainFrame) return NavigationDecision.navigate;
            final uri = Uri.tryParse(r.url);
            if (uri == null) return NavigationDecision.prevent;
            // The server's own pages stay here; anything else (links in
            // messages, analyzers, mailto:) goes to the system.
            final ours = _isOurs(uri);
            if (ours || uri.scheme == 'about' || uri.scheme == 'data' || uri.scheme == 'blob') {
              return NavigationDecision.navigate;
            }
            launchUrl(uri, mode: LaunchMode.externalApplication);
            return NavigationDecision.prevent;
          },
        ),
      );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final theme = Theme.of(context).brightness == Brightness.dark ? 'dark' : 'light';
    final lang = Localizations.localeOf(context).languageCode;
    final changed = _started && (theme != _theme || lang != _lang);
    _theme = theme;
    _lang = lang;
    if (!_started) {
      _started = true;
      _open();
    } else if (changed && widget.signOn != null && !_flow.covered) {
      // The app's theme or language changed while the view is open: the
      // page reads both from its address and keeps them for the session.
      unawaited(_relook());
    }
  }

  bool _isOurs(Uri uri) =>
      (uri.scheme == 'http' || uri.scheme == 'https') && uri.host.toLowerCase() == _host.toLowerCase();

  Uri _url(String path) => Uri.parse('${widget.baseUrl}$path');

  /// First load, refresh of a page that never came, or a retry.
  void _open() {
    _signOnError = null;
    _goingBack = false;
    final step = _flow.start();
    if (mounted) setState(() {});
    _run(step);
  }

  void _armWatchdog() {
    _watchdog?.cancel();
    final gen = _flow.generation;
    _watchdog = Timer(const Duration(seconds: 15), () {
      if (!mounted) return;
      // The proxy login is being typed: wait for it.
      if (_askingLogin) return _armWatchdog();
      if (!_flow.timedOut(gen)) return;
      _log.i('signon_timeout');
      setState(() => _signOnError = 'timeout');
    });
  }

  @override
  void dispose() {
    _watchdog?.cancel();
    super.dispose();
  }

  void _run(SignOnStep step) {
    if (step == SignOnStep.postLogout || step == SignOnStep.signIn) _armWatchdog();
    switch (step) {
      case SignOnStep.loadPlain:
        unawaited(_web.loadRequest(_url(_next)));
      case SignOnStep.postLogout:
        // Always, whatever the role the app last knew: a cached owner role
        // may be stale, and the server keeps an owner session of this view.
        unawaited(_web.loadRequest(_url('/logout'), method: LoadRequestMethod.post, body: Uint8List(0)));
      case SignOnStep.signIn:
        unawaited(_signIn(_flow.generation));
      case SignOnStep.done:
      case SignOnStep.none:
        break;
    }
  }

  Future<void> _signIn(int gen) async {
    if (mounted) setState(() {});
    WebSignOnCode code;
    try {
      code = await widget.signOn!();
    } catch (e) {
      // No code (rate limit, network, an older server after all): the web
      // UI's own login still works.
      if (!mounted || !_flow.codeFailed(gen)) return;
      final reason = e is ActionFailed ? e.code : 'failed';
      _log.i('signon_code_failed', {'reason': reason});
      setState(() => _signOnError = reason);
      unawaited(_web.loadRequest(_url(_next)));
      return;
    }
    // A refresh started another run meanwhile: this code is not used.
    if (!mounted || !_flow.codeArrived(gen, signinPath: code.signinPath)) return;
    _armWatchdog();
    await _web.loadRequest(
      _url(code.signinPath),
      method: LoadRequestMethod.post,
      headers: const {'Content-Type': 'application/x-www-form-urlencoded'},
      body: Uint8List.fromList(
        signOnBody(code: code.code, next: _next, theme: _theme, lang: _lang, embed: widget.embed),
      ),
    );
  }

  /// Leaves the screen once, and only while it is the top route (not from
  /// under a dialog or a menu).
  void _close() {
    if (_closing || !mounted) return;
    final route = ModalRoute.of(context);
    if (route != null && !route.isCurrent) return;
    _closing = true;
    Navigator.of(context).pop();
  }

  void _onPageStarted(String url) {
    if (!mounted) return;
    _flow.pageStarted(url);
    setState(() => _error = null);
    if (_goingBack && !_flow.covered && (isSignOnPage(url) || url == _beforeLanding)) {
      // Back past the first page into the sign-on's steps: leave instead.
      _goingBack = false;
      _close();
    }
  }

  void _onPageFinished(String url) {
    if (!mounted) return;
    if (_goingBack && !_flow.covered && (isSignOnPage(url) || url == _beforeLanding)) {
      _goingBack = false;
      _close();
      return;
    }
    _goingBack = false;
    if (_flow.phase == SignOnPhase.logout) {
      _beforeLanding = url;
      _run(_flow.logoutFinished(_flow.generation));
      return;
    }
    final was = _flow.phase;
    final step = _flow.pageFinished(url);
    if (step == SignOnStep.none && !_flow.covered && widget.signOn != null &&
        Uri.tryParse(url)?.path == _flow.nextPath) {
      // The screen loaded itself again (a page that reloads after its own
      // login): Back from here still leaves.
      unawaited(_markLanding());
    }
    // The code was spent or ran out (a slow proxy login): once more.
    if (step == SignOnStep.signIn && was == SignOnPhase.signin) _log.i('signon_retry');
    if (step == SignOnStep.done) {
      _log.i('signon_done', {'signed': SignOnFlow.signedIn(url)});
      setState(() {});
      unawaited(_markLanding());
    }
    _run(step);
  }

  /// The screen's place in the view's history (Navigation API), read when
  /// it landed; null where the WebView lacks the API.
  int? _landingIndex;

  Future<int?> _historyIndex() async {
    try {
      final r = await _web.runJavaScriptReturningResult(
        'window.navigation && navigation.currentEntry ? navigation.currentEntry.index : -1',
      );
      final i = r is num ? r.toInt() : int.tryParse(r.toString());
      return i == null || i < 0 ? null : i;
    } catch (_) {
      return null;
    }
  }

  Future<void> _markLanding() async {
    _landingIndex = await _historyIndex();
  }

  /// Back from here would leave the screen for the sign-on's pages before it.
  Future<bool> _onLanding() async {
    final landing = _landingIndex;
    if (landing == null) return false;
    final now = await _historyIndex();
    return now != null && now <= landing;
  }

  /// The page's `McApp.postMessage`. Only `closed` is acted on: a `/?open=`
  /// screen was closed in the page, so the app's screen goes too.
  void _onAppMessage(JavaScriptMessage m) {
    Object? msg;
    try {
      msg = jsonDecode(m.message);
    } catch (_) {
      return;
    }
    if (msg is! Map || msg['type'] != 'closed') return;
    if (!widget.closesItself) return;
    _log.i('closed_by_page');
    _close();
  }

  Future<void> _relook() async {
    final url = await _web.currentUrl();
    final uri = url == null ? null : Uri.tryParse(url);
    if (uri == null || !_isOurs(uri) || isSignOnPage(url!)) return;
    await _web.loadRequest(Uri.parse(withLook(url, theme: _theme, lang: _lang)));
  }

  Future<void> _refresh() async {
    // Not while signing on (it would start a second run).
    if (_flow.covered) return;
    final url = await _web.currentUrl();
    // Never reload the sign-on POST, and sign on again where the page is
    // the login (the session ended).
    if (widget.signOn != null && (url == null || isSignOnPage(url))) {
      _open();
    } else {
      await _web.reload();
    }
  }

  Future<void> _onAuth(HttpAuthRequest req, _AuthTries tries) async {
    final same = req.host.toLowerCase() == _host.toLowerCase();
    if (same && tries.n == 0 && (widget.proxyUser ?? '').isNotEmpty) {
      tries.n++;
      req.onProceed(WebViewCredential(user: widget.proxyUser!, password: widget.proxyPassword ?? ''));
      return;
    }
    tries.n++;
    if (!mounted) return req.onCancel();
    _askingLogin = true;
    final cred = await _askLogin(req.host).whenComplete(() => _askingLogin = false);
    if (cred == null) {
      req.onCancel();
    } else {
      req.onProceed(cred);
    }
  }

  Future<WebViewCredential?> _askLogin(String host) async {
    final l10n = AppLocalizations.of(context);
    final user = TextEditingController(text: widget.proxyUser ?? '');
    final pass = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.proxySection),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(host),
            TextField(
              controller: user,
              autocorrect: false,
              decoration: InputDecoration(labelText: l10n.proxyUser),
            ),
            TextField(
              controller: pass,
              obscureText: true,
              autocorrect: false,
              enableSuggestions: false,
              decoration: InputDecoration(labelText: l10n.proxyPassword),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.pairButton)),
        ],
      ),
    );
    final out = ok == true ? WebViewCredential(user: user.text, password: pass.text) : null;
    user.dispose();
    pass.dispose();
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final covered = _flow.covered;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (!covered && widget.signOn != null && await _onLanding()) {
          _close();
        } else if (!covered && await _web.canGoBack()) {
          _goingBack = true;
          await _web.goBack();
        } else if (context.mounted) {
          _close();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.title),
          actions: [
            IconButton(tooltip: l10n.refresh, icon: const Icon(Icons.refresh), onPressed: covered ? null : _refresh),
            PopupMenuButton<String>(
              onSelected: (v) async {
                if (v == 'browser') {
                  final url = await _web.currentUrl();
                  // The browser has no session of its own: the page's own
                  // address, never a sign-on step.
                  final open = url == null || isSignOnPage(url) ? '${widget.baseUrl}$_next' : url;
                  await launchUrl(Uri.parse(open), mode: LaunchMode.externalApplication);
                }
              },
              itemBuilder: (_) => [PopupMenuItem(value: 'browser', child: Text(l10n.webUiOpenInBrowser))],
            ),
          ],
          bottom: _progress < 100 || covered
              ? PreferredSize(
                  preferredSize: const Size.fromHeight(2),
                  child: LinearProgressIndicator(value: covered ? null : _progress / 100, minHeight: 2),
                )
              : null,
        ),
        body: Column(
          children: [
            if (_signOnError != null)
              MaterialBanner(
                content: Text(l10n.webUiSignOnFailed(_signOnError!)),
                actions: [TextButton(onPressed: _refresh, child: Text(l10n.retry))],
              ),
            if (_error != null)
              MaterialBanner(
                content: Text(l10n.webUiLoadFailed(_error!)),
                actions: [TextButton(onPressed: _refresh, child: Text(l10n.refresh))],
              ),
            Expanded(
              child: Stack(
                children: [
                  WebViewWidget(controller: _web),
                  if (covered)
                    Positioned.fill(
                      child: ColoredBox(
                        color: Theme.of(context).colorScheme.surface,
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const CircularProgressIndicator(),
                              const SizedBox(height: 16),
                              Text(l10n.webUiSigningIn),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AuthTries {
  int n = 0;
}
