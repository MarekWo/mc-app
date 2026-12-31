// App-wide state (Riverpod). Screens read these; data flows from the
// MeshBackend of each server session.
import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import 'core/app_language.dart';
import 'core/backend/mesh_backend.dart';
import 'core/log.dart';
import 'core/net/http.dart';
import 'core/session/mesh_session.dart';
import 'core/storage/config_store.dart';
import 'core/storage/secret_store.dart';
import 'features/direct/db/radio_db.dart';
import 'features/direct/device_config.dart';
import 'features/direct/device_secrets.dart';
import 'features/direct/device_session.dart';
import 'features/direct/direct_backend.dart';
import 'features/direct/service_ports.dart';
import 'features/direct/library_sync.dart';
import 'features/direct/settings_library.dart';
import 'features/notifications/alert_poster.dart' show LocalAlertPoster;
import 'features/notifications/notification_ui.dart';
import 'features/notifications/service_control.dart';
import 'features/servers/server_config.dart';
import 'features/servers/wrapper_import.dart';
import 'features/sync/db/data_db.dart';
import 'features/sync/remote_backend.dart';
import 'features/sync/manage_source.dart';
import 'features/sync/server_session.dart';
import 'features/sync/sync_source.dart';

final appDirProvider = FutureProvider<Directory>((ref) => getApplicationSupportDirectory());

/// One object for all radios: a change made at one is seen at the others.
final settingsLibraryProvider = FutureProvider<SettingsLibrary>((ref) async {
  final l = SettingsLibrary(await ref.watch(appDirProvider.future));
  ref.onDispose(l.close);
  return l;
});

/// Which parts of the library come from a server; emits after every change of
/// the library.
final librarySourcesProvider = StreamProvider<Map<LibraryKind, LibrarySource>>((ref) async* {
  final l = await ref.watch(settingsLibraryProvider.future);
  yield (await l.load()).sources;
  yield* l.changes.asyncMap((_) async => (await l.load()).sources);
});

final librarySyncProvider = FutureProvider<LibrarySync>((ref) async => LibrarySync(
      library: await ref.watch(settingsLibraryProvider.future),
      servers: () async => (await ref.read(configProvider.future)).servers,
      open: (s) => ref.read(sessionsProvider).forReading(s),
    ));

final secretStoreProvider = Provider<SecretStore>((ref) => SecureSecretStore());

final deviceSecretsProvider = Provider<DeviceSecretStore>((ref) => SecureDeviceSecretStore());

final configProvider = AsyncNotifierProvider<ConfigNotifier, AppConfig>(ConfigNotifier.new);

class ConfigNotifier extends AsyncNotifier<AppConfig> implements ServerStateSink {
  late ConfigStore _store;

  @override
  Future<AppConfig> build() async {
    _store = ConfigStore(await ref.watch(appDirProvider.future));
    final cfg = await _store.load();
    if (cfg.pausedDevice == null) return cfg;
    // The app was killed while a radio was being added.
    final next = cfg.resumed();
    try {
      await _store.save(next);
    } catch (e) {
      Log('config').i('save_failed', {'err': e.runtimeType}); // the next change saves it
    }
    return next;
  }

  Future<void> _updates = Future.value();

  /// One change after another: two at once wrote the same temporary file (the
  /// second rename failed) and started from the same config, so one was lost.
  Future<AppConfig> _update(AppConfig Function(AppConfig) f) {
    final run = _updates.then((_) => _updateNow(f));
    // A failed change is its caller's; the next one goes on.
    _updates = run.then<void>((_) {}, onError: (_) {});
    return run;
  }

  Future<AppConfig> _updateNow(AppConfig Function(AppConfig) f) async {
    final current = state.value ?? await future;
    final next = f(current);
    await _store.save(next);
    state = AsyncData(next);
    return next;
  }

