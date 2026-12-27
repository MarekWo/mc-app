// One request to the mesh, run by a tap: idle -> running (elapsed time,
// cancel) -> result or failure. A failure keeps the last good result on
// screen with its time, and counts the tries since then: replies get lost
// on air, and that is said, not hidden. Nothing is sent by itself.
import 'dart:async';

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/backend/mesh_backend.dart';
import '../../l10n/app_localizations.dart';
import '../common/ui_helpers.dart';

class OpRunner<T> extends StatefulWidget {
  const OpRunner({
    super.key,
    required this.start,
    required this.resultBuilder,
    required this.actionLabel,
    this.enabled = true,
    this.disabledHint,
    this.icon = Icons.send,
    this.autoStart = false,
    this.cached,
    this.failureExtra,
    this.keepLabel = false,
  });

  /// The button keeps [actionLabel] after a failure, on a screen with several
  /// of them (T28); else it turns into "Try again".
  final bool keepLabel;

  /// Shown under a failure, given the error and the tries since the last
  /// answer (e.g. a "log in again" prompt after timeouts).
  final Widget? Function(BuildContext context, Object error, int failures)? failureExtra;

  /// The last answer kept from an earlier visit, shown with its time until a
  /// new one comes (nothing is sent for it).
  final Future<(T, DateTime)?> Function()? cached;

  /// Runs once at once: the tap that opened it was the request.
  final bool autoStart;

  /// Starts the operation (sends on air).
  final Future<MeshOp<T>> Function() start;
  final Widget Function(BuildContext context, T result) resultBuilder;
  final String actionLabel;
  final bool enabled;

  /// Why [enabled] is false.
  final String? disabledHint;
  final IconData icon;

  @override
  State<OpRunner<T>> createState() => _OpRunnerState<T>();
}

class _OpRunnerState<T> extends State<OpRunner<T>> {
  MeshOp<T>? _op;
  bool _starting = false;
  bool _cancelling = false;
  T? _last;
  DateTime? _lastAt;
  Object? _error;

  /// Tries since the last success (or since the page opened).
  int _failures = 0;
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    if (widget.autoStart && widget.enabled) WidgetsBinding.instance.addPostFrameCallback((_) => _run());
    final cached = widget.cached;
    if (cached != null) {
      cached().then((c) {
        // A fresh answer that came first wins.
        if (c != null && mounted && _last == null) {
          setState(() {
            _last = c.$1;
            _lastAt = c.$2;
          });
        }
      }).catchError((Object _) {});
    }
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  Future<void> _run() async {
    if (!mounted) return;
    setState(() {
      _starting = true;
      _error = null;
    });
    MeshOp<T> op;
    try {
      op = await widget.start();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _starting = false;
        _error = e;
        _failures++;
      });
      return;
    }
    if (!mounted) return;
    setState(() {
      _starting = false;
      _op = op;
      _cancelling = false;
    });
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
    try {
      final r = await op.result;
      if (!mounted) return;
      setState(() {
        _last = r;
        _lastAt = DateTime.now();
        _failures = 0;
      });
    } catch (e) {
      if (!mounted) return;
      final cancelled = e is ActionFailed && (e.code == 'cancelled' || e.code == 'OperationCancelled');
      setState(() {
        _error = e;
        if (!cancelled) _failures++;
      });
    } finally {
      _tick?.cancel();
      if (mounted) setState(() => _op = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final op = _op;
    final busy = _starting || op != null;
    final children = <Widget>[];
    if (busy) {
      final secs = op == null ? 0 : DateTime.now().difference(op.startedAt).inSeconds;
      children.add(Row(children: [
        const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)),
        const SizedBox(width: 12),
        Expanded(child: Text(l10n.opWaiting(secs))),
        if (op != null && op.cancellable)
          TextButton(
            onPressed: _cancelling
                ? null
                : () {
                    setState(() => _cancelling = true);
                    op.cancel();
                  },
            child: Text(l10n.cancel),
          ),
      ]));
    } else {
      children.add(Row(children: [
        FilledButton.tonalIcon(
          icon: Icon(widget.icon),
          label: Text(_failures > 0 && !widget.keepLabel ? l10n.opTryAgain : widget.actionLabel),
          onPressed: widget.enabled ? _run : null,
        ),
        if (!widget.enabled && widget.disabledHint != null) ...[
          const SizedBox(width: 12),
          Expanded(child: Text(widget.disabledHint!, style: theme.textTheme.bodySmall)),
        ],
      ]));
    }
    final err = _error;
    if (err != null && !busy) {
      children.add(Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Text(
          '${opErrorText(l10n, err)}${_failures > 1 ? ' ${l10n.opFailedTimes(_failures)}' : ''}',
          style: TextStyle(color: theme.colorScheme.error),
        ),
      ));
      final extra = widget.failureExtra?.call(context, err, _failures);
      if (extra != null) children.add(Padding(padding: const EdgeInsets.only(top: 4), child: extra));
    }
    final last = _last;
    if (last != null) {
      final at = answerTime(context, _lastAt!);
      children.add(Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Text(
          (err != null || busy)
              ? l10n.opShowingOlder(at)
              : l10n.opReceivedAt(at),
          style: theme.textTheme.bodySmall,
        ),
      ));
      children.add(widget.resultBuilder(context, last));
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: children);
  }
}

