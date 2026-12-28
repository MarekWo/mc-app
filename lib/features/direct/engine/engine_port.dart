// Messages between the UI and the radio engines in the service isolate. Plain
// maps, because the two are separate Flutter engines. Everything here may get
// lost while the other side is not there; docs/direct-mode-design.md, section 1.
import 'dart:async';

import 'package:mc_protocol/mc_protocol.dart' show CommandFailed, CommandTimeout, LinkDown, LinkTrouble, RadioRefused;

import '../../../core/backend/mesh_backend.dart';
import '../observer/observer_config.dart';
import '../observer/radio_observer.dart' show BrokerState;
import 'radio_engine.dart';

/// One end of the channel. The app's form goes through the foreground
/// service; tests use [EnginePort.pair].
abstract interface class EnginePort {
  void send(Map<String, Object?> message);

  /// A broadcast stream.
  Stream<Map<String, Object?>> get incoming;

  static (EnginePort, EnginePort) pair() {
    final a = StreamController<Map<String, Object?>>.broadcast();
    final b = StreamController<Map<String, Object?>>.broadcast();
    return (_PairPort(a.sink, b.stream), _PairPort(b.sink, a.stream));
  }
}

class _PairPort implements EnginePort {
  _PairPort(this._out, this.incoming);
  final StreamSink<Map<String, Object?>> _out;
  @override
  final Stream<Map<String, Object?>> incoming;
  @override
  void send(Map<String, Object?> message) => _out.add(message);
}

abstract final class _Kind {
  static const hello = 'hello';
  static const attach = 'attach';
  static const link = 'link';
  static const changed = 'changed';

  /// A packet heard, for a UI that watches.
  static const packet = 'packet';
  static const kick = 'kick';
  static const call = 'call';
  static const reply = 'reply';

  /// A call that may take minutes: it can report `progress` before its reply,
  /// and be cancelled.
  static const start = 'start';
  static const progress = 'progress';
  static const cancel = 'cancel';
}

/// What the UI can ask an engine for.
abstract final class EngineCall {
  /// Reads the radio's queue and changed contacts.
  static const refresh = 'refresh';

  static const addContact = 'add_contact';

  /// A signed advert from a link.
  static const importAdvert = 'import_advert';
  static const pushContacts = 'push_contacts';
  static const removeContact = 'remove_contact';
  static const setFlag = 'set_flag';
  static const setPath = 'set_path';
  static const resetPath = 'reset_path';
  static const shareAdvert = 'share_advert';
  static const autoAdd = 'auto_add';
  static const setAutoAdd = 'set_auto_add';
  static const addChannel = 'add_channel';
  static const deleteChannel = 'delete_channel';
  static const cancelRetry = 'cancel_retry';
  static const resend = 'resend';
  static const setDefaultRegion = 'set_default_region';
  static const configure = 'configure';
  static const setPin = 'set_pin';
  static const sendAdvert = 'send_advert';
  static const reboot = 'reboot';
  static const clock = 'clock';
  static const syncClock = 'sync_clock';
  static const stats = 'stats';
  static const ownTelemetry = 'own_telemetry';

  /// The radio's own console, Wi-Fi and key.
  static const ownConsole = 'own_console';
  static const wifi = 'wifi';
  static const setWifi = 'set_wifi';
  static const exportKey = 'export_key';
  static const importKey = 'import_key';
  static const factoryReset = 'factory_reset';

  /// The packets heard, for [packetLease].
  static const watchPackets = 'watch_packets';

  /// The observer's state now, and: read its settings again.
  static const observer = 'observer';
  static const loadObserver = 'load_observer';

  /// A room or a repeater.
  static const logout = 'logout';

  // Started, not called: these wait for other nodes.
  static const trace = 'trace';
  static const ping = 'ping';
  static const discover = 'discover';
  static const telemetry = 'telemetry';
  static const login = 'login';
  static const nodeStatus = 'node_status';
  static const nodeOwner = 'node_owner';
  static const nodeClock = 'node_clock';
  static const nodeNeighbours = 'node_neighbours';
  static const console = 'console';
  static const nodeRegionNames = 'node_region_names';
  static const nodeRegions = 'node_regions';
  static const readNodeSettings = 'read_node_settings';

  // Started, and they change another node.
  static const writeNodeSettings = 'write_node_settings';
  static const nodeAction = 'node_action';
  static const removeNodeNeighbours = 'remove_node_neighbours';
  static const editNodeRegion = 'edit_node_region';

  /// Started too: many contacts off the radio.
  static const moveOff = 'move_off';
}

