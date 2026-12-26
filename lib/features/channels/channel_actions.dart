// Adding and joining channels (stage 4.7): a new private channel, a #hashtag
// channel, a meshcore://channel/add link (QR, paste, another app, a share
// card), a typed name and key. Everything that comes from outside is shown
// for confirmation before the radio is written.
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_zxing/scanner.dart';
import 'package:material_ui/material_ui.dart';

import '../../app_providers.dart';
import '../../core/backend/mesh_backend.dart';
import '../../l10n/app_localizations.dart';
import '../common/ui_helpers.dart';
import '../contacts/add_contact.dart' show disposeLater;
import '../conversations/messages_page.dart';

/// Channel slots of the radio: used and all (the Public one included).
class ChannelSlots {
  const ChannelSlots(this.used, this.max);
  final int used;
  final int max;
  int get free => max - used < 0 ? 0 : max - used;
  bool get full => free == 0;
}

/// The radio's channel slots (GET /device); null when not known.
Future<ChannelSlots?> channelSlots(MeshBackend backend) async {
  try {
    final d = await backend.radioDetails();
    final used = d?.channelsUsed;
    final max = d?.channelsMax;
    if (used == null || max == null || max <= 0) return null;
    return ChannelSlots(used, max);
  } catch (_) {
    return null;
  }
}

/// The conversation of [invite] when the radio has that channel already
/// (same key; for a #name its own key).
String? joinedConversation(List<ConversationSummary> list, ChannelInvite invite) {
  final id = invite.channelId;
  if (id == null) return null;
  for (final c in list) {
    if (c.kind == ConversationKind.channel && c.id == 'c:$id') return c.id;
  }
  return null;
}

/// Another channel with [invite]'s name but another key: joining it would
/// make two channels of one name (the web UI refuses it too).
ConversationSummary? nameTakenBy(List<ConversationSummary> list, ChannelInvite invite) {
  final id = invite.channelId;
  final name = invite.name.trim().toLowerCase();
  for (final c in list) {
    if (c.kind != ConversationKind.channel) continue;
    if (id != null && c.id == 'c:$id') return null;
    // An id from the name (`n…`): the server does not know its key, so it
    // may be this very channel; the server tells (channel_exists opens it).
    if (c.id.startsWith('c:n')) continue;
    if (c.name.trim().toLowerCase() == name) return c;
  }
  return null;
}

void _say(BuildContext context, String text) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

void _open(BuildContext context, String serverId, String conversationId) =>
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => MessagesPage(serverId: serverId, conversationId: conversationId),
    ));

/// Shows a spinner over the screen while [work] runs.
Future<T> _busy<T>(BuildContext context, Future<T> Function() work) async {
  final nav = Navigator.of(context, rootNavigator: true);
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => const PopScope(canPop: false, child: Center(child: CircularProgressIndicator())),
  );
  try {
    return await work();
  } finally {
    nav.pop();
  }
}

