import '../backend/mesh_backend.dart';

/// One place the user reads messages from, as the UI sees it: a server or a
/// radio. It holds the backend and whatever keeps it current while the app is
/// open. The background part is a `ServiceLink` in the service isolate.
abstract interface class MeshSession {
  /// A server's local id, or a radio's public key (64 hex).
  String get id;
  MeshBackend get mesh;

  /// [serviceMode]: the background service runs.
  Future<void> start({required bool serviceMode});

  /// The background service started or stopped.
  void setServiceMode(bool on);

  /// App lifecycle.
  void setForeground(bool fg);
  Future<void> dispose();
}