/// When an answer came: the time today, else the date and time (a cached
/// answer may be days old).
String answerTime(BuildContext context, DateTime at, {DateTime? now}) {
  final n = now ?? DateTime.now();
  if (at.year == n.year && at.month == n.month && at.day == n.day) return DateFormat.Hms().format(at);
  return DateFormat.yMd(Localizations.localeOf(context).toLanguageTag()).add_Hm().format(at);
}

/// The mesh request got no answer in time (not a refusal).
bool isNoReply(Object e) =>
    e is ActionFailed && (e.code == 'RadioTimeout' || e.code == 'radio_timeout' || e.code == 'operation_timeout');

/// The text of a failed mesh request.
String opErrorText(AppLocalizations l10n, Object e) {
  if (e is ActionFailed) {
    switch (e.code) {
      case 'cancelled' || 'OperationCancelled':
        return l10n.opCancelled;
      case 'RadioTimeout' || 'radio_timeout' || 'operation_timeout':
        return l10n.opNoReply;
      case 'operation_lost':
        return l10n.opLost;
      case 'too_many_operations' || 'TooManyOperations' || 'busy' || 'rate_limited':
        return l10n.opTooMany;
      case 'login_required' || 'LoginRequired':
        return l10n.errLoginRequired;
      case 'admin_required' || 'AdminRequired':
        return l10n.errAdminRequired;
      case 'password_required':
        return l10n.errPasswordRequired;
      case 'password_unreadable':
        return l10n.errPasswordUnreadable;
      case 'trace_too_long':
        return l10n.opTraceTooLong;
      case 'LookupError':
        return l10n.errNotFoundOnRadio;
    }
  }
  return actionErrorText(l10n, e);
}

/// A titled block of label / value rows.
class InfoSection extends StatelessWidget {
  const InfoSection({super.key, required this.title, required this.rows, this.trailing});
  final String title;
  final List<(String, String)> rows;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
        child: Row(children: [
          Expanded(
            child: Text(title.toUpperCase(),
                style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.primary)),
          ),
          ?trailing,
        ]),
      ),
      for (final (k, v) in rows)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: Text(k, style: theme.textTheme.bodyMedium?.copyWith(color: theme.hintColor))),
            const SizedBox(width: 12),
            Flexible(child: Text(v, textAlign: TextAlign.end, style: theme.textTheme.bodyMedium)),
          ]),
        ),
    ]);
  }
}

/// "6d 14h 46m" (the web UI's formatStatsDuration).
String durationText(num? seconds) {
  if (seconds == null) return '—';
  final s = seconds.floor();
  final d = s ~/ 86400, h = (s % 86400) ~/ 3600, m = (s % 3600) ~/ 60;
  return [if (d > 0) '${d}d', if (h > 0 || d > 0) '${h}h', '${m}m'].join(' ');
}

String numText(num? v, {String unit = '', int decimals = 0}) {
  if (v == null) return '—';
  final s = decimals == 0 && v == v.roundToDouble() ? '${v.round()}' : v.toStringAsFixed(decimals);
  return unit.isEmpty ? s : '$s $unit';
}

String voltsText(num? mv) => mv == null ? '—' : '${(mv / 1000).toStringAsFixed(2)} V';