/// The "+" of the chats list: what to add, and the radio's free slots.
Future<void> showAddChannelSheet(BuildContext context, WidgetRef ref, String serverId) async {
  final l10n = AppLocalizations.of(context);
  final backend = await ref.read(backendProvider(serverId).future);
  if (!context.mounted) return;
  final slotsRead = channelSlots(backend);
  final choice = await showModalBottomSheet<String>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (ctx) => SafeArea(
      child: FutureBuilder<ChannelSlots?>(
        future: slotsRead,
        builder: (ctx, snap) {
          final slots = snap.data;
          final full = slots?.full ?? false;
          return SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
                child: Text(l10n.channelAddTitle, style: Theme.of(ctx).textTheme.titleMedium),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Text(
                  snap.connectionState != ConnectionState.done
                      ? l10n.channelSlotsLoading
                      : slots == null
                          ? l10n.channelSlotsUnknown
                          : full
                              ? l10n.channelSlotsFull(slots.max)
                              : l10n.channelSlotsFree(slots.free, slots.max),
                  style: TextStyle(color: full ? Theme.of(ctx).colorScheme.error : null),
                ),
              ),
              ListTile(
                enabled: !full,
                leading: const Icon(Icons.tag),
                title: Text(l10n.channelJoinHashtag),
                subtitle: Text(l10n.channelJoinHashtagHint),
                onTap: () => Navigator.pop(ctx, 'hashtag'),
              ),
              ListTile(
                enabled: !full,
                leading: const Icon(Icons.qr_code_scanner),
                title: Text(l10n.channelScanQr),
                onTap: () => Navigator.pop(ctx, 'scan'),
              ),
              ListTile(
                enabled: !full,
                leading: const Icon(Icons.link),
                title: Text(l10n.channelPasteLink),
                onTap: () => Navigator.pop(ctx, 'paste'),
              ),
              ListTile(
                enabled: !full,
                leading: const Icon(Icons.vpn_key_outlined),
                title: Text(l10n.channelJoinByKey),
                subtitle: Text(l10n.channelJoinByKeyHint),
                onTap: () => Navigator.pop(ctx, 'key'),
              ),
              ListTile(
                enabled: !full,
                leading: const Icon(Icons.lock_outline),
                title: Text(l10n.channelCreatePrivate),
                subtitle: Text(l10n.channelCreatePrivateHint),
                onTap: () => Navigator.pop(ctx, 'new'),
              ),
            ]),
          );
        },
      ),
    ),
  );
  if (choice == null || !context.mounted) return;
  switch (choice) {
    case 'hashtag':
      final name = await _askName(context, hashtag: true);
      if (name == null || !context.mounted) return;
      await confirmJoinChannel(context, ref, serverId, ChannelInvite(name: name));
    case 'scan':
      await scanAndJoinChannel(context, ref, serverId);
    case 'paste':
      await pasteAndJoinChannel(context, ref, serverId);
    case 'key':
      final invite = await _askNameAndKey(context);
      if (invite == null || !context.mounted) return;
      await confirmJoinChannel(context, ref, serverId, invite);
    case 'new':
      final name = await _askName(context, hashtag: false);
      if (name == null || !context.mounted) return;
      final list = ref.read(conversationsProvider(serverId)).value ?? const <ConversationSummary>[];
      final taken = nameTakenBy(list, ChannelInvite(name: name));
      // The server would answer channel_exists and the old channel (whose
      // key others may have) would open instead of a new one.
      if (taken != null) return _say(context, l10n.channelNameExists(taken.name));
      await _add(context, ref, serverId, ChannelInvite(name: name), created: true);
  }
}

String? _nameErrorText(AppLocalizations l10n, String name, {required bool hasKey}) =>
    switch (channelNameError(name, hasKey: hasKey)) {
      null => null,
      ChannelNameError.empty => l10n.channelNameEmpty,
      ChannelNameError.tooLong => l10n.channelNameTooLong,
      ChannelNameError.badChars => hasKey || name.trim().startsWith('#') ? l10n.channelNameControl : l10n.channelNameChars,
    };

/// A channel name: a #hashtag (the # is put in front) or a new private one.
Future<String?> _askName(BuildContext context, {required bool hashtag}) async {
  final l10n = AppLocalizations.of(context);
  final ctl = TextEditingController();
  final r = await showDialog<String>(
    context: context,
    builder: (c) => StatefulBuilder(builder: (c, set) {
      String value() {
        final t = ctl.text.trim();
        return hashtag && t.isNotEmpty && !t.startsWith('#') ? '#$t' : t;
      }

      final err = ctl.text.trim().isEmpty ? null : _nameErrorText(l10n, value(), hasKey: false);
      final ok = ctl.text.trim().isNotEmpty && err == null;
      return AlertDialog(
        title: Text(hashtag ? l10n.channelJoinHashtag : l10n.channelCreatePrivate),
        content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          TextField(
            controller: ctl,
            autofocus: true,
            autocorrect: false,
            inputFormatters: [FilteringTextInputFormatter.deny(RegExp(r'[\n\r]'))],
            decoration: InputDecoration(
              labelText: l10n.channelName,
              prefixText: hashtag && !ctl.text.trimLeft().startsWith('#') ? '#' : null,
              helperText: hashtag ? l10n.channelHashtagCaseHint : l10n.channelNameCharsHint,
              helperMaxLines: 3,
              errorText: err,
            ),
            onChanged: (_) => set(() {}),
            onSubmitted: ok ? (_) => Navigator.pop(c, value()) : null,
          ),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: Text(l10n.cancel)),
          FilledButton(
            onPressed: ok ? () => Navigator.pop(c, value()) : null,
            child: Text(hashtag ? l10n.next : l10n.channelCreate),
          ),
        ],
      );
    }),
  );
  disposeLater(ctl);
  return r;
}

