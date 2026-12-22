// Contacts, paths, pending contacts, rooms and operations of /api/v1, for
// the screens of stage 4.4. Behind an interface so tests can script the
// server. [radio] is the X-MC-Radio header: the server answers 409
// radio_changed when it now drives another radio, and nothing is done.
import 'dart:async';

import 'package:dio/dio.dart';
import 'package:mc_api/mc_api.dart';

import '../../core/backend/mesh_models.dart' show ActionFailed;
import '../../core/net/http.dart';

abstract interface class ManageSource {
  Future<Me> me();
  Future<Radio?> radio();

  Future<Contact> addContact(ContactCreate body, String? radio);
  Future<Contact> updateContact(String key, ContactUpdate body, String? radio);
  Future<void> deleteContact(String key, String scope, String? radio);
  Future<Contact> pushContact(String key, String? radio);
  Future<Contact> moveToCache(String key, String? radio);
  Future<Contact> shareAdvert(String key, String? radio);
  Future<ContactUri> contactUri(String key);

  Future<Contact> setPath(String key, String path, int hashSize, String? radio);
  Future<Contact> resetPath(String key, String? radio);
  Future<List<SavedPath>> savedPaths(String key);
  Future<SavedPath> addSavedPath(String key, SavedPathCreate body, String? radio);
  Future<SavedPath> updateSavedPath(String key, int id, SavedPathUpdate body, String? radio);
  Future<void> deleteSavedPath(String key, int id, String? radio);
  Future<Contact> applySavedPath(String key, int id, String? radio);

  Future<List<PendingContact>> pending();
  Future<Operation> approve(List<String> keys, String? radio);
  Future<List<ContactOutcome>> reject(List<String> keys, String? radio);

  /// Revision 14 (feature contacts.cleanup), as sent.
  Future<Map<String, Object?>> previewCleanup(Map<String, Object?> body, String? radio);
  Future<OperationWithResult> startCleanup(String scope, List<String> keys, String? radio);

  /// The `settings` of the nightly cleanup; [changes] null: only read.
  Future<Map<String, Object?>> cleanupSettings({Map<String, Object?>? changes, String? radio});

  Future<Settings> settings();
  Future<Settings> updateSettings(SettingsUpdate body);

  Future<List<Room>> rooms();

  Future<Message> message(String id);
  Future<EchoList> echoes(String id);
  Future<List<Analyzer>> analyzers();
  Future<Channel> channel(String channelId);
  Future<Blocklist> blockName(String name, String? radio);
  Future<Blocklist> unblockName(String name, String? radio);
  Future<ChannelShare> shareChannel(String channelId);
  Future<Channel> createChannel(ChannelCreate body, String? radio);
  Future<void> deleteChannel(String channelId, String? radio);
  Future<void> updateChannel(String channelId, ChannelUpdate body, String? radio);
  Future<Region> createRegion(String name, String? radio);
  Future<Operation> loginRoom(String key, String? password, bool save, String? radio);
  Future<Room> logoutRoom(String key, String? radio);

  // stage 4.8
  Future<Room> room(String key);
  Future<Room> updateRoom(String key, RoomUpdate body, String? radio);
  Future<List<NotificationProfile>> notifyProfiles();
  Future<NotificationProfile> createNotifyProfile(NotificationProfileWrite body, String? radio);
  Future<NotificationProfile> updateNotifyProfile(String id, NotificationProfileWrite body, String? radio);
  Future<NotificationProfileDeleted> deleteNotifyProfile(String id, String? radio);
  Future<SearchPage> search(String q, {String? conversation, String? before, int limit = 50});
  Future<List<Device>> devices();
  Future<void> revokeDevice(int id);
  Future<PairingCodeIssued> createPairingCode(PairingCodeRequest body);
  Future<PairingState?> pairingStatus();
  Future<void> cancelPairingCode();

  /// POST /operations: the answer (200 with the outcome of a quick kind, 202
  /// running).
  Future<OperationWithResult> startOperation(String kind, Map<String, Object?> params, String? radio);
  Future<OperationWithResult> operation(String id);

  /// Stops waiting for a cancellable operation (not the firmware).
  Future<void> cancelOperation(String id, String? radio);

  // stage 4.5
  /// GET /device/stats as sent (members newer than the pinned client too,
  /// e.g. battery_read_at).
  Future<Map<String, Object?>?> radioStats();
  Future<List<Region>> regions();
  Future<RegionResult> setDefaultRegion(int? id, String? radio);
  Future<List<Repeater>> repeaters();

  /// Revision 7: the open sessions, listed repeaters or not.
  Future<List<RepeaterSessionInfo>> repeaterSessions();