  /// Adds a paired server or replaces one with the same id.
  Future<void> putServer(ServerConfig server, ServerSecrets secrets) async {
    await ref.read(secretStoreProvider).write(server.id, secrets);
    await _update((c) => c.copyWith(servers: [
          for (final s in c.servers)
            if (s.id != server.id) s,
          server,
        ]));
  }

  /// The name shown for a server on this phone only (the server keeps its
  /// own). Empty: back to the default ([serverDisplayName]).
  Future<void> renameServer(String id, String name) async {
    await _update((c) => c.copyWith(servers: [
          for (final s in c.servers)
            s.id == id
                ? s.copyWith(name: name.trim().isEmpty ? serverDisplayName('', s.baseUrl) : name.trim())
                : s,
        ]));
  }

  Future<void> removeServer(String id) async {
    await ref.read(sessionsProvider).close(id);
    await ref.read(secretStoreProvider).delete(id);
    await _update((c) => c.copyWith(servers: [
          for (final s in c.servers)
            if (s.id != id) s,
        ]));
    final dir = await ref.read(appDirProvider.future);
    try {
      await (await ref.read(settingsLibraryProvider.future)).unlinkServer(id);
    } catch (e) {
      Log('config').i('unlink_failed', {'err': e.runtimeType}); // the next refresh does it
    }
    await for (final f in dir.list()) {
      if (f is File && f.uri.pathSegments.last.startsWith('data_${id}_')) {
        await f.delete();
      }
    }
    await LocalAlertPoster.forget(dir, id);
  }

  /// The in-app notifications switch. Also asks the server to send (or stop
  /// sending) alerts to this device.
  Future<void> setNotifications(bool on) async {
    final cfg = await _update((c) => c.copyWith(notificationsEnabled: on));
    await ref.read(sessionsProvider).setServiceMode(serviceNeedsOf(cfg));
  }

  /// Alerts of one server or radio, on this phone only; the link stays (B15).
  Future<void> setMuted(String id, bool on) => _update((c) => c.copyWith(
        servers: [for (final s in c.servers) s.id == id ? s.copyWith(muted: on) : s],
        devices: [for (final d in c.devices) d.id == id ? d.copyWith(muted: on) : d],
      ));

  /// Adds a radio, or an address to one already there.
  Future<void> putDevice(DeviceConfig device) async {
    final known = (state.value ?? await future).device(device.id) != null;
    await _update((c) => c.copyWith(devices: DeviceConfig.put(c.devices, device)));
    // Removed earlier in this run: its closed backend is still remembered.
    if (!known) ref.invalidate(backendProvider(device.id));
  }

  /// Lets a radio go for a moment; [resumeDevice] takes it back.
  Future<void> pauseDevice(String id) => _update((c) => c.copyWith(
      pausedDevice: () => id, devices: [for (final d in c.devices) d.id == id ? d.copyWith(connect: false) : d]));

  Future<void> resumeDevice() => _update((c) => c.resumed());

  /// Connects a radio (and no other) or lets it go.
  Future<void> connectDevice(String id, bool on) => _update((c) => c.copyWith(
      devices: on ? DeviceConfig.only(c.devices, id) : [for (final d in c.devices) d.id == id ? d.copyWith(connect: false) : d]));

  Future<void> _changeDevice(String id, DeviceConfig Function(DeviceConfig d) f) =>
      _update((c) => c.copyWith(devices: [for (final d in c.devices) d.id == id ? f(d) : d]));

  /// The name shown on this phone; the radio keeps its own.
  Future<void> renameDevice(String id, String name) => _changeDevice(id, (d) => d.copyWith(name: name.trim()));

  /// Whose position the maps show as the own one: the phone's or the radio's.
  Future<void> setMapFromPhone(String id, bool on) => _changeDevice(id, (d) => d.copyWith(mapFromPhone: on));

  /// The question about new nodes was answered, or put aside.
  Future<void> newNodesAsked(String id) => _changeDevice(id, (d) => d.copyWith(askNewNodes: false));

