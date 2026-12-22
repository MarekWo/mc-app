// Sending with a client_id (stage4-api-final.md "What stage 4 must know"):
// every send gets a random UUID and is kept in the Outbox table until the
// server answers with the stored message. Repeating a send with the same id
// never transmits twice, so a lost answer (no network, proxy error) is simply
// repeated. Only the radio's own failures (no answer, refusal: it may be on
// air) need the user to decide, and then a new id is used.
//
// Decisions are made on the v1 error code, not the HTTP status: a reverse
// proxy in front of the server answers 502/504 of its own (no v1 JSON),
// which says nothing about the radio and is repeated like a lost answer.
import 'dart:async';
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart' show Value;
import 'package:mc_api/mc_api.dart';
import 'package:uuid/uuid.dart';

import '../../core/backend/mesh_backend.dart';
import '../../core/log.dart';
import '../../core/net/http.dart';
import 'db/data_db.dart';
import 'sync_engine.dart';
import 'sync_source.dart';

/// What to do after a failed send attempt.
enum SendVerdict {
  /// Repeat with the same id (lost answer, proxy error, send in progress,
  /// radio starting).
  repeat,

  /// The radio did not answer or refused: it may be on air.
  unknown,

  /// Surely not sent.
  failed,

  /// It was sent and the message is gone since (410).
  gone,

  /// The server refused this device's token.
  revoked,
}

/// v1 codes answered before the radio was given the packet: the id is free
/// and nothing went out.
const _notSentCodes = {
  'scope_timeout',
  'radio_changed',
  'login_required',
  'read_only',
  'client_id_reused',
  'not_connected',
  'invalid_request',
  'bad_request',
  'validation_error',
  'forbidden',
  'not_found',
  'not_on_device',
  'recipient_unknown',
  'not_resendable',
  'firmware_too_old',
  'unauthorized',
};

/// Classifies a failed send or resend (see SendRequest.client_id). When in
/// doubt it never answers [SendVerdict.failed]: "failed" lets the user send
/// again with a new id without a warning.
SendVerdict classifySendError(Object e) {
  if (e is! DioException) return SendVerdict.repeat;
  final status = e.response?.statusCode;
  final code = errorCode(e);
  if (status == null) return SendVerdict.repeat; // no answer: lost on the way
  // The server answered OK but the body did not decode: it was sent.
  if (status < 400) return SendVerdict.unknown;
  if (code == null) {
    // Not a v1 answer: a proxy or gateway in between, or a rewritten body.
    // 401/403/404 there are the proxy's own (the request never got through).
    if (status == 401 || status == 403 || status == 404 || status == 400) return SendVerdict.failed;
    return SendVerdict.repeat;
  }
  switch (code) {
    case 'send_in_progress' || 'starting' || 'radio_busy':
      return SendVerdict.repeat;
    case 'radio_timeout' || 'radio_rejected':
      return SendVerdict.unknown;
    case 'message_deleted':
      return SendVerdict.gone;
  }
  if (status == 401) return SendVerdict.revoked;
  if (_notSentCodes.contains(code)) return SendVerdict.failed;
  // A code this client does not know: after the radio (5xx) it may be on
  // air; a 4xx is a refusal of the request itself.
  return status >= 500 ? SendVerdict.unknown : SendVerdict.failed;
}

class Outbox {
  Outbox({
    required this.db,
    required this.api,
    required this.radio,
    this.onRevoked,
    this.staleAfter = const Duration(minutes: 2),
    this.backoff = const [
      Duration(seconds: 2),
      Duration(seconds: 5),
      Duration(seconds: 10),
      Duration(seconds: 20),
      Duration(seconds: 30),
    ],
    DateTime Function()? clock,
    String Function()? newId,
  }) : _clock = clock ?? DateTime.now,
       _newId = newId ?? (() => const Uuid().v4());

  final DataDb db;
  final WriteSource api;

  /// The radio the database belongs to (X-MC-Radio).
  final String? radio;
  final void Function()? onRevoked;

  /// After this long without an answer a send stops repeating by itself and
  /// waits for the user ([OutgoingState.stalled]; "Retry" keeps the id).
  final Duration staleAfter;
  final List<Duration> backoff;
  final DateTime Function() _clock;
  final String Function() _newId;
  final _log = Log('outbox');
  final _inFlight = <String>{};
  final _timers = <String, Timer>{};
  bool _disposed = false;

  Future<void> send(String conversationId, String text) async {
    final row = OutboxRow(
      clientId: _newId(),
      conversationId: conversationId,
      body: text,
      createdAt: _clock().millisecondsSinceEpoch,
      state: OutgoingState.sending.name,
      error: null,
    );
    await db.putOutbox(row);
    // The first attempt can take as long as the radio does; the row shows it.
    unawaited(_attempt(row.clientId, 0));
  }

  /// Sends left in `sending` (app restart, network back) go on; those older
  /// than [staleAfter] wait for the user.
  Future<void> resume() async {
    final now = _clock().millisecondsSinceEpoch;
    for (final r in await db.outboxRows()) {
      if (r.state != OutgoingState.sending.name || _inFlight.contains(r.clientId)) continue;
      // A retry already waits for its backoff (or Retry-After): leave it.
      if (_timers.containsKey(r.clientId)) continue;
      if (now - r.createdAt > staleAfter.inMilliseconds) {
        await db.setOutboxState(r.clientId, OutgoingState.stalled.name, error: r.error);
        continue;
      }
      unawaited(_attempt(r.clientId, 0));
    }
  }

