// How the server sends messages (T24): the DM retries, as the web UI's
// Settings > Messages has them, with its hints behind (i); and, from
// revision 13, the automatic resend of channel messages no repeater
// repeated (T25).
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app_providers.dart';
import '../../core/backend/mesh_backend.dart';
import '../../l10n/app_localizations.dart';
import '../common/ui_helpers.dart';

class MessageSettingsPage extends ConsumerStatefulWidget {
  const MessageSettingsPage({super.key, required this.serverId});
  final String serverId;

  @override
  ConsumerState<MessageSettingsPage> createState() => _MessageSettingsPageState();
}

class _MessageSettingsPageState extends ConsumerState<MessageSettingsPage> {
  DmRetrySettings? _stored;
  Object? _error;
  bool _busy = false;
  final _fields = {for (final f in DmRetryField.values) f: TextEditingController()};

  /// Null: the server has no such setting (before revision 13).
  ChannelResendSettings? _resend;
  bool _resendOn = true;
  final _delay = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    for (final c in _fields.values) {
      c.dispose();
    }
    _delay.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final b = await ref.read(backendProvider(widget.serverId).future);
      final s = await b.dmRetry();
      Capabilities caps;
      try {
        caps = await b.loadCapabilities();
      } catch (_) {
        caps = Capabilities.unknown; // not known now: the retries alone
      }
      final r = caps.has(Cap.channelResend) ? await b.channelResend() : null;
      if (!mounted) return;
      _show(s);
      if (r != null) _showResend(r);
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  void _show(DmRetrySettings s) => setState(() {
        _stored = s;
        for (final f in DmRetryField.values) {
          _fields[f]!.text = '${s[f]}';
        }
      });

  void _showResend(ChannelResendSettings r) => setState(() {
        _resend = r;
        _resendOn = r.enabled;
        _delay.text = '${r.delay}';
      });

  int? get _delayValue {
    final v = int.tryParse(_delay.text.trim());
    return v == null || v < ChannelResendSettings.delayMin || v > ChannelResendSettings.delayMax ? null : v;
  }

  bool get _resendChanged {
    final r = _resend;
    if (r == null || _delayValue == null) return false;
    return r.enabled != _resendOn || r.delay != _delayValue;
  }

  int? _value(DmRetryField f) {
    final v = int.tryParse(_fields[f]!.text.trim());
    return v == null || v < f.min || v > f.max ? null : v;
  }

  bool get _valid => DmRetryField.values.every((f) => _value(f) != null);

  Map<DmRetryField, int> get _changes {
    final stored = _stored;
    if (stored == null || !_valid) return const {};
    return {
      for (final f in DmRetryField.values)
        if (_value(f) != stored[f]) f: _value(f)!,
    };
  }

  bool get _canSave =>
      (_changes.isNotEmpty || _resendChanged) && _valid && (_resend == null || _delayValue != null);

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final changes = _changes;
    final resend = _resendChanged;
    if (!_canSave) return;
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final b = await ref.read(backendProvider(widget.serverId).future);
      if (changes.isNotEmpty) {
        final s = await b.setDmRetry(changes);
        if (mounted) _show(s);
      }
      if (resend) {
        final was = _resend!;
        final r = await b.setChannelResend(
          enabled: _resendOn != was.enabled ? _resendOn : null,
          delay: _delayValue != was.delay ? _delayValue : null,
        );
        if (mounted) _showResend(r);
      }
      if (!mounted) return;
      messenger.showSnackBar(SnackBar(
          content: Text(ref.read(deviceProvider(widget.serverId)) != null
              ? l10n.messageSettingsSavedRadio
              : l10n.messageSettingsSaved)));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(actionErrorText(l10n, e))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _label(AppLocalizations l10n, DmRetryField f) => switch (f) {
        DmRetryField.directMaxRetries => l10n.dmRetryDirectRetries,
        DmRetryField.directFloodRetries => l10n.dmRetryFloodAfterDirect,
        DmRetryField.directInterval => l10n.dmRetryInterval,
        DmRetryField.floodMaxRetries => l10n.dmRetryFloodRetries,
        DmRetryField.floodInterval => l10n.dmRetryInterval,
        DmRetryField.gracePeriod => l10n.dmRetryGrace,
      };

  String _hint(AppLocalizations l10n, DmRetryField f, bool radio) => switch (f) {
        DmRetryField.directMaxRetries => l10n.dmRetryDirectRetriesHint,
        DmRetryField.directFloodRetries =>
          radio ? l10n.dmRetryFloodAfterDirectHintRadio : l10n.dmRetryFloodAfterDirectHint,
        DmRetryField.directInterval => l10n.dmRetryDirectIntervalHint,
        DmRetryField.floodMaxRetries => radio ? l10n.dmRetryFloodRetriesHintRadio : l10n.dmRetryFloodRetriesHint,
        DmRetryField.floodInterval => l10n.dmRetryFloodIntervalHint,
        DmRetryField.gracePeriod => l10n.dmRetryGraceHint,
      };

