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