/// The service's end: serves the engines it is given.
class EngineHost {
  EngineHost(this._port, {String? epoch}) : epoch = epoch ?? '${DateTime.now().microsecondsSinceEpoch}' {
    _sub = _port.incoming.listen(_on);
    _port.send({'kind': _Kind.hello, 'epoch': this.epoch});
  }

  final EnginePort _port;

  /// Another one means the service was started anew.
  final String epoch;
  late final StreamSubscription<Map<String, Object?>> _sub;
  final _engines = <String, RadioEngine>{};

  /// What was started and is not over, by the id of its call.
  final _works = <Object?, MeshWork>{};

  void add(RadioEngine engine) => _engines[engine.publicKey] = engine;
  void remove(String device) => _engines.remove(device);

  void linkChanged(String device, EngineLink link, LinkTrouble? trouble) => _port.send(
      {'kind': _Kind.link, 'device': device, 'link': link.name, 'trouble': trouble?.name, 'epoch': epoch});

  void changed(String device, Set<String> tables) =>
      _port.send({'kind': _Kind.changed, 'device': device, 'tables': tables.toList()});

  void packet(String device, Map<String, Object?> packet) =>
      _port.send({'kind': _Kind.packet, 'device': device, 'packet': packet});

  void _on(Map<String, Object?> m) {
    final device = m['device'];
    final engine = _engines[device];
    switch (m['kind']) {
      case _Kind.attach:
        if (engine != null) linkChanged(engine.publicKey, engine.link, engine.trouble);
      case _Kind.kick:
        engine?.kickOutbox();
      case _Kind.call:
        unawaited(_call(engine, m, (method, args) => _run(engine!, method, args)));
      case _Kind.start:
        final id = m['id'];
        final work = _works[id] =
            MeshWork(onProgress: (info) => _port.send({'kind': _Kind.progress, 'id': id, 'info': info}));
        unawaited(_call(engine, m, (method, args) => _work(engine!, work, method, args))
            .whenComplete(() => _works.remove(id)));
      case _Kind.cancel:
        _works[m['id']]?.cancel();
    }
  }

  Future<void> _call(RadioEngine? engine, Map<String, Object?> m,
      Future<Object?> Function(String method, Map<String, Object?> args) run) async {
    ActionFailed? error;
    Object? result;
    try {
      if (engine == null) throw const ActionFailed.radioOffline();
      result = await run('${m['method']}', (m['args'] as Map?)?.cast<String, Object?>() ?? const {});
    } catch (e) {
      error = actionFailedOfRadio(e);
    }
    _port.send({
      'kind': _Kind.reply,
      'id': m['id'],
      'result': ?result,
      if (error != null) ...{'error': error.code, 'maybeDone': error.maybeDone, 'channel': error.channel},
    });
  }

  static Future<Object?> _work(RadioEngine e, MeshWork w, String method, Map<String, Object?> a) => switch (method) {
        EngineCall.trace => e.trace(w, [for (final h in a['hops']! as List) '$h']),
        EngineCall.ping => e.ping(w, a['key']! as String),
        EngineCall.discover => e.discover(w, a['types']! as int),
        EngineCall.telemetry => e.askTelemetry(w, a['key']! as String),
        EngineCall.nodeStatus => e.nodeStatus(w, a['key']! as String),
        EngineCall.nodeOwner => e.nodeOwner(w, a['key']! as String, withVersion: a['version'] == true),
        EngineCall.nodeClock => e.nodeClock(w, a['key']! as String),
        EngineCall.nodeNeighbours => e.nodeNeighbours(w, a['key']! as String),
        EngineCall.console => e.console(w, a['key']! as String, a['line']! as String),
        EngineCall.nodeRegionNames => e.nodeRegionNames(w, a['key']! as String),
        EngineCall.nodeRegions => e.nodeRegions(w, a['key']! as String),
        EngineCall.readNodeSettings => e.readNodeSettings(w, a['key']! as String, [for (final f in a['fields']! as List) '$f']),
        EngineCall.writeNodeSettings =>
          e.writeNodeSettings(w, a['key']! as String, (a['values']! as Map).cast<String, String>()),
        EngineCall.nodeAction => e.nodeAction(w, a['key']! as String, RepeaterAction.values.byName(a['action']! as String),
            confirmName: a['name'] as String?),
        EngineCall.removeNodeNeighbours => e.removeNodeNeighbours(w, a['key']! as String, a['prefix']! as String),
        EngineCall.editNodeRegion => e.editNodeRegion(w, a['key']! as String, RegionEdit.values.byName(a['edit']! as String),
            a['name']! as String, a['parent']! as String),
        EngineCall.moveOff => e.moveOffRadio(w, [for (final k in a['keys']! as List) '$k']),
        EngineCall.login =>
          e.login(w, a['key']! as String, NodeType.of(a['type']! as int), password: a['password'] as String?, save: a['save'] == true),
        _ => throw const ActionFailed.notSupported(),
      };