  /// The size of the path hashes was seen to, or is the user's already.
  Future<void> hashesSeenTo(String id) => _changeDevice(id, (d) => d.copyWith(widerHashes: false));

  /// The first one is used. A radio without an address could not be reached
  /// again, so an empty list changes nothing.
  Future<void> setDeviceAddresses(String id, List<RadioAddress> addresses) =>
      _changeDevice(id, (d) => addresses.isEmpty ? d : d.copyWith(addresses: addresses));

  /// Forgets a radio, its history and its keys. It must not be connected: the
  /// service still has its database open.
  Future<void> removeDevice(String id) async {
    await ref.read(sessionsProvider).close(id);
    await ref.read(deviceSecretsProvider).deleteRadio(id);
    await _update((c) => c.copyWith(devices: [
          for (final d in c.devices)
            if (d.id != id) d,
        ]));
    final dir = await ref.read(appDirProvider.future);
    await RadioDb.deleteFiles(dir, id);
    await LocalAlertPoster.forget(dir, id);
  }

  Future<void> setDiagnosticLog(bool on) => _update((c) => c.copyWith(diagnosticLog: on));

  Future<void> setTheme(String theme) => _update((c) => c.copyWith(theme: theme));

  Future<void> setImagePreviews(bool on) => _update((c) => c.copyWith(imagePreviews: on));

  /// recent or name.
  Future<void> setChatSort(String sort) => _update((c) => c.copyWith(chatSort: sort));
  Future<void> setRouteMapAllPaths(bool on) => _update((c) => c.copyWith(routeMapAllPaths: on));
  Future<void> setBatteryLinear(bool on) => _update((c) => c.copyWith(batteryLinear: on));
  Future<void> setMapLocationAsked() => _update((c) => c.copyWith(mapLocationAsked: true));
  Future<void> setBatteryVolts(bool on) => _update((c) => c.copyWith(batteryVolts: on));

  /// The app's language, also written to the system's per-app language
  /// (Android 13+) so the two say the same.
  Future<void> setLanguage(String language) async {
    final l = normalLanguage(language);
    await _update((c) => c.copyWith(language: l));
    if (await SystemAppLanguage.instance.read() == null) return; // no such setting
    await SystemAppLanguage.instance.write(l);
    await _update((c) => c.copyWith(systemLanguage: l));
  }

  /// Keeps the app's language and the system's per-app one (Android 13+) the
  /// same, the last choice winning: a system value that changed since the app
  /// last saw it was set in the system settings and is taken (so is one found
  /// the first time while the app is still on its default); otherwise the
  /// app's choice is written there.
  Future<void> syncSystemLanguage() async {
    final sys = await SystemAppLanguage.instance.read();
    if (sys == null) return;
    final c = state.value ?? await future;
    final changedThere = c.systemLanguage != null
        ? sys != c.systemLanguage
        : c.language == 'system' && sys != 'system';
    if (changedThere) {
      await _update((x) => x.copyWith(language: sys, systemLanguage: sys));
    } else if (sys != c.language) {
      await SystemAppLanguage.instance.write(c.language);
      await _update((x) => x.copyWith(systemLanguage: c.language));
    } else if (c.systemLanguage != sys) {
      await _update((x) => x.copyWith(systemLanguage: sys));
    }
  }

  /// The offer of the old app's addresses is done (used up or dismissed).
  Future<void> finishWrapperImport() async {
    await _update((c) => c.copyWith(wrapperImportDone: true));
    await WrapperImport.clearSecrets();
  }

  @override
  Future<void> radioChanged(String serverId, String? radio) async {
    final s = (state.value ?? await future).server(serverId);
    if (s == null) return;
    await _update((c) => c.copyWith(servers: [
          for (final x in c.servers) x.id == serverId ? x.copyWith(lastRadio: radio) : x,
        ]));
  }

  @override
  Future<void> authRevoked(String serverId) async {
    final s = (state.value ?? await future).server(serverId);
    if (s == null || s.authRevoked) return;
    await _update((c) => c.copyWith(servers: [
          for (final x in c.servers) x.id == serverId ? x.copyWith(authRevoked: true) : x,
        ]));
  }
}

