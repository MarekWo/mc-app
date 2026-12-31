// What becomes of nodes heard for the first time: asked once for a radio that
// was just added, as soon as it is linked, for the radio keeps a part of it.
// The size of its path hashes is set at the same moment, without a question.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app_providers.dart';
import '../../../core/backend/mesh_backend.dart';
import '../../../core/log.dart';
import '../../../l10n/app_localizations.dart';
import '../../common/ui_helpers.dart';
import '../../radio/radio_providers.dart';

enum NewNodes { phone, ask, radio }

/// Asks over [child] when it is on top and the radio is there.
class NewNodesAsker extends ConsumerStatefulWidget {
  const NewNodesAsker({super.key, required this.deviceId, required this.child});
  final String deviceId;
  final Widget child;

  @override
  ConsumerState<NewNodesAsker> createState() => _NewNodesAskerState();
}

class _NewNodesAskerState extends ConsumerState<NewNodesAsker> {
  bool _asking = false;

  /// Tried in this session of the radio; one that failed is tried in the next.
  bool _hashesTried = false;

  /// A new radio has 1 byte per hop, too few to tell repeaters apart.
  Future<void> _widenHashes() async {
    final config = ref.read(configProvider.notifier);
    try {
      final b = await ref.read(backendProvider(widget.deviceId).future);
      final now = (await b.radioDetails())?.hashSize;
      if (now == null) return;
      if (now == 1) {
        final done = (await b.configureRadio(hashSize: 2)).fields['hash_size'];
        Log('new_radio').i('hash_size', {'applied': done?.applied, 'err': done?.error});
        if (mounted) ref.invalidate(radioDetailsProvider(widget.deviceId));
        // Refused: firmware before 1.14 has only 1 byte. Not asked again.
        if (!(done?.applied ?? false) && done?.error != 'radio_rejected') return;
      }
      await config.hashesSeenTo(widget.deviceId);
    } catch (e) {
      Log('new_radio').i('hash_size_failed', {'err': e is ActionFailed ? e.code : e.runtimeType});
    }
  }

  Future<void> _ask() async {
    final config = ref.read(configProvider.notifier);
    await showDialog<void>(
        context: context, barrierDismissible: false, builder: (_) => NewNodesDialog(deviceId: widget.deviceId));
    await config.newNodesAsked(widget.deviceId);
    if (mounted) setState(() => _asking = false);
  }

  @override
  Widget build(BuildContext context) {
    final wanted = ref.watch(deviceProvider(widget.deviceId).select((d) => d?.askNewNodes ?? false));
    if (wanted && !_asking && (ModalRoute.of(context)?.isCurrent ?? true)) {
      final status = ref.watch(statusProvider(widget.deviceId)).value;
      if (status?.link == LinkState.live && !(status?.syncing ?? false)) {
        _asking = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) unawaited(_ask());
        });
      }
    }
    if (ref.watch(deviceProvider(widget.deviceId).select((d) => d?.widerHashes ?? false))) {
      final status = ref.watch(statusProvider(widget.deviceId)).value;
      if (status?.link != LinkState.live) {
        _hashesTried = false;
      } else if (!_hashesTried && !(status?.syncing ?? false)) {
        _hashesTried = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) unawaited(_widenHashes());
        });
      }
    }
    return widget.child;
  }
}

class NewNodesDialog extends ConsumerStatefulWidget {
  const NewNodesDialog({super.key, required this.deviceId});
  final String deviceId;

  @override
  ConsumerState<NewNodesDialog> createState() => _NewNodesDialogState();
}

class _NewNodesDialogState extends ConsumerState<NewNodesDialog> {
  NewNodes _choice = NewNodes.phone;
  bool _busy = false;
  String? _error;

  Future<void> _save() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final b = await ref.read(backendProvider(widget.deviceId).future);
      await b.setAutoAddPolicy(manual: _choice != NewNodes.radio, autoIgnore: _choice == NewNodes.phone);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = actionErrorText(AppLocalizations.of(context), e);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final small = Theme.of(context).textTheme.bodySmall;
    return PopScope(
      canPop: !_busy,
      child: AlertDialog(
        title: Text(l10n.newNodesTitle),
        contentPadding: const EdgeInsets.fromLTRB(0, 16, 0, 0),
        content: SingleChildScrollView(
          child: RadioGroup<NewNodes>(
            groupValue: _choice,
            onChanged: (v) {
              if (!_busy && v != null) setState(() => _choice = v);
            },
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              for (final (value, title, text) in [
                (NewNodes.phone, l10n.newNodesPhone, l10n.newNodesPhoneHint),
                (NewNodes.ask, l10n.newNodesAsk, l10n.newNodesAskHint),
                (NewNodes.radio, l10n.newNodesRadio, l10n.newNodesRadioHint),
              ])
                RadioListTile<NewNodes>(value: value, title: Text(title), subtitle: Text(text)),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                child: Text('${l10n.newNodesFirstMessage}\n\n${l10n.newNodesWhere}', style: small),
              ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                  child: Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                ),
            ]),
          ),
        ),
        actions: [
          TextButton(onPressed: _busy ? null : () => Navigator.pop(context), child: Text(l10n.newNodesLeave)),
          FilledButton(onPressed: _busy ? null : _save, child: Text(l10n.save)),
        ],
      ),
    );
  }
}
