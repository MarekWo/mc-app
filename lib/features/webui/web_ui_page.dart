// "Full web UI" (scope of 1.0): the server's own web UI in an embedded
// WebView, for everything mc-app does not do natively yet, and the fallback
// for a 2.x server (ADR-005 point 3). A plain view: no notification bridge.
// Its login is the web UI's own (session cookie in the WebView); a reverse
// proxy's HTTP Basic challenge is answered with the stored proxy login.
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../core/log.dart';
import '../../l10n/app_localizations.dart';

class WebUiPage extends StatefulWidget {
  const WebUiPage({
    super.key,
    required this.baseUrl,
    required this.title,
    this.proxyUser,
    this.proxyPassword,
    this.path,
  });

  final String baseUrl;
  final String title;
  final String? proxyUser;
  final String? proxyPassword;

  /// Page to open first, relative to [baseUrl] (`/repeaters/manage?pubkey=..`).
  final String? path;

  @override
  State<WebUiPage> createState() => _WebUiPageState();
}

class _WebUiPageState extends State<WebUiPage> {
  late final WebViewController _web;
  final _log = Log('webui');
  int _progress = 0;
  String? _error;
  int _authTries = 0;
  late final String _host = Uri.parse(widget.baseUrl).host;

  @override
  void initState() {
    super.initState();
    _web = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(NavigationDelegate(
        onProgress: (p) {
          if (mounted) setState(() => _progress = p);
        },
        onPageStarted: (_) {
          if (mounted) setState(() => _error = null);
        },
        onWebResourceError: (e) {
          if (mounted && (e.isForMainFrame ?? true)) {
            _log.i('load_error', {'type': e.errorType?.name});
            setState(() => _error = e.description);
          }
        },
        onHttpAuthRequest: _onAuth,
        onNavigationRequest: (r) {
          // Frames inside a page load as they are; only the page itself leaves.
          if (!r.isMainFrame) return NavigationDecision.navigate;
          final uri = Uri.tryParse(r.url);
          if (uri == null) return NavigationDecision.prevent;
          // The server's own pages stay here; anything else (links in
          // messages, analyzers, mailto:) goes to the system.
          final ours = (uri.scheme == 'http' || uri.scheme == 'https') &&
              uri.host.toLowerCase() == _host.toLowerCase();
          if (ours || uri.scheme == 'about' || uri.scheme == 'data' || uri.scheme == 'blob') {
            return NavigationDecision.navigate;
          }
          launchUrl(uri, mode: LaunchMode.externalApplication);
          return NavigationDecision.prevent;
        },
      ))
      ..loadRequest(Uri.parse('${widget.baseUrl}${widget.path ?? '/'}'));
  }

  Future<void> _onAuth(HttpAuthRequest req) async {
    final same = req.host.toLowerCase() == _host.toLowerCase();
    if (same && _authTries == 0 && (widget.proxyUser ?? '').isNotEmpty) {
      _authTries++;
      req.onProceed(WebViewCredential(user: widget.proxyUser!, password: widget.proxyPassword ?? ''));
      return;
    }
    _authTries++;
    if (!mounted) return req.onCancel();
    final cred = await _askLogin(req.host);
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
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(host),
          TextField(controller: user, autocorrect: false, decoration: InputDecoration(labelText: l10n.proxyUser)),
          TextField(
            controller: pass,
            obscureText: true,
            autocorrect: false,
            enableSuggestions: false,
            decoration: InputDecoration(labelText: l10n.proxyPassword),
          ),
        ]),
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
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await _web.canGoBack()) {
          await _web.goBack();
        } else if (context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.title),
          actions: [
            IconButton(
              tooltip: l10n.refresh,
              icon: const Icon(Icons.refresh),
              onPressed: () => _web.reload(),
            ),
            PopupMenuButton<String>(
              onSelected: (v) async {
                if (v == 'browser') {
                  final url = await _web.currentUrl() ?? widget.baseUrl;
                  await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
                }
              },
              itemBuilder: (_) => [
                PopupMenuItem(value: 'browser', child: Text(l10n.webUiOpenInBrowser)),
              ],
            ),
          ],
          bottom: _progress < 100
              ? PreferredSize(
                  preferredSize: const Size.fromHeight(2),
                  child: LinearProgressIndicator(value: _progress / 100, minHeight: 2),
                )
              : null,
        ),
        body: Column(children: [
          if (_error != null)
            MaterialBanner(
              content: Text(l10n.webUiLoadFailed(_error!)),
              actions: [TextButton(onPressed: () => _web.reload(), child: Text(l10n.refresh))],
            ),
          Expanded(child: WebViewWidget(controller: _web)),
        ]),
      ),
    );
  }
}