/// Name and key typed in (the web UI's "join existing"): the key may be
/// left out for a #name.
Future<ChannelInvite?> _askNameAndKey(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  final name = TextEditingController();
  final key = TextEditingController();
  final r = await showDialog<ChannelInvite>(
    context: context,
    builder: (c) => StatefulBuilder(builder: (c, set) {
      final n = name.text.trim();
      final k = key.text.trim().toLowerCase();
      final keyErr = k.isEmpty
          ? (n.isNotEmpty && !n.startsWith('#') ? l10n.channelKeyRequired : null)
          : switch (channelKeyError(k)) {
              null => null,
              ChannelKeyError.format => l10n.channelKeyFormat,
              ChannelKeyError.allZero => l10n.channelKeyZero,
            };
      final nameErr = n.isEmpty ? null : _nameErrorText(l10n, n, hasKey: true);
      final ok = n.isNotEmpty && nameErr == null && keyErr == null;
      return AlertDialog(
        title: Text(l10n.channelJoinByKey),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(
            controller: name,
            autofocus: true,
            autocorrect: false,
            decoration: InputDecoration(labelText: l10n.channelName, errorText: nameErr),
            onChanged: (_) => set(() {}),
          ),
          TextField(
            controller: key,
            autocorrect: false,
            maxLength: 32,
            style: const TextStyle(fontFamily: 'monospace'),
            inputFormatters: [FilteringTextInputFormatter.allow(RegExp('[0-9a-fA-F]'))],
            decoration: InputDecoration(
              labelText: l10n.channelKeyLabel,
              helperText: l10n.channelKeyOptionalHashtag,
              helperMaxLines: 2,
              errorText: keyErr,
            ),
            onChanged: (_) => set(() {}),
          ),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: Text(l10n.cancel)),
          FilledButton(
            onPressed: ok ? () => Navigator.pop(c, ChannelInvite(name: n, key: k.isEmpty ? null : k)) : null,
            child: Text(l10n.next),
          ),
        ],
      );
    }),
  );
  disposeLater(name);
  disposeLater(key);
  return r;
}

/// A channel invite from a scanned or pasted text: a meshcore:// channel
/// link or a #name.
ChannelInvite? parseChannelText(String text) {
  final t = text.trim();
  final link = ChannelInvite.parseLink(t);
  if (link != null) return link;
  if (t.startsWith('#') && !t.contains(RegExp(r'\s')) && channelNameError(t, hasKey: false) == null) {
    return ChannelInvite(name: t);
  }
  return null;
}

Future<void> scanAndJoinChannel(BuildContext context, WidgetRef ref, String serverId) async {
  final l10n = AppLocalizations.of(context);
  final code = await scanBarcode(context, formats: {BarcodeFormat.qrCode}, hint: l10n.channelScanHint);
  if (code == null || !context.mounted) return;
  final invite = parseChannelText(code.text);
  if (invite == null) return _say(context, l10n.channelNotALink);
  await confirmJoinChannel(context, ref, serverId, invite);
}

Future<void> pasteAndJoinChannel(BuildContext context, WidgetRef ref, String serverId) async {
  final l10n = AppLocalizations.of(context);
  final clip = (await Clipboard.getData(Clipboard.kTextPlain))?.text ?? '';
  if (!context.mounted) return;
  final ctl = TextEditingController(text: parseChannelText(clip) != null ? clip.trim() : '');
  final text = await showDialog<String>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(l10n.channelPasteLink),
      content: TextField(
        controller: ctl,
        minLines: 2,
        maxLines: 5,
        autocorrect: false,
        decoration: InputDecoration(hintText: l10n.channelLinkHint),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c), child: Text(l10n.cancel)),
        FilledButton(onPressed: () => Navigator.pop(c, ctl.text), child: Text(l10n.next)),
      ],
    ),
  );
  disposeLater(ctl);
  if (text == null || !context.mounted) return;
  final invite = parseChannelText(text);
  if (invite == null) return _say(context, l10n.channelNotALink);
  await confirmJoinChannel(context, ref, serverId, invite);
}

