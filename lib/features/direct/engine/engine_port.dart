// Messages between the UI and the radio engines in the service isolate. Plain
// maps, because the two are separate Flutter engines. Everything here may get
// lost while the other side is not there; docs/direct-mode-design.md, section 1.
import 'dart:async';

import 'package:mc_protocol/mc_protocol.dart' show CommandFailed, CommandTimeout, LinkDown, LinkTrouble, RadioRefused;

import '../../../core/backend/mesh_backend.dart';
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
  static const kick = 'kick';
  static const call = 'call';
  static const reply = 'reply';
}

/// What the UI can ask an engine for.
abstract final class EngineCall {
  /// Reads the radio's queue and changed contacts.
  static const refresh = 'refresh';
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

  void add(RadioEngine engine) => _engines[engine.publicKey] = engine;
  void remove(String device) => _engines.remove(device);

  void linkChanged(String device, EngineLink link, LinkTrouble? trouble) => _port.send(
      {'kind': _Kind.link, 'device': device, 'link': link.name, 'trouble': trouble?.name, 'epoch': epoch});

  void changed(String device, Set<String> tables) =>
      _port.send({'kind': _Kind.changed, 'device': device, 'tables': tables.toList()});

  void _on(Map<String, Object?> m) {
    final device = m['device'];
    final engine = _engines[device];
    switch (m['kind']) {
      case _Kind.attach:
        if (engine != null) linkChanged(engine.publicKey, engine.link, engine.trouble);
      case _Kind.kick:
        engine?.kickOutbox();
      case _Kind.call:
        unawaited(_call(engine, m));
    }
  }

  Future<void> _call(RadioEngine? engine, Map<String, Object?> m) async {
    ActionFailed? error;
    try {
      if (engine == null) throw const ActionFailed.radioOffline();
      switch (m['method']) {
        case EngineCall.refresh:
          await engine.refresh();
        default:
          throw const ActionFailed.notSupported();
      }
    } catch (e) {
      error = actionFailedOfRadio(e);
    }
    _port.send({
      'kind': _Kind.reply,
      'id': m['id'],
      if (error != null) ...{'error': error.code, 'maybeDone': error.maybeDone},
    });
  }

  Future<void> dispose() => _sub.cancel();
}

/// A failed command as screens know it.
ActionFailed actionFailedOfRadio(Object e) => switch (e) {
      final ActionFailed a => a,
      LinkDown(:final maybeDone) => ActionFailed.radioOffline(maybeDone: maybeDone),
      CommandTimeout() => const ActionFailed('radio_timeout', maybeDone: true),
      RadioRefused() => const ActionFailed('radio_rejected'),
      CommandFailed() || _ => const ActionFailed('internal'),
    };

/// The UI's end, for one radio.
class EngineClient {
  EngineClient(this._port, this.device, {required this.onLink, required this.onChanged}) {
    _sub = _port.incoming.listen(_on);
  }

  final EnginePort _port;
  final String device;

  /// Null: no engine runs for this radio.
  final void Function(EngineLink? link, LinkTrouble? trouble) onLink;
  final void Function(Set<String> tables) onChanged;

  late final StreamSubscription<Map<String, Object?>> _sub;
  String? _epoch;
  int _next = 0;

  /// Tells the calls of two UI runs apart.
  final _run = DateTime.now().microsecondsSinceEpoch;
  final _open = <String, Completer<void>>{};

  /// Asks for the state of the link; what was told before may be missed.
  void attach() => _port.send({'kind': _Kind.attach, 'device': device});

  /// The outbox has a new row.
  void kick() => _port.send({'kind': _Kind.kick, 'device': device});

  /// Throws [ActionFailed]. A lost answer to a [write] says it may be done.
  Future<void> call(String method, {bool write = false, Duration timeout = const Duration(seconds: 60)}) {
    final id = '$_run.${_next++}';
    final done = _open[id] = Completer<void>();
    _port.send({'kind': _Kind.call, 'id': id, 'device': device, 'method': method});
    return done.future
        .timeout(timeout, onTimeout: () => throw ActionFailed('radio_timeout', maybeDone: write))
        .whenComplete(() => _open.remove(id));
  }

  void _on(Map<String, Object?> m) {
    switch (m['kind']) {
      case _Kind.hello:
        _newEpoch(m['epoch']);
        onLink(null, null);
        attach();
      case _Kind.link when m['device'] == device:
        _newEpoch(m['epoch']);
        onLink(EngineLink.values.asNameMap()[m['link']], LinkTrouble.values.asNameMap()[m['trouble']]);
      case _Kind.changed when m['device'] == device:
        onChanged({for (final t in m['tables'] as List) '$t'});
      case _Kind.reply:
        final c = _open[m['id']];
        if (c == null || c.isCompleted) return;
        final error = m['error'];
        error is String
            ? c.completeError(ActionFailed(error, maybeDone: m['maybeDone'] == true))
            : c.complete();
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
