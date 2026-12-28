// Every packet the phone's radio hears, as it comes. Nothing is stored: the list
// lives as long as the screen, and the engine is told when nobody watches.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mc_protocol/mc_protocol.dart' show PayloadType, maxLoggedPacket;

import '../../app_providers.dart';
import '../../core/backend/mesh_backend.dart';
import '../../l10n/app_localizations.dart';
import '../common/ui_helpers.dart';

/// Packets kept on the screen.
const maxPacketsShown = 300;

class PacketLogPage extends ConsumerStatefulWidget {
  const PacketLogPage({super.key, required this.deviceId});
  final String deviceId;

  @override
  ConsumerState<PacketLogPage> createState() => _PacketLogPageState();
}

class _PacketLogPageState extends ConsumerState<PacketLogPage> {
  /// The newest first.
  final _packets = <HeardPacketInfo>[];
  StreamSubscription<HeardPacketInfo>? _sub;
  late final AppLifecycleListener _life;
  bool _paused = false, _visible = true;

  @override
  void initState() {
    super.initState();
    _life = AppLifecycleListener(onHide: () => _show(false), onShow: () => _show(true));
    unawaited(_listen());
  }

  @override
  void dispose() {
    _visible = false;
    _life.dispose();
    unawaited(_sub?.cancel());
    super.dispose();
  }

  void _show(bool visible) {
    _visible = visible;
    unawaited(_listen());
  }

  /// Listens when it should, and only then.
  Future<void> _listen() async {
    final MeshBackend b;
    try {
      b = await ref.read(backendProvider(widget.deviceId).future);
    } catch (_) {
      return; // the radio was removed
    }
    if (!_visible || _paused) {
      unawaited(_sub?.cancel());
      _sub = null;
      return;
    }
    _sub ??= b.watchPackets().listen((p) => setState(() {
          _packets.insert(0, p);
          if (_packets.length > maxPacketsShown) _packets.removeLast();
        }));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final offline = ref.watch(statusProvider(widget.deviceId)).value?.link != LinkState.live;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.packetsTitle), actions: [
        InfoHint(l10n.packetsHint(maxPacketsShown, maxLoggedPacket)),
        IconButton(
          key: const Key('packets-pause'),
          tooltip: _paused ? l10n.packetsResume : l10n.packetsPause,
          icon: Icon(_paused ? Icons.play_arrow : Icons.pause),
          onPressed: () {
            setState(() => _paused = !_paused);
            unawaited(_listen());
          },
        ),
        IconButton(
          key: const Key('packets-clear'),
          tooltip: l10n.packetsClear,
          icon: const Icon(Icons.delete_sweep_outlined),
          onPressed: _packets.isEmpty ? null : () => setState(_packets.clear),
        ),
      ]),
      body: SafeArea(
        child: Column(children: [
          if (offline)
            ListTile(leading: const Icon(Icons.link_off), title: Text(l10n.radioNotConnectedRadio)),
          Expanded(
            child: _packets.isEmpty
                ? Center(
                    child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Text(offline ? '' : l10n.packetsWaiting, textAlign: TextAlign.center)))
                : ListView.separated(
                    itemCount: _packets.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (_, i) => _PacketTile(_packets[i]),
                  ),
          ),
        ]),
      ),
    );
  }
}

class _PacketTile extends StatelessWidget {
  const _PacketTile(this.p);
  final HeardPacketInfo p;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final small = theme.textTheme.bodySmall;
    final read = p.type != null;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
            child: Text(
              [packetTypeLabel(l10n, p.type), ?p.channel, if (p.cut) l10n.packetsCut].join(' · '),
              style: theme.textTheme.titleSmall,
            ),
          ),
          Text(DateFormat.Hms().format(p.at), style: small),
        ]),
        if (p.text != null) Text(p.text!, maxLines: 3, overflow: TextOverflow.ellipsis),
        if (read)
          Text(
            [
              p.flood ? l10n.packetsFlood : l10n.packetsDirect,
              if (p.type != PayloadType.trace) l10n.packetsHops(p.hops),
              if (p.path.isNotEmpty) p.path.join(','),
              if (p.scoped) p.region == null ? l10n.packetsRegionUnknown : l10n.packetsRegion(p.region!),
            ].join(' · '),
            style: small,
          ),
        Text('SNR ${p.snr.toStringAsFixed(2)} dB · RSSI ${p.rssi} dBm · ${l10n.packetsBytes(p.size)}', style: small),
      ]),
    );
  }
}

String packetTypeLabel(AppLocalizations l10n, int? type) => switch (type) {
      null => l10n.packetUnknown,
      PayloadType.req => l10n.packetReq,
      PayloadType.response => l10n.packetResponse,
      PayloadType.txtMsg => l10n.packetText,
      PayloadType.ack => l10n.packetAck,
      PayloadType.advert => l10n.packetAdvert,
      PayloadType.grpTxt => l10n.packetChannel,
      PayloadType.grpData => l10n.packetChannelData,
      PayloadType.anonReq => l10n.packetAnonReq,
      PayloadType.path => l10n.packetPath,
      PayloadType.trace => l10n.packetTrace,
      PayloadType.multipart => l10n.packetMultipart,
      PayloadType.control => l10n.packetControl,
      PayloadType.rawCustom => l10n.packetCustom,
      final t => '0x${t.toRadixString(16)}',
    };
