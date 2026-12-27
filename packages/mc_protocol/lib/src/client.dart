import 'dart:async';
import 'dart:typed_data';

import 'codes.dart';
import 'commands.dart';
import 'frames.dart';
import 'transport.dart';

/// Why a command has no answer.
sealed class CommandFailed implements Exception {
  const CommandFailed(this.command);
  final String command;

  /// The radio may have carried it out.
  bool get maybeDone;
}

class CommandTimeout extends CommandFailed {
  const CommandTimeout(super.command);
  @override
  bool get maybeDone => true;
  @override
  String toString() => 'CommandTimeout($command)';
}

class LinkDown extends CommandFailed {
  const LinkDown(super.command, {required this.maybeDone});
  @override
  final bool maybeDone;
  @override
  String toString() => 'LinkDown($command)';
}

/// The radio refused; nothing was done.
class RadioRefused extends CommandFailed {
  const RadioRefused(super.command, this.code);

  /// See [ErrCode].
  final int code;
  @override
  bool get maybeDone => false;
  @override
  String toString() => 'RadioRefused($command, $code)';
}

class _Job {
  _Job(this.command, [this.next]);
  final RadioCommand command;

  /// Runs right after this one, if this one is answered well.
  final _Job? next;
  final done = Completer<RadioFrame>();
  bool written = false;
}

class ContactListing {
  const ContactListing({required this.total, required this.received, required this.lastMod});

  /// Contacts on the radio, as it said at the start.
  final int total;

  /// Contact frames that came. Fewer than [total] in a full listing: some
  /// were lost, or have never changed (the firmware leaves those out).
  final int received;
  final int lastMod;
}

/// Commands over one [RadioTransport].
///
/// Replies carry no request number, so one command runs at a time and each has
/// a timeout. After a timeout its reply may still come, and an `OK` would then
/// pass for the answer of the next command. So a timeout is followed by a
/// barrier: GET_DEVICE_TIME, whose reply has a code of its own. Until it is
/// here, other replies are dropped. [maxBarrierFailures] in a row reset the
/// link.
///
/// A message nobody waits for goes to [onFrame] all the same: the radio has
/// already dropped it from its queue.
class RadioClient {
  RadioClient(
    this.transport, {
    required this.onFrame,
    this.onUp,
    this.onDown,
    this.onStuck,
    this.log,
    this.commandTimeout = const Duration(seconds: 5),
    this.contactSilence = const Duration(seconds: 10),
    this.maxBarrierFailures = 3,
  }) {
    transport.onEvent = _onEvent;
  }

  final RadioTransport transport;

  /// Frames the radio sent on its own, and messages that came too late for
  /// their command.
  final void Function(RadioFrame frame) onFrame;
  final void Function()? onUp;
  final void Function(String reason)? onDown;
  final void Function(LinkTrouble trouble)? onStuck;
  final RadioLog? log;
  final Duration commandTimeout;

  /// A contact listing is over after this long without a contact.
  final Duration contactSilence;
  final int maxBarrierFailures;

  final _queue = <_Job>[];
  _Job? _running;
  Timer? _timer;
  bool _barrier = false;
  int _barrierFailures = 0;
  _Listing? _listing, _started;

  int timeouts = 0;

  bool get isUp => transport.isUp;

  Future<void> start() => transport.start();

  Future<void> stop() async {
    await transport.stop();
    _failAll('stopped');
  }

  /// Runs [command] after those before it. Throws a [CommandFailed].
  Future<T> run<T extends RadioFrame>(RadioCommand<T> command) async {
    if (!transport.isUp) throw LinkDown(command.name, maybeDone: false);
    final job = _Job(command);
    _queue.add(job);
    _pump();
    return await job.done.future as T;
  }

  /// Runs [commands] with none of the others in between, and gives their
  /// replies. The first that fails ends the unit; the rest is not sent.
  Future<List<RadioFrame>> runUnit(List<RadioCommand> commands) async {
    if (!transport.isUp) throw LinkDown(commands.first.name, maybeDone: false);
    final jobs = <_Job>[];
    for (final c in commands.reversed) {
      assert(!c.sharesContactReply, 'would wait for a listing');
      jobs.insert(0, _Job(c, jobs.firstOrNull)..done.future.ignore());
    }
    _queue.add(jobs.first);
    _pump();
    return [for (final j in jobs) await j.done.future];
  }

  /// Signs [data] with the radio's key. Throws a [CommandFailed].
  Future<Uint8List> sign(List<int> data) async => ((await runUnit(Commands.sign(data))).last as Signature).bytes;

  /// Lists the contacts changed after [since] (the radio's clock; 0: all).
  /// Other commands go on meanwhile. Throws a [CommandFailed].
  Future<ContactListing> listContacts(int since, void Function(RadioContact contact) onContact) async {
    final start = await run(RadioCommand<ContactsStart>('contacts', Commands.getContacts(since), sharesContactReply: true));
    // Made by _onFrame with the first reply; it may be over already.
    final l = _started!;
    _started = null;
    l.attach(onContact);
    final end = await l.done.future;
    return ContactListing(total: start.total, received: l.received, lastMod: end.lastMod);
  }