  /// Arguments and results are what the platform channel can carry.
  static Future<Object?> _run(RadioEngine e, String method, Map<String, Object?> a) async {
    String key() => a['key']! as String;
    switch (method) {
      case EngineCall.refresh:
        await e.refresh();
      case EngineCall.addContact:
        return e.addContact(key(), a['name']! as String, a['type']! as int);
      case EngineCall.importAdvert:
        return e.importAdvert(a['hex']! as String);
      case EngineCall.pushContacts:
        return e.pushContacts([for (final k in a['keys']! as List) '$k']);
      case EngineCall.removeContact:
        await e.removeContact(key());
      case EngineCall.setFlag:
        await e.setFlag(key(), a['bit']! as int, a['on'] == true);
      case EngineCall.setPath:
        await e.setPath(key(), a['path']! as String, a['hashSize']! as int);
      case EngineCall.resetPath:
        await e.resetPath(key());
      case EngineCall.shareAdvert:
        await e.shareAdvert(key());
      case EngineCall.autoAdd:
        return e.autoAdd();
      case EngineCall.setAutoAdd:
        return e.setAutoAdd(manual: a['manual']! as int, config: a['config']! as int, maxHops: a['maxHops']! as int);
      case EngineCall.addChannel:
        return e.addChannel(a['name']! as String, a['secret']! as String, unlessNamed: a['unlessNamed'] == true);
      case EngineCall.deleteChannel:
        return e.deleteChannel(a['id']! as String);
      case EngineCall.cancelRetry:
        return e.cancelRetry(a['message']! as int);
      case EngineCall.resend:
        await e.resend(a['message']! as int);
      case EngineCall.setDefaultRegion:
        await e.setDefaultRegion(a['name'] as String?);
      case EngineCall.configure:
        return e.configure(a);
      case EngineCall.setPin:
        await e.setPin(a['pin']! as int);
      case EngineCall.sendAdvert:
        await e.sendAdvert(flood: a['flood'] == true);
      case EngineCall.reboot:
        await e.reboot();
      case EngineCall.clock:
        return e.clock();
      case EngineCall.syncClock:
        return e.syncClock();
      case EngineCall.stats:
        return e.stats();
      case EngineCall.ownTelemetry:
        return e.ownTelemetry();
      case EngineCall.ownConsole:
        return e.ownConsole(a['line']! as String);
      case EngineCall.wifi:
        return e.wifi();
      case EngineCall.setWifi:
        await e.setWifi(ssid: a['ssid'] as String?, password: a['password'] as String?, enabled: a['enabled'] as bool?);
      case EngineCall.exportKey:
        return e.exportKey();
      case EngineCall.importKey:
        return e.importKey(a['hex']! as String);
      case EngineCall.factoryReset:
        return e.factoryReset();
      case EngineCall.watchPackets:
        e.watchPackets(a['on'] == true);
      case EngineCall.observer:
        final o = e.observer;
        return {
          'present': o.radioPresent,
          'waitsForWifi': o.waitsForWifi,
          'heard': o.packetsHeard,
          'published': o.packetsPublished,
          'brokers': {
            for (final MapEntry(:key, :value) in o.brokers.entries)
              key: {
                'connected': value.state == BrokerState.connected,
                if (value.problem case final p?) 'problem': ObserverCode.of(p),
              },
          },
        };
      case EngineCall.logout:
        await e.logout(key());
      case EngineCall.loadObserver:
        await e.loadObserver();
      default:
        throw const ActionFailed.notSupported();
    }
    return null;
  }

  Future<void> dispose() => _sub.cancel();
}

/// A failed command as screens know it.
ActionFailed actionFailedOfRadio(Object e) => switch (e) {
      final ActionFailed a => a,
      LinkDown(:final maybeDone) => ActionFailed.radioOffline(maybeDone: maybeDone),
      CommandTimeout() => const ActionFailed('radio_timeout', maybeDone: true),
      RadioRefused() => const ActionFailed('refused_by_radio'),
      CommandFailed() || _ => const ActionFailed('app_internal'),
    };

/// What [EngineClient.start] began.
class EngineWork {
  const EngineWork(this.id, this.result, this.steps, this.cancel);
  final String id;
  final Future<Object?> result;
  final Stream<Object?> steps;

  /// The result then fails with `cancelled`, unless it was faster.
  final Future<void> Function() cancel;
}

/// The UI's end, for one radio.
class EngineClient {
  EngineClient(this._port, this.device, {required this.onLink, required this.onChanged, this.onPacket}) {
    _sub = _port.incoming.listen(_on);
  }

