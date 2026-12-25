import '../../core/backend/mesh_backend.dart';

/// What a radio connection does not do yet: every member says so, and
/// `Capabilities` lets a screen know before it asks. Written out one by one, so
/// a new member of the interface is a decision here and not a surprise at
/// run time. Later stages move members to DirectBackend.
abstract class UnsupportedBackend implements MeshBackend {
  static Future<T> _no<T>() => Future.error(const ActionFailed.notSupported());

  @override
  Future<String?> resend(String messageId) => _no();

  @override
  Future<List<EchoInfo>> echoes(String messageId) => _no();

  @override
  Future<List<AnalyzerLink>> analyzers() => _no();

  @override
  Future<void> setChannelRegion(String conversationId, String? region) => _no();

  @override
  Future<RegionInfo> addRegion(String name) => _no();

  @override
  Future<void> addSavedPath(String publicKey, String path, int hashSize, {String? label, bool primary = false}) => _no();

  @override
  Future<void> setPrimaryPath(String publicKey, int pathId) => _no();

  @override
  Future<void> deleteSavedPath(String publicKey, int pathId) => _no();

  @override
  Future<void> applySavedPath(String publicKey, int pathId) => _no();

  @override
  Future<ChannelResendSettings> channelResend() => _no();

  @override
  Future<ChannelResendSettings> setChannelResend({bool? enabled, int? delay}) => _no();

  @override
  Future<CleanupPreview> previewCleanup(CleanupScope scope, CleanupFilters filters) => _no();

  @override
  Future<MeshOp<CleanupResult>> cleanupContacts(CleanupScope scope, List<String> publicKeys) => _no();

  @override
  Future<CleanupNightly> cleanupNightly() => _no();

  @override
  Future<CleanupNightly> setCleanupNightly( {required bool enabled, required int hour, required CleanupScope scope, required CleanupFilters filters}) => _no();

  @override
  Future<void> loginRoom(String publicKey, String? password, {bool save = false}) => _no();

  @override
  Future<void> logoutRoom(String publicKey) => _no();

  @override
  Future<RoomInfo> room(String publicKey) => _no();

  @override
  Future<RoomInfo> updateRoom( String publicKey, { bool? autoLogin, bool? muted, RoomViewers? viewers, String? password, }) => _no();

  @override
  Future<List<NotifyProfile>> notifyProfiles() => _no();

  @override
  Future<NotifyProfile> saveNotifyProfile(NotifyProfile profile, {String? id}) => _no();

  @override
  Future<List<String>> deleteNotifyProfile(String id) => _no();

  @override
  Future<SearchResults> searchMessages(String query, {String? conversationId, String? before, int limit = 50}) => _no();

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
  Future<List<AnalyzerInfo>> analyzerList() => _no();

  @override
  Future<AnalyzerInfo> createAnalyzer({required String name, required String urlTemplate, bool disabled = false}) => _no();

  @override
  Future<AnalyzerInfo> updateAnalyzer(int id, {String? name, String? urlTemplate, bool? disabled}) => _no();

  @override
  Future<List<AnalyzerInfo>> deleteAnalyzer(int id) => _no();

  @override
  Future<List<AnalyzerInfo>> setDefaultAnalyzer(int? id) => _no();

  @override
  Future<ObserverState> observer() => _no();

  @override
  Future<ObserverConfig> updateObserver({bool? enabled, String? iata, int? advertIntervalHours}) => _no();

  @override
  Future<ObserverBrokerInfo> saveObserverBroker(ObserverBrokerWrite write, {int? id}) => _no();

  @override
  Future<void> deleteObserverBroker(int id) => _no();

  @override
  Future<WebSignOnCode> webSignOnCode() => _no();

  @override
  Future<RadioStatsInfo?> radioStats({bool fresh = false}) => _no();

  @override
  Future<ConfigureOutcome> configureRadio({ String? name, double? lat, double? lon, AdvertLocation? advertLocation, int? txPower, RadioParams? params, int? hashSize, TelemetryMode? telemetryBase, TelemetryMode? telemetryLocation, TelemetryMode? telemetryEnvironment, }) => _no();

  @override
  Future<void> sendAdvert({required bool flood}) => _no();

  @override
  Future<void> rebootRadio() => _no();

  @override
  Future<ClockState> radioClock() => _no();

  @override
  Future<ClockState> syncRadioClock() => _no();

  @override
  Future<List<LppValue>> ownTelemetry() => _no();

  @override
  Future<List<RegionInfo>> regions() => _no();

  @override
  Future<String?> setDefaultRegion(int? id) => _no();

  @override
  Future<MeshOp<TraceResult>> trace(String path) => _no();

  @override
  Future<MeshOp<PingResult>> ping(String publicKey) => _no();

  @override
  Future<MeshOp<List<DiscoveredNode>>> discoverNodes({NodeType? type}) => _no();

  @override
  Future<MeshOp<List<LppValue>>> contactTelemetry(String publicKey) => _no();

  @override
  Future<CachedTelemetry?> cachedTelemetry(String publicKey) => _no();

  @override
  Future<List<RepeaterInfo>> repeaters() => _no();

  @override
  Future<RepeaterLogin> loginRepeater(String publicKey, String? password, {bool save = false}) => _no();

  @override
  Future<void> logoutRepeater(String publicKey) => _no();

  @override
  Future<MeshOp<RepeaterStatus>> repeaterStatus(String publicKey) => _no();

  @override
  Future<MeshOp<List<LppValue>>> repeaterTelemetry(String publicKey) => _no();

  @override
  Future<MeshOp<RepeaterClock>> repeaterClock(String publicKey) => _no();

  @override
  Future<MeshOp<RepeaterOwnerInfo>> repeaterOwnerInfo(String publicKey, {bool withVersion = false}) => _no();

  @override
  Future<MeshOp<RepeaterCliReply>> repeaterCli(String publicKey, String command, {String? confirmName}) => _no();

  @override
  Future<MeshOp<RepeaterNeighbours>> repeaterNeighbours(String publicKey) => _no();

  @override
  Future<MeshOp<RepeaterOutcome>> removeRepeaterNeighbour(String publicKey, String prefix) => _no();

  @override
  Future<MeshOp<RepeaterOutcome>> removeAllRepeaterNeighbours(String publicKey) => _no();

  @override
  Future<MeshOp<RepeaterOutcome>> discoverRepeaterNeighbours(String publicKey) => _no();

  @override
  Future<MeshOp<Map<String, RepeaterSettingRead>>> readRepeaterSettings(String publicKey, List<String> fields) => _no();

  @override
  Future<MeshOp<RepeaterSettingsWritten>> writeRepeaterSettings(String publicKey, Map<String, String> values) => _no();

  @override
  Future<MeshOp<RepeaterRegions>> repeaterRegions(String publicKey) => _no();

  @override
  Future<MeshOp<RepeaterRegionNames>> repeaterRegionsAnonymous(String publicKey) => _no();

  @override
  Future<MeshOp<RegionEditResult>> editRepeaterRegion(String publicKey, RegionEdit action, {String? name, String? parent}) => _no();

  @override
  Future<MeshOp<RepeaterOutcome>> repeaterAction(String publicKey, RepeaterAction action, {String? confirmName}) => _no();
}
