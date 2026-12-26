import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app_providers.dart';
import '../../core/backend/mesh_backend.dart';

final radioDetailsProvider = FutureProvider.autoDispose.family<RadioDetails?, String>((ref, serverId) async {
  afterRadioSession(ref, serverId);
  final b = await ref.watch(backendProvider(serverId).future);
  return b.radioDetails();
});

/// The server's last read of the counters (no request to the radio). The
/// phone's own radio is asked.
final radioStatsProvider = FutureProvider.autoDispose.family<RadioStatsInfo?, String>((ref, serverId) async {
  afterRadioSession(ref, serverId);
  final b = await ref.watch(backendProvider(serverId).future);
  return b.radioStats();
});

final regionsProvider = FutureProvider.autoDispose.family<List<RegionInfo>, String>((ref, serverId) async {
  afterRadioSession(ref, serverId);
  // Also when a copy from a server is refreshed.
  if (ref.watch(deviceProvider(serverId)) != null) ref.watch(librarySourcesProvider);
  final b = await ref.watch(backendProvider(serverId).future);
  return b.regions();
});

final repeatersProvider = FutureProvider.autoDispose.family<List<RepeaterInfo>, String>((ref, serverId) async {
  final b = await ref.watch(backendProvider(serverId).future);
  return b.repeaters();
});
