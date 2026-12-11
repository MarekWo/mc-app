// The state of one message search (GET /search): the query, its pages of
// hits, and errors. Shared by the search page and the chats list.
import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/backend/mesh_backend.dart';

class MessageSearch extends ChangeNotifier {
  MessageSearch({required this.backend, this.conversationId});

  final Future<MeshBackend> Function() backend;

  /// Only this conversation; null: all of them.
  final String? conversationId;

  Timer? _debounce;
  String _typed = '';
  bool _disposed = false;

  /// The query the shown results are for; a newer search drops older answers.
  String shown = '';
  int _generation = 0;
  List<SearchHit> hits = const [];
  String? next;
  bool truncated = false;
  bool loading = false;
  Object? error;

  /// More results can be asked for.
  bool get canLoadMore => !loading && error == null && next != null && shown.isNotEmpty;

  /// The server takes at most 200 characters.
  static String clean(String q) {
    final t = q.trim();
    final r = t.runes;
    return r.length > 200 ? String.fromCharCodes(r.take(200)) : t;
  }

  /// Searches [q] after a short pause; an empty query clears at once.
  void type(String q, {bool now = false}) {
    _typed = q;
    _debounce?.cancel();
    if (now || clean(q).isEmpty) {
      search();
    } else {
      _debounce = Timer(const Duration(milliseconds: 500), search);
    }
  }

  Future<void> search() async {
    _debounce?.cancel();
    final q = clean(_typed);
    if (q == shown && error == null) return;
    final gen = ++_generation;
    shown = q;
    hits = const [];
    next = null;
    truncated = false;
    error = null;
    loading = q.isNotEmpty;
    _notify();
    if (q.isEmpty) return;
    await _page(gen, q, null);
  }

  Future<void> more() async {
    // After a failure only [retry] asks again (not every scroll).
    if (!canLoadMore) return;
    loading = true;
    _notify();
    await _page(_generation, shown, next);
  }

  void retry() {
    if (hits.isEmpty) {
      shown = '';
      search();
    } else {
      error = null;
      _notify();
      more();
    }
  }

  Future<void> _page(int gen, String q, String? before) async {
    try {
      final b = await backend();
      final r = await b.searchMessages(q, conversationId: conversationId, before: before);
      if (_disposed || gen != _generation) return;
      hits = [...hits, ...r.hits];
      next = r.next;
      truncated = truncated || r.truncated;
      loading = false;
    } catch (e) {
      if (_disposed || gen != _generation) return;
      error = e;
      loading = false;
    }
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _debounce?.cancel();
    super.dispose();
  }
}
