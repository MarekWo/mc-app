import 'dart:async';

/// What the background service holds for one server or one radio.
abstract interface class ServiceLink {
  /// The id of its `MeshSession`.
  String get id;

  /// Reported to the UI: live, connecting, authRevoked, ...
  String get stateName;
  bool get isLive;

  void start();
  Future<void> stop();
  void setNetworkAvailable(bool up);

  /// Try now instead of waiting for the next retry.
  void reconnectNow();

  /// About once a minute while the CPU is awake.
  void heartbeat();
}

/// The links the service holds. A link being closed is still held: the radio
/// and its database are free only when [onClosed] says so.
class ServiceLinks {
  ServiceLinks({required this.onClosed});
  final void Function(ServiceLink link) onClosed;

  final _open = <String, ServiceLink>{};
  final _closing = <String, Future<void>>{};
  bool _ended = false;

  Iterable<ServiceLink> get values => _open.values;
  Iterable<String> get ids => _open.keys;
  ServiceLink? operator [](String id) => _open[id];

  /// Open, or not closed yet.
  bool holds(String id) => _open.containsKey(id) || _closing.containsKey(id);

  /// Takes and starts [link]. After [closeAll] it is closed instead.
  void add(ServiceLink link) {
    _open[link.id] = link;
    if (_ended) {
      unawaited(close(link.id));
    } else {
      link.start();
    }
  }

  /// Done when it is closed, whoever asked first.
  Future<void> close(String id) {
    final link = _open.remove(id);
    if (link == null) return _closing[id] ?? Future.value();
    late final Future<void> f;
    f = link.stop().then<void>((_) {}, onError: (_) {}).whenComplete(() {
      if (identical(_closing[id], f)) _closing.remove(id);
      onClosed(link);
    });
    return _closing[id] = f;
  }

  /// The service ends: also what is being closed, or still being opened.
  Future<void> closeAll() async {
    _ended = true;
    while (_open.isNotEmpty || _closing.isNotEmpty) {
      _open.keys.toList().forEach(close);
      await Future.wait(_closing.values.toList());
    }
  }
}