/// A #channel tapped in a message: opens it when the radio has it, else
/// offers to join it (owner). A viewer is told it is not on this radio.
Future<void> openOrJoinHashtag(BuildContext context, WidgetRef ref, String serverId, String name) async {
  final l10n = AppLocalizations.of(context);
  final tag = name.startsWith('#') ? name : '#$name';
  final list = ref.read(conversationsProvider(serverId)).value ?? const <ConversationSummary>[];
  final invite = ChannelInvite(name: tag);
  final joined = joinedConversation(list, invite);
  if (joined != null) return _open(context, serverId, joined);
  // The link in the text may differ in case from the channel on the radio
  // (another key then, but most likely meant): open that one.
  for (final c in list) {
    if (c.kind == ConversationKind.channel && c.name.toLowerCase() == tag.toLowerCase()) {
      return _open(context, serverId, c.id);
    }
  }
  if (!mayDo(ref, serverId, Cap.channelActions) || channelNameError(tag, hasKey: false) != null) {
    return _say(context, l10n.channelNotHere(tag.substring(1)));
  }
  await confirmJoinChannel(context, ref, serverId, invite);
}

/// What the user chose in the join sheet.
class _JoinChoice {
  const _JoinChoice({this.region, this.addRegion = false});

  /// A registry name to scope the channel to.
  final String? region;

  /// [region] is not in the registry yet: add it first.
  final bool addRegion;
}

/// Shows what [invite] is (kind, region scope, free slots, already joined)
/// and joins it on the user's word, then opens it.
Future<void> confirmJoinChannel(BuildContext context, WidgetRef ref, String serverId, ChannelInvite invite) async {
  final l10n = AppLocalizations.of(context);
  final DeviceRole role;
  try {
    role = await ref.read(roleProvider(serverId).future);
  } catch (e) {
    if (context.mounted) _say(context, channelErrorText(l10n, e));
    return;
  }
  if (!context.mounted) return;
  if (role != DeviceRole.owner) return _say(context, l10n.errForbidden);
  if (lacksNow(ref, serverId, Cap.channelActions)) return _say(context, l10n.errNotSupported);
  final list = ref.read(conversationsProvider(serverId)).value ?? const <ConversationSummary>[];
  final joined = joinedConversation(list, invite);
  if (joined != null) {
    _say(context, l10n.channelAlreadyJoined(invite.name));
    return _open(context, serverId, joined);
  }
  final backend = await ref.read(backendProvider(serverId).future);
  if (!context.mounted) return;
  final choice = await showModalBottomSheet<_JoinChoice>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _JoinSheet(
        backend: backend, invite: invite, taken: nameTakenBy(list, invite), radio: ref.read(deviceProvider(serverId)) != null),
  );
  if (choice == null || !context.mounted) return;
  await _add(context, ref, serverId, invite, region: choice.region, addRegion: choice.addRegion);
}

Future<void> _add(BuildContext context, WidgetRef ref, String serverId, ChannelInvite invite,
    {String? region, bool addRegion = false, bool created = false}) async {
  final l10n = AppLocalizations.of(context);
  final backend = await ref.read(backendProvider(serverId).future);
  if (!context.mounted) return;
  String conv;
  var already = false;
  try {
    conv = await _busy(context, () async {
      var r = region;
      if (addRegion && r != null) {
        try {
          r = (await backend.addRegion(r)).name;
        } on ActionFailed catch (e) {
          // Added meanwhile (409 conflict): its name is the one asked for.
          if (e.code != 'conflict' && e.code != 'region_exists') rethrow;
        }
      }
      try {
        return await backend.addChannel(invite, region: r);
      } on ActionFailed catch (e) {
        // Joining a channel the radio has (also a repeat after a lost
        // answer): open it. A new private channel never opens an old one.
        if (e.code == 'channel_exists' && e.channel != null && !created) {
          already = true;
          return 'c:${e.channel}';
        }
        rethrow;
      }
    });
  } catch (e) {
    if (!context.mounted) return;
    return _say(context, channelErrorText(l10n, e));
  }
  if (!context.mounted) return;
  _say(
    context,
    [
      already
          ? l10n.channelAlreadyJoined(invite.name)
          : created
              ? l10n.channelCreated(invite.name)
              : l10n.channelJoined(invite.name),
    ].join(' '),
  );
  _open(context, serverId, conv);
}

/// The message for a failed channel write.
String channelErrorText(AppLocalizations l10n, Object e) {
  if (e is ActionFailed) {
    final known = switch (e.code) {
      'no_free_slot' => l10n.errNoFreeSlot,
      'channel_exists' => l10n.errChannelExists,
      'channel_changed' => l10n.errChannelChanged,
      'protected' => l10n.errChannelProtected,
      'starting' => l10n.errRadioStarting,
      'key_unknown' => l10n.shareChannelNoKey,
      'invalid_request' => l10n.errInvalidRequest(e.message ?? e.code),
      _ => null,
    };
    if (known != null) return e.maybeDone ? '$known ${l10n.maybeDone}' : known;
  }
  return actionErrorText(l10n, e);
}