/// Open sessions, one per server or radio, created on first use.
final sessionsProvider = Provider<SessionRegistry>((ref) {
  final r = SessionRegistry(ref);
  ref.onDispose(r.closeAll);
  return r;
});

/// A few reads change nothing of what the app knows of a server: a late refusal
/// of an old token must not undo a new pairing. The session finds out itself.
class _NoSink implements ServerStateSink {
  const _NoSink();
  @override
  Future<void> radioChanged(String serverId, String? radio) async {}
  @override
  Future<void> authRevoked(String serverId) async {}
}

class SessionRegistry {
  SessionRegistry(this._ref);
  final Ref _ref;
  final _sessions = <String, Future<MeshSession>>{};
  bool _foreground = true;

  Future<MeshSession> get(String serverId) => _sessions.putIfAbsent(serverId, () {
        final opening = _open(serverId);
        // One that could not be opened is tried again by the next caller.
        opening.then<void>((_) {}, onError: (_) {
          if (identical(_sessions[serverId], opening)) _sessions.remove(serverId);
        });
        return opening;
      });

  Future<MeshSession> _open(String serverId) async {
    final cfg = await _ref.read(configProvider.future);
    if (cfg.device(serverId) != null) {
      final dir = await _ref.read(appDirProvider.future);
      final session = DeviceSession(DirectBackend(
          publicKey: serverId,
          db: RadioDb.open(dir, serverId),
          port: UiEnginePort.instance,
          secrets: _ref.read(deviceSecretsProvider),
          library: await _ref.read(settingsLibraryProvider.future),
          onQuiet: (conv) => NotificationUi.instance.conversationQuiet(serverId, conv)));
      // One that is switched off has no engine to answer.
      await session.start(serviceMode: cfg.activeDevice?.id == serverId);
      return session;
    }
    final (backend, endpoint) = await _remote(cfg.server(serverId)!);
    final session = ServerSession(serverId: serverId, backend: backend, endpoint: endpoint);
    final serviceMode = cfg.notificationsEnabled && await ServiceControl.isRunning;
    await session.start(serviceMode: serviceMode);
    session.setForeground(_foreground);
    return session;
  }

  /// A backend that is not started: no socket, no sync, no database. For a few
  /// reads; the caller disposes of it.
  Future<MeshBackend> forReading(ServerConfig server) async => (await _remote(server, sink: const _NoSink())).$1;

  Future<(RemoteBackend, Endpoint)> _remote(ServerConfig server, {ServerStateSink? sink}) async {
    final serverId = server.id;
    final secrets = await _ref.read(secretStoreProvider).read(serverId);
    final dir = await _ref.read(appDirProvider.future);
    final endpoint = Endpoint(
      baseUrl: server.baseUrl,
      token: secrets.token,
      proxyUser: server.proxyUser,
      proxyPassword: secrets.proxyPassword,
    );
    final api = buildApi(endpoint);
    final backend = RemoteBackend(
      serverId: serverId,
      dataDir: dir,
      source: RemoteSyncSource(api),
      writes: RemoteWriteSource(api),
      manage: RemoteManageSource(api),
      sink: sink ?? _ref.read(configProvider.notifier),
      lastRadio: server.lastRadio,
      openDb: DataDb.open,
    );
    return (backend, endpoint);
  }

  Future<void> setServiceMode(ServiceNeeds needs) async {
    final active = (await _ref.read(configProvider.future)).activeDevice?.id;
    for (final f in _sessions.values) {
      final s = await f;
      s.setServiceMode(s is DeviceSession ? needs.device && s.id == active : needs.servers);
    }
  }

  Future<void> setForeground(bool fg) async {
    _foreground = fg;
    for (final s in _sessions.values) {
      (await s).setForeground(fg);
    }
  }