  final EnginePort _port;
  final String device;

  /// Null: no engine runs for this radio.
  final void Function(EngineLink? link, LinkTrouble? trouble) onLink;
  final void Function(Set<String> tables) onChanged;
  final void Function(Map<Object?, Object?> packet)? onPacket;

  late final StreamSubscription<Map<String, Object?>> _sub;
  String? _epoch;
  int _next = 0;

  /// Tells the calls of two UI runs apart.
  final _run = DateTime.now().microsecondsSinceEpoch;
  final _open = <String, Completer<Object?>>{};

  /// No service runs: nobody would answer.
  bool _nobody = false;

  void back() => _nobody = false;

  void gone() {
    _nobody = true;
    _failOpen();
  }

  /// Asks for the state of the link; what was told before may be missed.
  void attach() => _port.send({'kind': _Kind.attach, 'device': device});

  /// The outbox has a new row.
  void kick() => _port.send({'kind': _Kind.kick, 'device': device});

  /// Throws [ActionFailed]. A lost answer to a [write] says it may be done.
  Future<Object?> call(String method,
      {Map<String, Object?> args = const {}, bool write = false, Duration timeout = const Duration(seconds: 60)}) {
    if (_nobody) return Future.error(const ActionFailed.radioOffline());
    final id = '$_run.${_next++}';
    final done = _open[id] = Completer<Object?>();
    _port.send({'kind': _Kind.call, 'id': id, 'device': device, 'method': method, 'args': args});
    return done.future
        .timeout(timeout, onTimeout: () => throw ActionFailed('radio_timeout', maybeDone: write))
        .whenComplete(() => _open.remove(id));
  }

  /// Starts what waits for other nodes; it ends by itself long before [limit].
  /// Its result fails like that of a [call]; only a [write] may have been done
  /// then.
  EngineWork start(String method,
      {Map<String, Object?> args = const {}, bool write = false, Duration limit = const Duration(minutes: 3)}) {
    final id = '$_run.${_next++}';
    final steps = StreamController<Object?>.broadcast();
    if (_nobody) {
      unawaited(steps.close());
      return EngineWork(id, Future.error(const ActionFailed.radioOffline()), steps.stream, () async {});
    }
    final done = _open[id] = Completer<Object?>();
    _steps[id] = steps;
    _port.send({'kind': _Kind.start, 'id': id, 'device': device, 'method': method, 'args': args});
    void cancel() => _port.send({'kind': _Kind.cancel, 'id': id, 'device': device});
    return EngineWork(
        id,
        done.future.timeout(limit, onTimeout: () {
          cancel();
          throw ActionFailed('radio_timeout', maybeDone: write);
        }).catchError((Object e) => throw ActionFailed((e as ActionFailed).code),
            test: (e) => !write && e is ActionFailed && e.maybeDone).whenComplete(() {
          _open.remove(id);
          unawaited(_steps.remove(id)?.close());
        }),
        steps.stream,
        () async => cancel());
  }

  final _steps = <String, StreamController<Object?>>{};

  void _on(Map<String, Object?> m) {
    switch (m['kind']) {
      case _Kind.progress:
        _steps[m['id']]?.add(m['info']);
      case _Kind.hello:
        _nobody = false;
        // It has just started: what was asked before it listened is lost.
        if (m['epoch'] != _epoch) _failOpen();
        _newEpoch(m['epoch']);
        onLink(null, null);
        attach();
      case _Kind.link when m['device'] == device:
        _nobody = false;
        _newEpoch(m['epoch']);
        onLink(EngineLink.values.asNameMap()[m['link']], LinkTrouble.values.asNameMap()[m['trouble']]);
      case _Kind.changed when m['device'] == device:
        onChanged({for (final t in m['tables'] as List) '$t'});
      case _Kind.packet when m['device'] == device:
        onPacket?.call(m['packet']! as Map);
      case _Kind.reply:
        final c = _open[m['id']];
        if (c == null || c.isCompleted) return;
        final error = m['error'];
        error is String
            ? c.completeError(
                ActionFailed(error, maybeDone: m['maybeDone'] == true, channel: m['channel'] as String?))
            : c.complete(m['result']);
    }
  }

  /// The service was started anew: nobody will answer the open calls.
  void _newEpoch(Object? epoch) {
    if (epoch is! String || epoch == _epoch) return;
    final first = _epoch == null;
    _epoch = epoch;
    if (!first) _failOpen();
  }

  void _failOpen() {
    for (final c in _open.values.toList()) {
      if (!c.isCompleted) c.completeError(const ActionFailed.radioOffline(maybeDone: true));
    }
  }

  Future<void> dispose() async {
    await _sub.cancel();
    _failOpen();
  }
}