  // stage 4.10
  Future<ServerInfo> serverInfo();
  Future<WebSessionCode> webSessionCode();

  // revision 10: analyzer and observer settings (owner)
  Future<List<Analyzer>> allAnalyzers();
  Future<Analyzer> createAnalyzer(AnalyzerCreate body, String? radio);
  Future<Analyzer> updateAnalyzer(int id, AnalyzerUpdate body, String? radio);
  Future<List<Analyzer>> deleteAnalyzer(int id, String? radio);

  /// [id] null clears the default.
  Future<List<Analyzer>> setDefaultAnalyzer(int? id, String? radio);
  Future<Observer> observer();
  Future<ObserverSettings> updateObserverSettings(ObserverSettingsUpdate body, String? radio);

  /// The bodies may carry a password: never logged.
  Future<ObserverBroker> createObserverBroker(ObserverBrokerCreate body, String? radio);
  Future<ObserverBroker> updateObserverBroker(int id, ObserverBrokerUpdate body, String? radio);
  Future<List<ObserverBroker>> deleteObserverBroker(int id, String? radio);
}

class RemoteManageSource implements ManageSource {
  RemoteManageSource(this.api);
  final McApi api;

  ContactsApi get _c => api.getContactsApi();

  @override
  Future<Me> me() async => (await api.getAuthApi().getMe()).data!;

  @override
  Future<Radio?> radio() async => (await api.getDeviceApi().getDevice()).data!.device;

  @override
  Future<Contact> addContact(ContactCreate body, String? radio) async =>
      (await _c.addContact(contactCreate: body, xMCRadio: radio)).data!.contact;

  @override
  Future<Contact> updateContact(String key, ContactUpdate body, String? radio) async =>
      (await _c.updateContact(publicKey: key, contactUpdate: body, xMCRadio: radio)).data!.contact;

  @override
  Future<void> deleteContact(String key, String scope, String? radio) async =>
      _c.deleteContact(publicKey: key, scope: scope, xMCRadio: radio);

  @override
  Future<Contact> pushContact(String key, String? radio) async =>
      (await _c.pushContact(publicKey: key, xMCRadio: radio)).data!.contact;

  @override
  Future<Contact> moveToCache(String key, String? radio) async =>
      (await _c.moveContactToCache(publicKey: key, xMCRadio: radio)).data!.contact;

  @override
  Future<Contact> shareAdvert(String key, String? radio) async =>
      (await _c.shareContact(publicKey: key, xMCRadio: radio)).data!.contact;

  @override
  Future<ContactUri> contactUri(String key) async =>
      (await _c.getContactUri(publicKey: key)).data!;

  @override
  Future<Contact> setPath(String key, String path, int hashSize, String? radio) async =>
      (await _c.setContactPath(
        publicKey: key,
        devicePath: DevicePath(path: path, hashSize: hashSize == 1 ? null : _hash(hashSize)),
        xMCRadio: radio,
      ))
          .data!
          .contact;

  @override
  Future<Contact> resetPath(String key, String? radio) async =>
      (await _c.resetContactPath(publicKey: key, xMCRadio: radio)).data!.contact;

  @override
  Future<List<SavedPath>> savedPaths(String key) async =>
      (await _c.listContactPaths(publicKey: key)).data!.paths;

  @override
  Future<SavedPath> addSavedPath(String key, SavedPathCreate body, String? radio) async =>
      (await _c.addContactPath(publicKey: key, savedPathCreate: body, xMCRadio: radio)).data!.path;

  @override
  Future<SavedPath> updateSavedPath(String key, int id, SavedPathUpdate body, String? radio) async =>
      (await _c.updateContactPath(
              publicKey: key, pathId: id, savedPathUpdate: body, xMCRadio: radio))
          .data!
          .path;

  @override
  Future<void> deleteSavedPath(String key, int id, String? radio) async =>
      _c.deleteContactPath(publicKey: key, pathId: id, xMCRadio: radio);

  @override
  Future<Contact> applySavedPath(String key, int id, String? radio) async =>
      (await _c.applyContactPath(publicKey: key, pathId: id, xMCRadio: radio)).data!.contact;

  @override
  Future<List<PendingContact>> pending() async =>
      (await _c.listPendingContacts()).data!.contacts;

  @override
  Future<Operation> approve(List<String> keys, String? radio) async =>
      (await _c.approvePendingContacts(
              contactKeys: ContactKeys(publicKeys: keys), xMCRadio: radio))
          .data!
          .operation;