  Future<void> retry(String clientId) async {
    final r = await db.outboxRow(clientId);
    if (r == null) return;
    final state = OutgoingState.values.byName(r.state);
    var id = clientId;
    if (state == OutgoingState.failed || state == OutgoingState.unknown) {
      // The old id is spent (or may name a message on air): a new send.
      id = _newId();
      await db.transaction(() async {
        await db.deleteOutbox(clientId);
        await db.putOutbox(r.copyWith(clientId: id, error: const Value(null)));
      });
    }
    final row = await db.outboxRow(id);
    if (row == null) return; // discarded meanwhile
    await db.putOutbox(row.copyWith(state: OutgoingState.sending.name, createdAt: _clock().millisecondsSinceEpoch));
    _timers.remove(id)?.cancel();
    await _attempt(id, 0);
  }

  Future<void> discard(String clientId) async {
    _timers.remove(clientId)?.cancel();
    await db.deleteOutbox(clientId);
  }

  Future<void> _attempt(String clientId, int n) async {
    if (_disposed || !_inFlight.add(clientId)) return;
    try {
      await _attemptOnce(clientId, n);
    } catch (e) {
      // The database closed under us (radio switch, server removed): the row
      // stays in that database and is resumed when it is opened again.
      _log.i('attempt_aborted', {'err': e.runtimeType});
    } finally {
      _inFlight.remove(clientId);
    }
  }

  Future<void> _attemptOnce(String clientId, int n) async {
    final r = await db.outboxRow(clientId);
    if (r == null || r.state != OutgoingState.sending.name) return;
    try {
      final m = await api.send(r.conversationId, r.body, clientId, radio);
      await db.confirmSend(clientId, messageRow(m));
      _log.i('sent', {'kind': r.conversationId.substring(0, 1), 'tries': n + 1});
      return;
    } catch (e) {
      final verdict = classifySendError(e);
      final reason = describeError(e);
      _log.i('send_error', {'reason': reason, 'verdict': verdict.name, 'try': n + 1});
      switch (verdict) {
        case SendVerdict.repeat:
          final age = _clock().millisecondsSinceEpoch - r.createdAt;
          if (age > staleAfter.inMilliseconds) {
            await db.setOutboxState(clientId, OutgoingState.stalled.name, error: reason);
          } else {
            await db.setOutboxState(clientId, OutgoingState.sending.name, error: reason);
            _schedule(clientId, n + 1, _retryAfter(e) ?? backoff[min(n, backoff.length - 1)]);
          }
        case SendVerdict.unknown:
          await db.setOutboxState(clientId, OutgoingState.unknown.name, error: reason);
        case SendVerdict.failed:
          await db.setOutboxState(clientId, OutgoingState.failed.name, error: reason);
        case SendVerdict.gone:
          await db.deleteOutbox(clientId);
        case SendVerdict.revoked:
          await db.setOutboxState(clientId, OutgoingState.stalled.name, error: reason);
          onRevoked?.call();
      }
    }
  }

  static Duration? _retryAfter(Object e) {
    if (e is! DioException) return null;
    final v = e.response?.headers.value('retry-after');
    final s = v == null ? null : int.tryParse(v);
    return s == null || s <= 0 ? null : Duration(seconds: min(s, 30));
  }

  void _schedule(String clientId, int n, Duration after) {
    if (_disposed) return;
    _timers.remove(clientId)?.cancel();
    _timers[clientId] = Timer(after, () {
      _timers.remove(clientId);
      _attempt(clientId, n);
    });
  }

  /// Sends an own channel message's packet again. Repeats only on a lost
  /// answer, with the same id. Returns null when it went out, else a reason.
  Future<String?> resend(String messageId) async {
    final id = _newId();
    for (var n = 0; n < 3; n++) {
      try {
        final m = await api.resend(messageId, id, radio);
        final row = messageRow(m);
        if (row != null) await db.upsertMessages([row]);
        return null;
      } catch (e) {
        final verdict = classifySendError(e);
        if (verdict == SendVerdict.revoked) onRevoked?.call();
        if (verdict != SendVerdict.repeat || n == 2) return describeError(e);
        await Future<void>.delayed(backoff[min(n, backoff.length - 1)]);
      }
    }
    return 'network';
  }

  void dispose() {
    _disposed = true;
    for (final t in _timers.values) {
      t.cancel();
    }
    _timers.clear();
  }
}

OutgoingMessage outgoingOf(OutboxRow r) => OutgoingMessage(
  clientId: r.clientId,
  conversationId: r.conversationId,
  text: r.body,
  createdAt: r.createdAt,
  state: OutgoingState.values.asNameMap()[r.state] ?? OutgoingState.failed,
  error: r.error,
);

/// The limits part of GET /device.
SendLimits limitsOf(RadioLimits l) =>
    SendLimits(channelMax: l.channelTextMax, dmMax: l.dmTextMax, hardMax: l.textMaxBytes);