class _JoinSheet extends StatefulWidget {
  const _JoinSheet({required this.backend, required this.invite, required this.radio, this.taken});
  final MeshBackend backend;
  final ChannelInvite invite;
  final ConversationSummary? taken;

  /// Over a radio of the phone's own, no server.
  final bool radio;

  @override
  State<_JoinSheet> createState() => _JoinSheetState();
}

class _JoinSheetState extends State<_JoinSheet> {
  ChannelSlots? _slots;
  bool _slotsLoaded = false;

  /// The registry's name of the shared scope; null: not there (or none).
  String? _region;
  bool _regionsLoaded = false;
  bool _regionsFailed = false;
  bool _useRegion = true;

  @override
  void initState() {
    super.initState();
    channelSlots(widget.backend).then((s) {
      if (mounted) {
        setState(() {
          _slots = s;
          _slotsLoaded = true;
        });
      }
    });
    final scope = widget.invite.regionScope;
    if (scope == null) {
      _regionsLoaded = true;
    } else {
      widget.backend.regions().then((list) {
        if (mounted) {
          setState(() {
            _region = matchRegion(scope, [for (final r in list) r.name]);
            _regionsLoaded = true;
          });
        }
      }, onError: (Object _) {
        if (mounted) {
          setState(() {
            _regionsLoaded = true;
            _regionsFailed = true;
          });
        }
      });
    }
  }

  /// The scope as a registry name would be written (no leading #).
  String get _scopeName => widget.invite.regionScope!.trim().replaceFirst(RegExp(r'^#'), '');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final inv = widget.invite;
    final scope = inv.regionScope;
    final full = _slots?.full ?? false;
    final taken = widget.taken;
    final canJoin = _slotsLoaded && _regionsLoaded && !full && taken == null;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + MediaQuery.viewInsetsOf(context).bottom),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l10n.channelJoinTitle, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(inv.hashtag ? Icons.tag : Icons.lock_outline),
            title: Text(inv.name, style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text(inv.hashtag ? l10n.shareChannelHashtag : l10n.shareChannelPrivate),
          ),
          if (scope != null) ...[
            if (!_regionsLoaded)
              const LinearProgressIndicator()
            else if (_region != null)
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: _useRegion,
                onChanged: (v) => setState(() => _useRegion = v ?? false),
                title: Text(l10n.channelUseRegion(_region!)),
                subtitle: Text(l10n.channelRegionShared),
              )
            else if (_regionsFailed)
              Text(l10n.channelRegionsUnreadable(_scopeName), style: TextStyle(color: scheme.error))
            else
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: _useRegion,
                onChanged: (v) => setState(() => _useRegion = v ?? false),
                title: Text(l10n.channelAddRegion(_scopeName)),
                subtitle: Text(widget.radio
                    ? l10n.channelRegionUnknownRadio(_scopeName)
                    : l10n.channelRegionUnknown(_scopeName)),
              ),
          ],
          const SizedBox(height: 4),
          Text(
            !_slotsLoaded
                ? l10n.channelSlotsLoading
                : _slots == null
                    ? l10n.channelSlotsUnknown
                    : full
                        ? l10n.channelSlotsFull(_slots!.max)
                        : l10n.channelSlotsFree(_slots!.free, _slots!.max),
            style: TextStyle(color: full ? scheme.error : null),
          ),
          if (taken != null) ...[
            const SizedBox(height: 8),
            Text(l10n.channelNameTaken(taken.name), style: TextStyle(color: scheme.error)),
          ],
          const SizedBox(height: 12),
          Row(mainAxisAlignment: MainAxisAlignment.end, children: [
            TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
            const SizedBox(width: 8),
            FilledButton(
              onPressed: canJoin
                  ? () {
                      if (scope == null || !_useRegion || _regionsFailed) {
                        return Navigator.pop(context, const _JoinChoice());
                      }
                      Navigator.pop(
                        context,
                        _region != null
                            ? _JoinChoice(region: _region)
                            : _JoinChoice(region: _scopeName, addRegion: true),
                      );
                    }
                  : null,
              child: Text(l10n.channelJoin),
            ),
          ]),
        ]),
      ),
    );
  }
}