  @override
  Future<List<ContactOutcome>> reject(List<String> keys, String? radio) async =>
      (await _c.rejectPendingContacts(contactKeys: ContactKeys(publicKeys: keys), xMCRadio: radio))
          .data!
          .outcomes;

  @override
  Future<Map<String, Object?>> previewCleanup(Map<String, Object?> body, String? radio) async {
    final r = await api.dio.post<Object?>('/api/v1/contacts/cleanup/preview',
        data: body, options: Options(headers: {'X-MC-Radio': ?radio}));
    return (r.data as Map).cast<String, Object?>();
  }

  @override
  Future<OperationWithResult> startCleanup(String scope, List<String> keys, String? radio) async {
    final r = await api.dio.post<Object?>('/api/v1/contacts/cleanup',
        data: {'scope': scope, 'public_keys': keys}, options: Options(headers: {'X-MC-Radio': ?radio}));
    final op = ((r.data as Map)['operation'] as Map).cast<String, dynamic>();
    return OperationWithResult.fromJson({'result': null, ...op});
  }

  @override
  Future<Map<String, Object?>> cleanupSettings({Map<String, Object?>? changes, String? radio}) async {
    const path = '/api/v1/contacts/cleanup/settings';
    final r = changes == null
        ? await api.dio.get<Object?>(path)
        : await api.dio.patch<Object?>(path, data: changes, options: Options(headers: {'X-MC-Radio': ?radio}));
    return ((r.data as Map)['settings'] as Map).cast<String, Object?>();
  }

  @override
  Future<Settings> settings() async => (await api.getSettingsApi().getSettings()).data!.settings;

  @override
  Future<Settings> updateSettings(SettingsUpdate body) async =>
      (await api.getSettingsApi().updateSettings(settingsUpdate: body)).data!.settings;

  @override
  Future<List<Room>> rooms() async => (await api.getRoomsApi().listRooms()).data!.rooms;

  @override
  Future<Message> message(String id) async =>
      (await api.getConversationsApi().getMessage(messageId: id)).data!.message;

  @override
  Future<EchoList> echoes(String id) async =>
      (await api.getConversationsApi().listMessageEchoes(messageId: id)).data!;

  @override
  Future<List<Analyzer>> analyzers() async =>
      (await api.getConversationsApi().listAnalyzers()).data!.analyzers;

  @override
  Future<Channel> channel(String channelId) async =>
      (await api.getChannelsApi().getChannel(channelId: channelId)).data!.channel;

  @override
  Future<Blocklist> blockName(String name, String? radio) async =>
      (await _c.blockName(blockName: BlockName(name: name), xMCRadio: radio)).data!;

  @override
  Future<Blocklist> unblockName(String name, String? radio) async =>
      (await _c.unblockName(unblockName: UnblockName(name: name), xMCRadio: radio)).data!;

  @override
  Future<ChannelShare> shareChannel(String channelId) async =>
      (await api.getChannelsApi().shareChannel(channelId: channelId)).data!;

  @override
  Future<Channel> createChannel(ChannelCreate body, String? radio) async =>
      (await api.getChannelsApi().createChannel(channelCreate: body, xMCRadio: radio)).data!.channel;

  @override
  Future<void> deleteChannel(String channelId, String? radio) async =>
      api.getChannelsApi().deleteChannel(channelId: channelId, xMCRadio: radio);

  @override
  Future<void> updateChannel(String channelId, ChannelUpdate body, String? radio) async =>
      api.getChannelsApi().updateChannel(channelId: channelId, channelUpdate: body, xMCRadio: radio);

  @override
  Future<Region> createRegion(String name, String? radio) async =>
      (await api.getRegionsApi().createRegion(regionCreate: RegionCreate(name: name), xMCRadio: radio))
          .data!
          .region;

  @override
  Future<Operation> loginRoom(String key, String? password, bool save, String? radio) async =>
      (await api.getRoomsApi().loginRoom(
        publicKey: key,
        roomLogin: RoomLogin(password: password, save: save),
        xMCRadio: radio,
      ))
          .data!
          .operation;

  @override
  Future<Room> logoutRoom(String key, String? radio) async =>
      (await api.getRoomsApi().logoutRoom(publicKey: key, xMCRadio: radio)).data!.room;

  @override
  Future<Room> room(String key) async => (await api.getRoomsApi().getRoom(publicKey: key)).data!.room;

  @override
  Future<Room> updateRoom(String key, RoomUpdate body, String? radio) async =>
      (await api.getRoomsApi().updateRoom(publicKey: key, roomUpdate: body, xMCRadio: radio)).data!.room;

  NotificationsApi get _n => api.getNotificationsApi();

