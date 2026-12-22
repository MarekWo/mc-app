// The state of the contact cleanup screen (T30). Kept per server beyond the
// page: a cleanup that runs goes on at the server, and the screen opened
// again shows it, then its result.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app_providers.dart';
import '../../core/backend/mesh_backend.dart';

class CleanupState {
  const CleanupState({
    this.scope = CleanupScope.device,
    this.filters = const CleanupFilters(),
    this.searching = false,
    this.searchError,
    this.preview,
    this.selected = const {},
    this.running = false,
    this.op,
    this.cancelling = false,
    this.progress,
    this.runError,
    this.result,
  });

  final CleanupScope scope;
  final CleanupFilters filters;

  final bool searching;
  final Object? searchError;

  final CleanupPreview? preview;

  /// The ticked keys: exactly these are deleted.
  final Set<String> selected;

  final bool running;
  final MeshOp<CleanupResult>? op;
  final bool cancelling;
  final OpProgress? progress;

  /// The cleanup ended with an error; [progress] says how far it got.
  final Object? runError;
  final CleanupResult? result;

  bool get ended => result != null || runError != null;
}

class ContactCleanup extends Notifier<CleanupState> {
  ContactCleanup(this.serverId);
  final String serverId;

  @override
  CleanupState build() => const CleanupState();

  /// Back to the filters (a running cleanup stays).
  void backToFilters() {
    if (state.running) return;
    state = CleanupState(scope: state.scope, filters: state.filters);
  }

  Future<void> search(CleanupScope scope, CleanupFilters filters) async {
    if (state.running || state.searching) return;
    state = CleanupState(scope: scope, filters: filters, searching: true);
    try {
      final b = await ref.read(backendProvider(serverId).future);
      final p = await b.previewCleanup(scope, filters);
      if (!state.searching) return;
      state = CleanupState(
        scope: scope,
        filters: filters,
        preview: p,
        selected: {for (final c in p.contacts) c.publicKey},
      );
    } catch (e) {
      if (!state.searching) return;
      state = CleanupState(scope: scope, filters: filters, searchError: e);
    }
  }

  void _select(Set<String> keys) {
    if (state.running || state.preview == null) return;
    state = CleanupState(scope: state.scope, filters: state.filters, preview: state.preview, selected: keys);
  }

  void toggle(String key) =>
      _select(state.selected.contains(key) ? ({...state.selected}..remove(key)) : {...state.selected, key});

  void selectAll() => _select({for (final c in state.preview?.contacts ?? const <CleanupContact>[]) c.publicKey});

  void selectNone() => _select(const {});

  /// Deletes the ticked contacts of the preview, with the preview's scope.
  Future<void> run() async {
    final preview = state.preview;
    if (state.running || preview == null || state.selected.isEmpty) return;
    // In the shown order: the longest silent first.
    final keys = [
      for (final c in preview.contacts)
        if (state.selected.contains(c.publicKey)) c.publicKey,
    ];
    final scope = state.scope, filters = state.filters;
    CleanupState at({MeshOp<CleanupResult>? op, OpProgress? progress, bool cancelling = false}) => CleanupState(
        scope: scope, filters: filters, running: true, op: op, progress: progress, cancelling: cancelling);
    state = at(progress: OpProgress(total: keys.length));
    StreamSubscription<OpProgress>? sub;
    try {
      final b = await ref.read(backendProvider(serverId).future);
      final op = await b.cleanupContacts(preview.scope, keys);
      state = at(op: op, progress: state.progress);
      sub = op.progress.listen((p) {
        if (state.op?.id == op.id) state = at(op: op, progress: p, cancelling: state.cancelling);
      });
      final r = await op.result;
      state = CleanupState(scope: scope, filters: filters, result: r);
    } catch (e) {
      state = CleanupState(scope: scope, filters: filters, runError: e, progress: state.progress);
    } finally {
      unawaited(sub?.cancel());
    }
  }

  Future<void> cancel() async {
    final op = state.op;
    if (op == null || state.cancelling) return;
    state = CleanupState(
        scope: state.scope, filters: state.filters, running: true, op: op, progress: state.progress, cancelling: true);
    await op.cancel();
  }
}

final contactCleanupProvider =
    NotifierProvider.family<ContactCleanup, CleanupState, String>(ContactCleanup.new);