  void _pump() {
    if (_running != null || !transport.isUp) return;
    final _Job job;
    if (_barrier) {
      job = _Job(Commands.getTime())..done.future.ignore();
    } else {
      final i = _queue.indexWhere((j) => _listing == null || !j.command.sharesContactReply);
      if (i < 0) return;
      job = _queue.removeAt(i);
    }
    _running = job;
    job.written = true;
    _timer = Timer(job.command.timeout ?? commandTimeout, () => _onTimeout(job));
    // A failed or hanging write is covered by the timer.
    transport.send(job.command.bytes).catchError((Object e) {
      log?.call('send_failed', {'cmd': job.command.name, 'err': e.runtimeType});
    });
  }

  void _finish(_Job job) {
    _timer?.cancel();
    if (identical(_running, job)) _running = null;
  }

  void _onTimeout(_Job job) {
    if (!identical(_running, job)) return;
    _finish(job);
    timeouts++;
    log?.call('cmd_timeout', {'cmd': job.command.name, 'barrier': _barrier});
    if (_barrier) {
      if (++_barrierFailures >= maxBarrierFailures) {
        _barrierFailures = 0;
        unawaited(transport.reset('no answers'));
        return;
      }
    } else if (job.command.barrier) {
      _barrier = true;
    }
    if (!job.done.isCompleted) job.done.completeError(CommandTimeout(job.command.name));
    _pump();
  }

  void _onEvent(TransportEvent e) {
    switch (e) {
      case TransportUp():
        _failAll('link replaced');
        onUp?.call();
      case TransportDown(:final reason):
        _failAll(reason);
        onDown?.call(reason);
      case TransportStuck(:final trouble):
        onStuck?.call(trouble);
      case TransportFrame(:final bytes, :final cut):
        _onFrame(RadioFrame.parse(bytes, cut: cut));
    }
  }

  void _onFrame(RadioFrame f) {
    final job = _running;
    // A listing ends before a reply is matched: its frames are its own.
    final l = _listing;
    if (l != null && (f is ContactFrame || f is EndOfContacts)) {
      if (f is ContactFrame) {
        l.add(f.contact);
      } else {
        _endListing()?.done.complete(f as EndOfContacts);
        _pump();
      }
      return;
    }
    if (job != null && !(_barrier && f is! DeviceTime) && (f is ErrReply || job.command.accepts(f))) {
      _finish(job);
      if (_barrier) {
        _barrier = false;
        _barrierFailures = 0;
      }
      if (f is ContactsStart) {
        _listing = _started = _Listing(contactSilence, () {
          log?.call('contacts_silent');
          _endListing()?.done.completeError(const CommandTimeout('contacts'));
          _pump();
        });
      }
      if (f is ErrReply) {
        job.done.completeError(RadioRefused(job.command.name, f.code));
      } else {
        job.done.complete(f);
        if (job.next case final next?) _queue.insert(0, next);
      }
      _pump();
      return;
    }
    switch (f) {
      case UnknownFrame(:final code, :final length):
        log?.call('unknown_frame', {'code': code, 'len': length});
      case QueuedMessage() ||
            MessageWaiting() ||
            SendConfirmed() ||
            AdvertPush() ||
            NewAdvertPush() ||
            PathUpdatedPush() ||
            ContactDeletedPush() ||
            ContactsFullPush() ||
            TraceData() ||
            BinaryReply() ||
            DiscoverReply() ||
            LoginReply() ||
            RxLog():
        onFrame(f);
      default:
        log?.call('late_reply', {'type': f.runtimeType, 'running': job?.command.name});
    }
  }

  _Listing? _endListing() {
    final l = _listing;
    _listing = null;
    l?.stop();
    return l;
  }

  void _failAll(String reason) {
    _timer?.cancel();
    final jobs = [?_running, ..._queue];
    _running = null;
    _queue.clear();
    _barrier = false;
    _barrierFailures = 0;
    for (final j in jobs) {
      if (!j.done.isCompleted) j.done.completeError(LinkDown(j.command.name, maybeDone: j.written));
    }
    _endListing()?.done.completeError(const LinkDown('contacts', maybeDone: false));
  }
}

class _Listing {
  _Listing(this.silence, this.onSilence) {
    done.future.ignore(); // also awaited by listContacts
    _arm();
  }

  final Duration silence;
  final void Function() onSilence;
  final done = Completer<EndOfContacts>();
  void Function(RadioContact)? _to;
  final _early = <RadioContact>[];
  Timer? _timer;
  int received = 0;

  void _arm() {
    _timer?.cancel();
    _timer = Timer(silence, onSilence);
  }

  void attach(void Function(RadioContact) to) {
    _to = to;
    _early.forEach(to);
    _early.clear();
  }

  void add(RadioContact c) {
    received++;
    _arm();
    final to = _to;
    to == null ? _early.add(c) : to(c);
  }

  void stop() => _timer?.cancel();
}
