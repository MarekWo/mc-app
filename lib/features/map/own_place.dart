// Where "I" am on the maps (B6). A server's radio stands where its stored
// position says. A radio of the phone's own goes about with the user, so
// there the phone's position counts, while a map is on the screen.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app_providers.dart';
import '../../core/backend/mesh_backend.dart';
import '../../core/routes/route_resolver.dart';
import 'phone_location.dart';

/// The own radio as a map draws it.
class OwnPlace extends OwnRadio {
  const OwnPlace({super.publicKey, super.name, super.lat, super.lon, this.fromPhone = false});

  /// The position is the phone's, not the one stored in the radio.
  final bool fromPhone;

  GeoPoint? get at => hasPosition ? GeoPoint(lat!, lon!) : null;
}

/// The phone's position while someone looks: read only with a map in front
/// (a covered page or a hidden tab pauses its providers) and the app on the
/// screen. Null: none (no permission, location off, no fix yet).
/// The permission is asked for once; after a refusal only the map's own
/// button asks again.
final phonePositionProvider = StreamProvider.autoDispose<GeoPoint?>((ref) {
  final out = StreamController<GeoPoint?>();
  var looking = true, gone = false, run = 0;
  GeoPoint? last;
  var said = false;
  void say(GeoPoint? p) {
    if (gone || (said && p == last)) return;
    said = true;
    last = p;
    out.add(p);
  }

  // The map does not wait for a fix, nor for the answer to the question.
  final first = Timer(const Duration(milliseconds: 700), () => said ? null : say(null));

  // Read here: a provider's life cycle calls below may not use [ref].
  final config = ref.read(configProvider.future);
  final notifier = ref.read(configProvider.notifier);
  var asked = false;

  Future<void> start() async {
    final mine = ++run;
    var ask = false;
    try {
      ask = !asked && !(await config).mapLocationAsked;
    } catch (_) {
      // no config: do not ask
    }
    if (mine != run) return;
    asked = true;
    if (ask) unawaited(notifier.setMapLocationAsked());
    final ok = await PhoneLocation.watch((f) {
      if (mine == run) say(GeoPoint(f.lat, f.lon));
    }, ask: ask);
    if (!ok && mine == run) say(null);
  }

  void stop() {
    run++;
    unawaited(PhoneLocation.unwatch());
  }

  var inFront = switch (WidgetsBinding.instance.lifecycleState) {
    AppLifecycleState.hidden || AppLifecycleState.paused || AppLifecycleState.detached => false,
    _ => true,
  };
  var on = false;
  // A rebuild lets go and takes hold again at once: only what is left counts.
  void settle() => scheduleMicrotask(() {
        final want = looking && inFront && !gone;
        if (want == on) return;
        on = want;
        want ? start() : stop();
      });
  final life = AppLifecycleListener(onHide: () {
    inFront = false;
    settle();
  }, onShow: () {
    inFront = true;
    settle();
  });
  ref.onCancel(() {
    looking = false;
    settle();
  });
  ref.onResume(() {
    looking = true;
    settle();
  });
  ref.onDispose(() {
    gone = true;
    first.cancel();
    life.dispose();
    if (on) stop();
    on = false;
    out.close();
  });
  settle();
  return out.stream;
});

/// The own radio for a map: `ownRadioProvider`, but with the phone's position
/// for a radio of the phone's own (unless switched off for it).
final ownPlaceProvider = Provider.autoDispose.family<AsyncValue<OwnPlace?>, String>((ref, serverId) {
  final own = ref.watch(ownRadioProvider(serverId));
  OwnPlace stored(OwnRadio o) => OwnPlace(publicKey: o.publicKey, name: o.name, lat: o.lat, lon: o.lon);
  final plain = own.whenData((o) => o == null ? null : stored(o));
  final usesPhone = ref.watch(deviceProvider(serverId).select((d) => d?.mapFromPhone ?? false));
  if (!usesPhone) return plain;
  final phone = ref.watch(phonePositionProvider);
  if (!own.hasValue && !own.hasError || !phone.hasValue && !phone.hasError) return const AsyncLoading();
  final at = phone.value;
  if (at == null) return plain;
  final o = own.value;
  return AsyncData(OwnPlace(publicKey: o?.publicKey, name: o?.name, lat: at.lat, lon: at.lon, fromPhone: true));
});
