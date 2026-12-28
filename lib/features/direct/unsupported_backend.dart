import '../../core/backend/mesh_backend.dart';

/// What a radio connection does not do yet: every member says so, and
/// `Capabilities` lets a screen know before it asks. Written out one by one, so
/// a new member of the interface is a decision here and not a surprise at
/// run time. Later stages move members to DirectBackend.
abstract class UnsupportedBackend implements MeshBackend {
  static Future<T> _no<T>() => Future.error(const ActionFailed.notSupported());

  @override
  Future<CleanupNightly> cleanupNightly() => _no();

  @override
  Future<CleanupNightly> setCleanupNightly( {required bool enabled, required int hour, required CleanupScope scope, required CleanupFilters filters}) => _no();

  @override
  Future<List<PairedDevice>> pairedDevices() => _no();

  @override
  Future<void> revokeDevice(int id) => _no();

  @override
  Future<PairingCode> issuePairingCode({required bool owner, String? deviceName}) => _no();

  @override
  Future<PairingCodeState> pairingCodeState() => _no();

  @override
  Future<void> cancelPairingCode() => _no();

  @override
  Future<WebSignOnCode> webSignOnCode() => _no();
}