  Future<void> close(String serverId) async {
    final s = _sessions.remove(serverId);
    if (s == null) return;
    try {
      // Never let a stuck socket or database block pairing or removal.
      await (await s).dispose().timeout(const Duration(seconds: 5));
    } catch (e) {
      Log('sessions').i('close_failed', {'err': e.runtimeType});
    }
  }

  Future<void> closeAll() async {
    for (final id in _sessions.keys.toList()) {
      await close(id);
    }
  }
}

final backendProvider = FutureProvider.family<MeshBackend, String>(
    (ref, serverId) async => (await ref.read(sessionsProvider).get(serverId)).mesh);

final conversationsProvider =
    StreamProvider.family<List<ConversationSummary>, String>((ref, serverId) async* {
  final backend = await ref.watch(backendProvider(serverId).future);
  yield* backend.watchConversations();
});

final messagesProvider = StreamProvider.family<List<ChatMessage>, (String, String)>(
    (ref, key) async* {
  final backend = await ref.watch(backendProvider(key.$1).future);
  yield* backend.watchMessages(key.$2);
});

/// Unsent drafts by conversation id (local).
final draftsProvider = StreamProvider.family<Map<String, String>, String>((ref, serverId) async* {
  final backend = await ref.watch(backendProvider(serverId).future);
  yield* backend.watchDrafts();
});

final statusProvider = StreamProvider.family<BackendStatus, String>((ref, serverId) async* {
  final backend = await ref.watch(backendProvider(serverId).future);
  yield* backend.watchStatus();
});

final outgoingProvider = StreamProvider.family<List<OutgoingMessage>, (String, String)>(
    (ref, key) async* {
  final backend = await ref.watch(backendProvider(key.$1).future);
  yield* backend.watchOutgoing(key.$2);
});

/// One conversation of a server, from the local list (null: not known yet).
final conversationProvider = Provider.family<ConversationSummary?, (String, String)>((ref, key) {
  final list = ref.watch(conversationsProvider(key.$1)).value;
  if (list == null) return null;
  for (final c in list) {
    if (c.id == key.$2) return c;
  }
  return null;
});

/// A radio tells its name and limits in a session: asked again after each.
void afterRadioSession(Ref ref, String id) {
  if (ref.watch(deviceProvider(id)) == null) return;
  ref.watch(statusProvider(id).select((s) => (s.value?.link, s.value?.syncing)));
}

final limitsProvider = FutureProvider.family<SendLimits?, String>((ref, serverId) async {
  afterRadioSession(ref, serverId);
  final backend = await ref.watch(backendProvider(serverId).future);
  return backend.sendLimits();
});

/// Addresses the old WebView app saved that are not paired yet; empty once
/// the offer is done.
final wrapperOffersProvider = FutureProvider<List<WrapperServer>>((ref) async {
  final cfg = await ref.watch(configProvider.future);
  if (cfg.wrapperImportDone) return const [];
  final offers = await WrapperImport.read(known: cfg.servers.map((s) => s.baseUrl));
  if (offers == null) return const [];
  if (offers.isEmpty) {
    // Nothing (left) to offer: never look again.
    unawaited(ref.read(configProvider.notifier).finishWrapperImport());
  }
  return offers;
});

// ---- stage 4.4: contacts, rooms, map

final contactsProvider = StreamProvider.family<List<Contact>, String>((ref, serverId) async* {
  final backend = await ref.watch(backendProvider(serverId).future);
  yield* backend.watchContacts();
});

final contactProvider = StreamProvider.family<Contact?, (String, String)>((ref, key) async* {
  final backend = await ref.watch(backendProvider(key.$1).future);
  yield* backend.watchContact(key.$2);
});

final roleProvider = FutureProvider.family<DeviceRole, String>((ref, serverId) async {
  final backend = await ref.watch(backendProvider(serverId).future);
  return backend.role();
});