  Widget _field(AppLocalizations l10n, DmRetryField f, bool owner) {
    final bad = _value(f) == null;
    return ListTile(
      key: Key('dm-retry-${f.name}'),
      title: Row(children: [
        Flexible(child: Text(_label(l10n, f))),
        InfoHint(_hint(l10n, f, isRadioNow(ref, widget.serverId))),
      ]),
      subtitle: bad ? Text(l10n.valueRange(f.min, f.max), style: TextStyle(color: Theme.of(context).colorScheme.error)) : null,
      trailing: SizedBox(
        width: 84,
        child: TextField(
          controller: _fields[f],
          enabled: owner && !_busy,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          textAlign: TextAlign.end,
          decoration: const InputDecoration(isDense: true, border: OutlineInputBorder()),
          onChanged: (_) => setState(() {}),
        ),
      ),
    );
  }

  List<Widget> _resendSection(AppLocalizations l10n, bool owner) {
    final bad = _delayValue == null;
    return [
      const Divider(height: 32),
      _header(l10n.channelResendTitle),
      SwitchListTile(
        key: const Key('channel-resend-on'),
        title: Row(children: [
          Flexible(child: Text(l10n.channelResendOn)),
          InfoHint(isRadioNow(ref, widget.serverId) ? l10n.channelResendHintRadio : l10n.channelResendHint),
        ]),
        value: _resendOn,
        onChanged: owner && !_busy ? (v) => setState(() => _resendOn = v) : null,
      ),
      ListTile(
        key: const Key('channel-resend-delay'),
        enabled: _resendOn,
        title: Row(children: [
          Flexible(child: Text(l10n.channelResendDelay)),
          InfoHint(l10n.channelResendDelayHint),
        ]),
        subtitle: bad
            ? Text(l10n.valueRange(ChannelResendSettings.delayMin, ChannelResendSettings.delayMax),
                style: TextStyle(color: Theme.of(context).colorScheme.error))
            : null,
        trailing: SizedBox(
          width: 84,
          child: TextField(
            controller: _delay,
            enabled: owner && !_busy && _resendOn,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            textAlign: TextAlign.end,
            decoration: const InputDecoration(isDense: true, border: OutlineInputBorder()),
            onChanged: (_) => setState(() {}),
          ),
        ),
      ),
    ];
  }

  Widget _header(String text) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
        child: Text(text.toUpperCase(),
            style: Theme.of(context).textTheme.labelMedium?.copyWith(color: Theme.of(context).colorScheme.primary)),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final owner = ref.watch(roleProvider(widget.serverId)).value == DeviceRole.owner;
    final radio = isRadioNow(ref, widget.serverId);
    final stored = _stored;
    Widget body;
    if (stored == null && _error != null) {
      body = ListView(children: [
        ListTile(
          leading: Icon(Icons.error_outline, color: Theme.of(context).colorScheme.error),
          title: Text(actionErrorText(l10n, _error!)),
          trailing: TextButton(onPressed: _load, child: Text(l10n.retry)),
        ),
      ]);
    } else if (stored == null) {
      body = const Center(child: CircularProgressIndicator());
    } else {
      body = ListView(padding: EdgeInsets.only(bottom: 16 + MediaQuery.paddingOf(context).bottom), children: [
        _header(l10n.dmRetryTitle),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(radio ? l10n.dmRetryIntroRadio : l10n.dmRetryIntro, style: Theme.of(context).textTheme.bodySmall),
        ),
        _header(l10n.dmRetryDirectHeader),
        for (final f in [DmRetryField.directMaxRetries, DmRetryField.directFloodRetries, DmRetryField.directInterval])
          _field(l10n, f, owner),
        _header(l10n.dmRetryFloodHeader),
        for (final f in [DmRetryField.floodMaxRetries, DmRetryField.floodInterval]) _field(l10n, f, owner),
        // A radio's answers count at any time: nothing to wait for.
        if (!radio) ...[
          _header(l10n.dmRetryOtherHeader),
          _field(l10n, DmRetryField.gracePeriod, owner),
        ],
        if (_resend != null) ..._resendSection(l10n, owner),
      ]);
    }
    return Scaffold(
      appBar: AppBar(title: Text(l10n.messageSettingsTitle), actions: [
        if (owner && stored != null)
          TextButton(
            onPressed: _busy || !_canSave ? null : _save,
            child: Text(l10n.save),
          ),
      ]),
      body: body,
    );
  }
}