  @override
  Future<List<NotificationProfile>> notifyProfiles() async =>
      (await _n.listNotificationProfiles()).data!.profiles;

  @override
  Future<NotificationProfile> createNotifyProfile(NotificationProfileWrite body, String? radio) async =>
      (await _n.createNotificationProfile(notificationProfileWrite: body, xMCRadio: radio)).data!.profile;

  @override
  Future<NotificationProfile> updateNotifyProfile(String id, NotificationProfileWrite body, String? radio) async =>
      (await _n.updateNotificationProfile(profileId: id, notificationProfileWrite: body, xMCRadio: radio))
          .data!
          .profile;

  @override
  Future<NotificationProfileDeleted> deleteNotifyProfile(String id, String? radio) async =>
      (await _n.deleteNotificationProfile(profileId: id, xMCRadio: radio)).data!;

  @override
  Future<SearchPage> search(String q, {String? conversation, String? before, int limit = 50}) async =>
      (await api.getConversationsApi().searchMessages(q: q, conversation: conversation, before: before, limit: limit))
          .data!;

  @override
  Future<List<Device>> devices() async => (await api.getAuthApi().listDevices()).data!.devices;

  @override
  Future<void> revokeDevice(int id) async => api.getAuthApi().revokeDevice(deviceId: id);

  @override
  Future<PairingCodeIssued> createPairingCode(PairingCodeRequest body) async =>
      (await api.getAuthApi().createPairingCode(pairingCodeRequest: body)).data!;

  @override
  Future<PairingState?> pairingStatus() async => (await api.getAuthApi().getPairingStatus()).data!.pairing;

  @override
  Future<void> cancelPairingCode() async => api.getAuthApi().cancelPairing();

  @override
  Future<OperationWithResult> startOperation(
          String kind, Map<String, Object?> params, String? radio) async =>
      (await api.getOperationsApi().startOperation(
        operationRequest: OperationRequest(kind: kind, params: params),
        xMCRadio: radio,
      ))
          .data!
          .operation;

  @override
  Future<OperationWithResult> operation(String id) async =>
      (await api.getOperationsApi().getOperation(opId: id)).data!.operation;

  @override
  Future<void> cancelOperation(String id, String? radio) async =>
      api.getOperationsApi().cancelOperation(opId: id, xMCRadio: radio);

  @override
  Future<Map<String, Object?>?> radioStats() async {
    final r = await api.dio.get<Object?>('/api/v1/device/stats');
    final d = r.data;
    final s = d is Map ? d['stats'] : null;
    return s is Map ? s.cast<String, Object?>() : null;
  }

  @override
  Future<List<Region>> regions() async => (await api.getRegionsApi().listRegions()).data!.regions;

  @override
  Future<RegionResult> setDefaultRegion(int? id, String? radio) async => id == null
      ? (await api.getRegionsApi().clearDefaultRegion(xMCRadio: radio)).data!
      : (await api.getRegionsApi().setDefaultRegion(defaultRegion: DefaultRegion(id: id), xMCRadio: radio)).data!;

  @override
  Future<List<Repeater>> repeaters() async => (await api.getRepeatersApi().listRepeaters()).data!.repeaters;

  @override
  Future<List<RepeaterSessionInfo>> repeaterSessions() async =>
      (await api.getRepeatersApi().listRepeaterSessions()).data!.sessions;

  @override
  Future<ServerInfo> serverInfo() async => (await api.getServerApi().getServer()).data!;

  /// The answer carries a one-time code: never logged.
  @override
  Future<WebSessionCode> webSessionCode() async =>
      (await api.getAuthApi().createWebSessionCode()).data!;

  SettingsApi get _s => api.getSettingsApi();

  @override
  Future<List<Analyzer>> allAnalyzers() async =>
      (await api.getConversationsApi().listAnalyzers(includeDisabled: true)).data!.analyzers;

  @override
  Future<Analyzer> createAnalyzer(AnalyzerCreate body, String? radio) async =>
      (await _s.createAnalyzer(analyzerCreate: body, xMCRadio: radio)).data!.analyzer;

  @override
  Future<Analyzer> updateAnalyzer(int id, AnalyzerUpdate body, String? radio) async =>
      (await _s.updateAnalyzer(analyzerId: id, analyzerUpdate: body, xMCRadio: radio)).data!.analyzer;

  @override
  Future<List<Analyzer>> deleteAnalyzer(int id, String? radio) async =>
      (await _s.deleteAnalyzer(analyzerId: id, xMCRadio: radio)).data!.analyzers;

