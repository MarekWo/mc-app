// Devices paired with the server (stage 4.8, owner): list, revoke, and a
// one-time pairing code with its QR for a new device. Tokens never reach the
// app; the pairing code is shown once and never stored or logged.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_zxing/scanner.dart' show BarcodeView;
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app_providers.dart';
import '../../core/backend/mesh_backend.dart';
import '../../l10n/app_localizations.dart';
import '../common/ui_helpers.dart';
import '../contacts/add_contact.dart' show disposeLater;

final pairedDevicesProvider = FutureProvider.autoDispose.family<List<PairedDevice>, String>((ref, serverId) async {
  final backend = await ref.watch(backendProvider(serverId).future);
  return backend.pairedDevices();
});

String pairedViaText(AppLocalizations l10n, String via) => switch (via) {
  'code' => l10n.devicePairedCode,
  'password' => l10n.devicePairedPassword,
  'demo' => l10n.devicePairedDemo,
  _ => via,
};

class DevicesPage extends ConsumerWidget {
  const DevicesPage({super.key, required this.serverId});
  final String serverId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final devices = ref.watch(pairedDevicesProvider(serverId));
    final locale = Localizations.localeOf(context).toLanguageTag();
    return Scaffold(
      appBar: AppBar(title: Text(l10n.devicesTitle)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _pair(context, ref),
        icon: const Icon(Icons.qr_code_2),
        label: Text(l10n.devicePairNew),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(pairedDevicesProvider(serverId).future),
        child: devices.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => ListView(
            children: [ListTile(leading: const Icon(Icons.error_outline), title: Text(actionErrorText(l10n, e)))],
          ),
          data: (list) => ListView(
            padding: listPadding(context, const EdgeInsets.only(bottom: 88)),
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(l10n.devicesIntro, style: Theme.of(context).textTheme.bodySmall),
              ),
              if (list.isEmpty) Padding(padding: const EdgeInsets.all(16), child: Text(l10n.devicesEmpty)),
              for (final d in list)
                ListTile(
                  leading: Icon(d.owner ? Icons.admin_panel_settings_outlined : Icons.visibility_outlined),
                  title: Text(d.isThis ? '${d.name} (${l10n.deviceThis})' : d.name),
                  subtitle: Text(
                    [
                      '${d.owner ? l10n.deviceRoleOwner : l10n.deviceRoleViewer} · ${pairedViaText(l10n, d.pairedVia)}',
                      l10n.deviceLastSeen(d.lastSeenAt == null ? l10n.neverHeard : agoText(l10n, d.lastSeenAt)),
                      l10n.devicePairedOn(
                        DateFormat.yMd(locale).format(DateTime.fromMillisecondsSinceEpoch(d.createdAt * 1000)),
                      ),
                    ].join('\n'),
                  ),
                  isThreeLine: true,
                  // This app's own token: revoking it here would lock this
                  // app out mid-action (the web UI's Devices screen can).
                  trailing: d.isThis
                      ? null
                      : IconButton(
                          tooltip: l10n.deviceRevoke,
                          icon: Icon(Icons.link_off, color: Theme.of(context).colorScheme.error),
                          onPressed: () => _revoke(context, ref, d),
                        ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _revoke(BuildContext context, WidgetRef ref, PairedDevice d) async {
    final l10n = AppLocalizations.of(context);
    if (!await confirm(context, l10n.deviceRevokeTitle(d.name), l10n.deviceRevokeBody, l10n.deviceRevoke)) return;
    if (!context.mounted) return;
    final backend = await ref.read(backendProvider(serverId).future);
    if (!context.mounted) return;
    final container = ProviderScope.containerOf(context);
    await runAction(context, () => backend.revokeDevice(d.id), done: l10n.deviceRevoked(d.name));
    container.invalidate(pairedDevicesProvider(serverId));
  }

  Future<void> _pair(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final name = TextEditingController();
    var owner = false;
    final go = await showDialog<bool>(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, set) => AlertDialog(
          title: Text(l10n.devicePairNew),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: name,
                  maxLength: 60,
                  decoration: InputDecoration(labelText: l10n.deviceName, hintText: l10n.deviceNameHint),
                ),
                const SizedBox(height: 8),
                Text(l10n.deviceRole, style: Theme.of(c).textTheme.titleSmall),
                RadioGroup<bool>(
                  groupValue: owner,
                  onChanged: (v) => set(() => owner = v ?? false),
                  child: Column(
                    children: [
                      RadioListTile(
                        contentPadding: EdgeInsets.zero,
                        value: false,
                        title: Text(l10n.deviceRoleViewer),
                        subtitle: Text(l10n.deviceRoleViewerHint),
                      ),
                      RadioListTile(
                        contentPadding: EdgeInsets.zero,
                        value: true,
                        title: Text(l10n.deviceRoleOwner),
                        subtitle: Text(l10n.deviceRoleOwnerHint),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l10n.cancel)),
            FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(l10n.devicePairCreate)),
          ],
        ),
      ),
    );
    final deviceName = name.text;
    disposeLater(name);
    if (go != true || !context.mounted) return;
    final backend = await ref.read(backendProvider(serverId).future);
    if (!context.mounted) return;
    final PairingCode code;
    try {
      code = await backend.issuePairingCode(owner: owner, deviceName: deviceName);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(actionErrorText(l10n, e))));
      }
      return;
    }
    if (!context.mounted) return;
    final container = ProviderScope.containerOf(context);
    final paired = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      builder: (_) => PairingCodeSheet(backend: backend, code: code),
    );
    container.invalidate(pairedDevicesProvider(serverId));
    if (!context.mounted) return;
    if (paired == true) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.devicePaired)));
    }
  }
}