/// What the server's web UI offers the app (stage 4.10): the hybrid screens
/// show only where it signs the web view on and has the app look.
final webUiSupportProvider = FutureProvider.family<WebUiSupport, String>((ref, serverId) async {
  try {
    final backend = await ref.watch(backendProvider(serverId).future);
    return await backend.webUiSupport();
  } catch (_) {
    // Offline or unreachable: the plain web UI for now, asked again later.
    final retry = Timer(const Duration(seconds: 30), ref.invalidateSelf);
    ref.onDispose(retry.cancel);
    return WebUiSupport.none;
  }
});

/// What the connection can do. While a server cannot be reached (asked again
/// later) its newer features are not known, so screens fall back to older
/// paths.
/// What this kind of connection lacks for good ([Capabilities.lacks]), known at
/// once: a radio's list is fixed. Nothing is ever missing on a server here; what
/// depends on its version is [capabilitiesProvider]'s.
Capabilities _fixed(DeviceConfig? device) =>
    device == null ? Capabilities.unknown : DirectBackend.capabilitiesOfRadio;

/// For a build method.
Capabilities capabilitiesNow(WidgetRef ref, String id) => _fixed(ref.watch(deviceProvider(id)));

/// Whether the user may do [c] here: the owner's, and this connection has it.
/// For a callback; a build method watches instead.
bool mayDo(WidgetRef ref, String id, Cap c) =>
    ref.read(roleProvider(id)).value == DeviceRole.owner && !lacksNow(ref, id, c);

/// [Capabilities.has] for a callback: false for a server, whatever it can do.
bool radioCan(WidgetRef ref, String id, Cap c) => _fixed(ref.read(deviceProvider(id))).has(c);

/// [Capabilities.lacks] for a callback.
bool lacksNow(WidgetRef ref, String id, Cap c) => _fixed(ref.read(deviceProvider(id))).lacks(c);

/// The app talks to a radio here, not to a server. For a build method; a
/// callback reads [deviceProvider].
bool isRadioNow(WidgetRef ref, String id) => ref.watch(deviceProvider(id)) != null;

/// The radio with this id; null: the id is a server's.
final deviceProvider = Provider.family<DeviceConfig?, String>(
    (ref, id) => ref.watch(configProvider.select((c) => c.value?.device(id))));

final capabilitiesProvider = FutureProvider.family<Capabilities, String>((ref, serverId) async {
  // Asked again when the link comes up (the backend then reads them anew).
  ref.watch(statusProvider(serverId).select((s) => s.value?.link == LinkState.live));
  MeshBackend? backend;
  try {
    final MeshBackend b = await ref.watch(backendProvider(serverId).future);
    backend = b;
    return await b.loadCapabilities();
  } catch (_) {
    final retry = Timer(const Duration(seconds: 30), ref.invalidateSelf);
    ref.onDispose(retry.cancel);
    return backend?.capabilities ?? Capabilities.unknown;
  }
});

final ownRadioProvider = FutureProvider.family<OwnRadio?, String>((ref, serverId) async {
  afterRadioSession(ref, serverId);
  final backend = await ref.watch(backendProvider(serverId).future);
  return backend.ownRadio();
});

final roomsProvider = FutureProvider.autoDispose.family<List<RoomInfo>, String>((ref, serverId) async {
  final backend = await ref.watch(backendProvider(serverId).future);
  // Room state follows the conversations (login, can_post): read again when they change.
  ref.watch(conversationsProvider(serverId));
  return backend.rooms();
});

final pendingProvider =
    FutureProvider.autoDispose.family<List<PendingContact>, String>((ref, serverId) async {
  // A radio's nodes come in while the list is open; a server is asked again by
  // the screens.
  if (ref.watch(deviceProvider(serverId)) != null) {
    ref.watch(contactsProvider(serverId)
        .select((l) => [for (final c in l.value ?? const <Contact>[]) if (c.pending) c.publicKey].join()));
  }
  final backend = await ref.watch(backendProvider(serverId).future);
  return backend.pendingContacts();
});
