// Alerts of one server: live notify frames plus the /notifications catch-up
// after every reconnect, each message shown at most once.
//
// Fixes over the 4.1 spike: the owed cursor is cleared only after the
// catch-up succeeded (the spike cleared it first, so a failed fetch lost the
// catch-up); state and seen ids are in a database, not a JSON file; a first
// start with no cursor owes nothing (no flood of old alerts).
import 'dart:async';

import 'package:mc_api/mc_api.dart';

import '../../core/log.dart';
import 'message_alert.dart';
import 'notify_db.dart';

typedef MissedFetcher = Future<NotificationPage> Function(String since);

/// Shows one alert. [live]: from the socket; false: from the catch-up.
typedef AlertSink = Future<void> Function(MessageAlert alert, {required bool live});

MessageAlert alertOfFrame(NotifyFrame f) => MessageAlert(
      message: f.message,
      conversation: f.conversation,
      title: f.title,
      preview: f.preview,
      sender: f.sender,
      group: f.reason != NotifyFrameReasonEnum.dm,
      sound: f.sound,
      ts: f.ts,
    );

class NotifyInbox {
  NotifyInbox({
    required this.serverId,
    required this.store,
    required this.fetch,
    required this.post,
    this.keepSeen = 2000,
    this.maxPages = 20,
    this.saveDelay = const Duration(seconds: 5),
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final String serverId;
  final NotifyStore store;
  final MissedFetcher fetch;
  final AlertSink post;
  final int keepSeen;
  final int maxPages;
  final Duration saveDelay;
  final DateTime Function() _clock;
  final _log = Log('inbox');

  String? _liveCursor;
  String? _pending;
  bool _live = false;
  Future<void>? _catchingUp;
  String? _lostDuringCatchUp;
  Timer? _saveTimer;
  int _shownSincePrune = 0;

  int shownLive = 0;
  int shownFromBacklog = 0;
  int duplicates = 0;

  String? get liveCursor => _liveCursor;
  String? get pendingSince => _pending;

  /// Loads the stored state. Whatever happened after the last live cursor
  /// (the service was not running) is owed, unless [owesNothing]: the user
  /// switched notifications back on, and the time they were off is not
  /// caught up (no burst of old alerts).
  Future<void> init({bool owesNothing = false}) async {
    final s = await store.load(serverId);
    // owesNothing: resume from the head too, or a notify-mode socket would
    // replay the alerts of the time they were off.
    _liveCursor = owesNothing ? null : s.liveCursor;
    _pending = owesNothing ? null : (s.pendingSince ?? s.liveCursor);
    await _save();
  }

  /// The cursor to resume the socket from.
  String? get resumeCursor => _liveCursor;

  /// A cursor received on the socket (event, caught_up, resync_required).
  void onCursor(String cursor) {
    if (_disposed) return;
    _liveCursor = cursor;
    _saveSoon();
  }

  /// The socket is live again (caught_up): fetch what was missed.
  Future<void> onLive(String cursor) {
    _live = true;
    _liveCursor = cursor;
    _saveSoon();
    return catchUp();
  }

  /// The socket is live again in notify mode. Its resume from [resumedFrom]
  /// replayed the missed alerts already, so what was owed from that point is
  /// paid; an older debt (a catch-up that failed before) is fetched.
  Future<void> onLiveNotify(String cursor, String? resumedFrom) async {
    _live = true;
    _liveCursor = cursor;
    if (_pending == null || _pending == resumedFrom) {
      _pending = null;
      _lostDuringCatchUp = null;
      await _save();
      return;
    }
    await _save();
    // Not awaited: live alerts go on while the old debt is paged.
    unawaited(catchUp());
  }

  /// The socket was lost: alerts until the next live moment are owed.
  Future<void> onLinkLost() async {
    if (!_live) return;
    _live = false;
    if (_catchingUp != null) {
      // The running catch-up covers up to its own pages; what follows the
      // live cursor of now is owed on top of it.
      _lostDuringCatchUp = _liveCursor;
    }
    _pending ??= _liveCursor;
    await _save();
  }

  /// Pages /notifications from the owed cursor. Safe to call repeatedly.
  Future<void> catchUp() {
    final running = _catchingUp;
    if (running != null) return running;
    final f = _catchUp().whenComplete(() => _catchingUp = null);
    _catchingUp = f;
    return f;
  }

  Future<void> _catchUp() async {
    var since = _pending;
    if (since == null) return;
    var pages = 0;
    try {
      while (pages < maxPages) {
        pages++;
        final page = await fetch(since!);
        if (page.resyncRequired) {
          // The gap is longer than the server keeps: nothing to page.
          _log.i('backlog_resync', {'reason': page.resyncReason});
          break;
        }
        _log.i('backlog_page', {'items': page.notifications.length});
        for (final n in page.notifications) {
          await handle(n, live: false);
        }
        since = page.cursor;
        if (!page.more) break;
      }
      _pending = _lostDuringCatchUp;
      _lostDuringCatchUp = null;
      await _save();
      _log.i('backlog_done', {'pages': pages});
    } catch (e) {
      // Keep _pending: the next live moment (or a retry) fetches again.
      _log.i('backlog_failed', {'err': e.runtimeType});
    }
  }

  String? _radio;

  /// Message ids are unique per radio only: when alerts start coming from
  /// another radio, the ids seen before are forgotten (else a new message
  /// with an old id would be taken for a duplicate). The radio is kept as a
  /// marker among the seen ids (newest, so pruning keeps it). The first
  /// marker of a server (an upgrade, a first start) clears nothing.
  Future<void> _checkRadio(String? radio) async {
    if (radio == null || radio.isEmpty) return;
    final r = radio.toLowerCase();
    if (r == _radio) return;
    final marker = 'radio:$r';
    final old = await store.radioMarker(serverId);
    if (old != null && old != marker) {
      _log.i('radio_changed_seen_cleared');
      await store.forgetSeen(serverId, except: '');
    }
    if (old != marker) {
      // Far in the future: always among the newest, never pruned.
      await store.markSeen(serverId, marker, 1 << 52);
    }
    _radio = r;
  }

  /// One handle at a time (live frames and a catch-up run side by side).
  Future<void> _handling = Future.value();
  bool _disposed = false;

  /// Shows [frame] unless it was shown before. Returns whether it was shown.
  /// The id is recorded only after the alert was posted: a kill in between
  /// shows it again after the restart (a repeat beats a lost alert).
  Future<bool> handle(NotifyFrame frame, {required bool live}) {
    final run = _handling.then((_) => _handle(frame, live: live));
    _handling = run.then<void>((_) {}, onError: (_) {});
    return run;
  }

  Future<bool> _handle(NotifyFrame frame, {required bool live}) async {
    await _checkRadio(frame.radio);
    if (await store.isSeen(serverId, frame.message)) {
      duplicates++;
      _log.i('duplicate', {'live': live});
      return false;
    }
    _log.i('shown', {'live': live});
    if (live) {
      shownLive++;
    } else {
      shownFromBacklog++;
    }
    await post(alertOfFrame(frame), live: live);
    await store.markSeen(serverId, frame.message, _clock().millisecondsSinceEpoch);
    if (++_shownSincePrune >= 100) {
      _shownSincePrune = 0;
      await store.prune(serverId, keepSeen);
    }
    return true;
  }

  void _saveSoon() {
    _saveTimer ??= Timer(saveDelay, () {
      _saveTimer = null;
      _save();
    });
  }

  Future<void> _save() =>
      store.save(serverId, liveCursor: _liveCursor, pendingSince: _pending);

  Future<void> dispose() async {
    _disposed = true;
    _saveTimer?.cancel();
    _saveTimer = null;
    await _save();
  }
}