  @override
  Future<List<Analyzer>> setDefaultAnalyzer(int? id, String? radio) async => id == null
      ? (await _s.clearDefaultAnalyzer(xMCRadio: radio)).data!.analyzers
      : (await _s.setDefaultAnalyzer(analyzerDefault: AnalyzerDefault(id: id), xMCRadio: radio)).data!.analyzers;

  @override
  Future<Observer> observer() async => (await _s.getObserver()).data!;

  @override
  Future<ObserverSettings> updateObserverSettings(ObserverSettingsUpdate body, String? radio) async =>
      (await _s.updateObserverSettings(observerSettingsUpdate: body, xMCRadio: radio)).data!.settings;

  @override
  Future<ObserverBroker> createObserverBroker(ObserverBrokerCreate body, String? radio) async =>
      (await _s.createObserverBroker(observerBrokerCreate: body, xMCRadio: radio)).data!.broker;

  @override
  Future<ObserverBroker> updateObserverBroker(int id, ObserverBrokerUpdate body, String? radio) async =>
      (await _s.updateObserverBroker(brokerId: id, observerBrokerUpdate: body, xMCRadio: radio)).data!.broker;

  @override
  Future<List<ObserverBroker>> deleteObserverBroker(int id, String? radio) async =>
      (await _s.deleteObserverBroker(brokerId: id, xMCRadio: radio)).data!.brokers;
}

DevicePathHashSizeEnum? _hash(int size) => switch (size) {
      2 => DevicePathHashSizeEnum.number2,
      3 => DevicePathHashSizeEnum.number3,
      _ => null,
    };

/// v1 codes and error types after which the radio may have carried out the
/// command (it got it, the answer did not come back).
const _maybeDoneCodes = {'radio_timeout', 'gateway_timeout', 'RadioTimeout'};

/// The [ActionFailed] for a failed write. A proxy 502/504 without a v1 body
/// and a lost answer may have happened too.
ActionFailed actionFailedOf(Object e) {
  if (e is ActionFailed) return e;
  if (e is DioException) {
    final status = e.response?.statusCode;
    final code = errorCode(e);
    if (status == null) {
      return ActionFailed(describeError(e), maybeDone: e.type != DioExceptionType.connectionError);
    }
    if (code != null) {
      final err = (e.response?.data as Map)['error'] as Map;
      final msg = err['message'];
      final ch = err['channel'];
      final field = err['field'];
      final reason = err['reason'];
      return ActionFailed(code,
          maybeDone: status == 504 || _maybeDoneCodes.contains(code),
          message: msg is String && msg.trim().isNotEmpty ? msg.trim() : null,
          channel: ch is String && ch.isNotEmpty ? ch : null,
          field: field is String && field.isNotEmpty ? field : null,
          reason: reason is String && reason.isNotEmpty ? reason : null);
    }
    return ActionFailed('http_$status', maybeDone: status == 502 || status == 504);
  }
  return ActionFailed(e.runtimeType.toString());
}

/// Follows an operation to its end: the result of a succeeded one, else
/// [ActionFailed] with its error type. Polls every [every] up to [limit].
/// A 404 while following means the server lost it (restarted): `operation_lost`.
/// [readOnly]: the kind changes nothing, so a timeout is only "no reply".
Future<Object?> followOperation(
  ManageSource api,
  OperationWithResult started, {
  Duration every = const Duration(seconds: 1),
  Duration limit = const Duration(seconds: 90),
  bool readOnly = false,
  int maxFailedPolls = 5,
  void Function(OperationWithResult op)? onPoll,
}) async {
  var op = started;
  final until = DateTime.now().add(limit);
  var failedPolls = 0;
  while (op.state == OperationWithResultStateEnum.running) {
    if (DateTime.now().isAfter(until)) throw ActionFailed('operation_timeout', maybeDone: !readOnly);
    await Future<void>.delayed(every);
    try {
      op = await api.operation(op.id);
      failedPolls = 0;
      onPoll?.call(op);
    } on DioException catch (e) {
      if (e.response?.statusCode == 404 && errorCode(e) != null) {
        throw ActionFailed('operation_lost', maybeDone: !readOnly);
      }
      // A network change while it runs: the server goes on; ask again.
      if (++failedPolls >= maxFailedPolls) rethrow;
    }
  }
  if (op.state == OperationWithResultStateEnum.succeeded) return op.result;
  if (op.state == OperationWithResultStateEnum.cancelled) throw const ActionFailed('cancelled');
  final type = op.errorType ?? op.state.value;
  throw ActionFailed(type, maybeDone: !readOnly && _maybeDoneCodes.contains(type));
}
