import '../../core/backend/mesh_backend.dart';
import '../../core/session/mesh_session.dart';
import 'direct_backend.dart';

/// One radio as the UI sees it. The link itself is the service's: closing
/// this session, or the whole UI, does not touch it.
class DeviceSession implements MeshSession {
  DeviceSession(this.backend);
  final DirectBackend backend;

  @override
  String get id => backend.publicKey;
  @override
  MeshBackend get mesh => backend;

  @override
  Future<void> start({required bool serviceMode}) {
    // Should one run all the same, its answer to the attach says so.
    if (!serviceMode) backend.engineGone();
    return backend.start();
  }

  @override
  void setServiceMode(bool on) => on ? backend.engineComing() : backend.engineGone();

  @override
  void setForeground(bool fg) {
    if (fg) backend.attach();
  }

  @override
  Future<void> dispose() => backend.dispose();
}
