import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_zxing/scanner.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../../app_providers.dart';
import '../../core/log.dart';
import '../../core/net/http.dart';
import '../../l10n/app_localizations.dart';
import 'legacy_server_page.dart';
import 'pairing.dart';
import 'pairing_uri.dart';
import 'server_config.dart';
import 'server_probe.dart';
import 'wrapper_import.dart';

/// Pair this phone with a server: by QR code or by a typed code, with
/// optional reverse-proxy Basic credentials.
class AddServerPage extends ConsumerStatefulWidget {
  const AddServerPage({super.key, this.replace, this.prefill});

  /// Re-pair an existing server (keeps its id and local data).
  final ServerConfig? replace;

  /// An address the old WebView app saved (with its proxy login).
  final WrapperServer? prefill;

  @override
  ConsumerState<AddServerPage> createState() => _AddServerPageState();
}

class _AddServerPageState extends ConsumerState<AddServerPage> {
  final _url = TextEditingController();
  final _user = TextEditingController();
  final _pass = TextEditingController();
  final _code = TextEditingController();
  final _device = TextEditingController(text: 'mc-app (${Platform.operatingSystem})');
  final _log = Log('pair');
  bool _showProxy = false;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final f = widget.prefill;
    if (f != null) {
      _url.text = f.baseUrl;
      if (f.proxyUser != null) {
        _user.text = f.proxyUser!;
        _pass.text = f.proxyPassword ?? '';
        _showProxy = true;
      }
    }
    final r = widget.replace;
    if (r != null) {
      _url.text = r.baseUrl;
      if (r.proxyUser != null) {
        _user.text = r.proxyUser!;
        _showProxy = true;
      }
    }
  }

  @override
  void dispose() {
    for (final c in [_url, _user, _pass, _code, _device]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _scan() async {
    final l10n = AppLocalizations.of(context);
    final code = await scanBarcode(context,
        formats: {BarcodeFormat.qrCode}, hint: l10n.scanHint);
    if (code == null || !mounted) return;
    final p = PairingUri.parse(code.text);
    if (p == null) {
      setState(() => _error = l10n.errQrNotPairing);
      return;
    }
    _url.text = p.baseUrl;
    _code.text = p.code;
    await _pair();
  }

  Future<void> _pair() async {
    final l10n = AppLocalizations.of(context);
    final base = normalizeBaseUrl(_url.text);
    if (base == null) return setState(() => _error = l10n.errInvalidAddress);
    final user = _user.text.trim();
    final endpoint = Endpoint(
      baseUrl: base,
      proxyUser: _showProxy && user.isNotEmpty ? user : null,
      proxyPassword: _showProxy && user.isNotEmpty ? _pass.text : null,
    );
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final probe = await ServerProbe().probe(endpoint);
      if (!mounted) return;
      switch (probe) {
        case ProbeProxyAuth(:final hadCredentials):
          setState(() {
            _showProxy = true;
            _error = hadCredentials ? l10n.errProxyAuthWrong : l10n.errProxyAuth;
          });
        case ProbeLegacy(:final version):
          final saved = await Navigator.of(context).push<String>(MaterialPageRoute(
            builder: (_) => LegacyServerPage(endpoint: endpoint, version: version, replace: widget.replace),
          ));
          if (saved != null && mounted) Navigator.of(context).pop();
        case ProbeNotReady(:final reason):
          setState(() => _error = switch (reason) {
                'setup_required' => l10n.errSetupRequired,
                'app_too_old' => l10n.errAppTooOld,
                _ => l10n.errApiUnsupported,
              });
        case ProbeFailed(:final reason):
          setState(() => _error = l10n.errUnreachable(reason));
        case ProbeOk():
          if (_code.text.trim().isEmpty) {
            setState(() => _error = l10n.errEnterCode);
            return;
          }
          if (!probe.canPairWithCode) {
            setState(() => _error = l10n.errPairingNotOffered);
            return;
          }
          final r = await pairWithCode(
            endpoint: endpoint,
            code: _code.text,
            deviceName: _device.text.trim(),
          );
          if (!mounted) return;
          switch (r) {
            case PairFailed(:final reason):
              setState(() => _error = l10n.errPairFailed(reason));
            case PairOk(:final issued):
              _log.i('paired', {'role': issued.role.value, 'replace': widget.replace != null});
              final old = widget.replace;
              final server = ServerConfig(
                id: old?.id ?? const Uuid().v4(),
                name: probe.info.name,
                baseUrl: base,
                proxyUser: endpoint.proxyUser,
                role: issued.role.value,
                deviceId: issued.deviceId,
                instance: probe.info.instance,
                lastRadio: old?.lastRadio,
              );
              await ref.read(sessionsProvider).close(server.id);
              _log.i('old_session_closed');
              await ref.read(configProvider.notifier).putServer(
                    server,
                    ServerSecrets(token: issued.token, proxyPassword: endpoint.proxyPassword),
                  );
              _log.i('saved');
              _code.clear();
              if (mounted) Navigator.of(context).pop(server.id);
          }
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final plainHttp = _url.text.trim().startsWith('http://');
    return Scaffold(
      appBar: AppBar(title: Text(l10n.addServer)),
      body: AbsorbPointer(
        absorbing: _busy,
        child: ListView(padding: const EdgeInsets.all(16), children: [
          FilledButton.tonalIcon(
            onPressed: _scan,
            icon: const Icon(Icons.qr_code_scanner),
            label: Text(l10n.scanQr),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _url,
            keyboardType: TextInputType.url,
            autocorrect: false,
            decoration: InputDecoration(labelText: l10n.serverAddress),
            onChanged: (_) => setState(() {}),
          ),
          if (plainHttp)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(l10n.plainHttpWarning,
                  style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ),
          TextField(
            controller: _code,
            autocorrect: false,
            decoration: InputDecoration(labelText: l10n.pairingCode),
          ),
          TextField(
            controller: _device,
            decoration: InputDecoration(labelText: l10n.deviceName),
          ),
          const SizedBox(height: 8),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.proxySection),
            subtitle: Text(l10n.proxySectionHint),
            value: _showProxy,
            onChanged: (v) => setState(() => _showProxy = v),
          ),
          if (_showProxy) ...[
            TextField(
              controller: _user,
              autocorrect: false,
              decoration: InputDecoration(labelText: l10n.proxyUser),
            ),
            TextField(
              controller: _pass,
              obscureText: true,
              autocorrect: false,
              enableSuggestions: false,
              decoration: InputDecoration(labelText: l10n.proxyPassword),
            ),
          ],
          const SizedBox(height: 16),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ),
          FilledButton(
            onPressed: _busy ? null : _pair,
            child: _busy
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                : Text(l10n.pairButton),
          ),
        ]),
      ),
    );
  }
}