/// The QR and the code until the new device used it, it expired or the
/// owner cancelled it. Answers true when a device paired with it.
class PairingCodeSheet extends StatefulWidget {
  const PairingCodeSheet({super.key, required this.backend, required this.code, this.now});
  final MeshBackend backend;
  final PairingCode code;

  /// Clock for tests.
  final DateTime Function()? now;

  @override
  State<PairingCodeSheet> createState() => _PairingCodeSheetState();
}

class _PairingCodeSheetState extends State<PairingCodeSheet> {
  Timer? _tick;
  Timer? _poll;
  bool _polling = false;
  bool _expired = false;

  /// The server said it was used, expired or cancelled.
  bool _done = false;

  int get _left {
    final now = (widget.now ?? DateTime.now)().millisecondsSinceEpoch ~/ 1000;
    return widget.code.expiresAt - now;
  }

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _expired = _expired || _left <= 0);
      if (_expired) _tick?.cancel();
    });
    _poll = Timer.periodic(const Duration(seconds: 2), (_) => _check());
  }

  void _stop() {
    _tick?.cancel();
    _poll?.cancel();
  }

  @override
  void dispose() {
    _stop();
    super.dispose();
  }

  Future<void> _check() async {
    // Asked also after the local countdown ended: the phone's clock may run
    // ahead of the server's.
    if (_polling || _done) return;
    _polling = true;
    try {
      final s = await widget.backend.pairingCodeState();
      if (!mounted) return;
      if (s == PairingCodeState.used) {
        _stop();
        _done = true;
        Navigator.pop(context, true);
      } else if (s == PairingCodeState.expired || s == PairingCodeState.none) {
        // Expired, or cancelled elsewhere (the web UI).
        _stop();
        _done = true;
        setState(() => _expired = true);
      }
    } catch (_) {
      // Keep asking: the network may come back.
    } finally {
      _polling = false;
    }
  }

  /// Leaving the sheet any way but by a pairing ends the code on the server:
  /// nobody who saw the screen can use it afterwards.
  void _cancelOnServer() {
    if (_done) return;
    _done = true;
    // A failure leaves it to expire.
    unawaited(widget.backend.cancelPairingCode().catchError((Object _) {}));
  }

  Future<void> _cancel() async {
    _stop();
    _cancelOnServer();
    if (mounted) Navigator.pop(context, false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final left = _left.clamp(0, 1 << 30);
    final mm = (left ~/ 60).toString();
    final ss = (left % 60).toString().padLeft(2, '0');
    return PopScope(
      // The system back gesture cancels the code too.
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _cancel();
      },
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.code.owner ? l10n.devicePairTitleOwner : l10n.devicePairTitleViewer,
                style: Theme.of(context).textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              if (widget.code.deviceName != null) Text(widget.code.deviceName!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              if (_expired)
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(l10n.devicePairExpired, textAlign: TextAlign.center),
                )
              else ...[
                Container(
                  color: Colors.white,
                  padding: const EdgeInsets.all(12),
                  child: BarcodeView(widget.code.qrPayload, width: 240, semanticLabel: l10n.qrCode),
                ),
                const SizedBox(height: 12),
                Text(l10n.devicePairCode, style: Theme.of(context).textTheme.bodySmall),
                SelectableText(
                  widget.code.code,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontFamily: 'monospace', letterSpacing: 2),
                ),
                const SizedBox(height: 8),
                Text(l10n.devicePairExpiresIn('$mm:$ss'), textAlign: TextAlign.center),
                const SizedBox(height: 8),
                Text(l10n.devicePairHint, style: Theme.of(context).textTheme.bodySmall, textAlign: TextAlign.center),
              ],
              const SizedBox(height: 12),
              _expired
                  ? FilledButton(onPressed: _cancel, child: Text(l10n.close))
                  : OutlinedButton(onPressed: _cancel, child: Text(l10n.devicePairCancel)),
            ],
          ),
        ),
      ),
    );
  }
}
