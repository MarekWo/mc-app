// The phone's position: "jump to my location", and the own place on the maps
// of a radio of the phone's own (B6). Android's own LocationManager over a
// method channel (MainActivity): no Google Play services. Read only while the
// app is in front, never logged, never sent anywhere.
import 'dart:async';

import 'package:flutter/services.dart';

sealed class LocationResult {
  const LocationResult();
}

class LocationFix extends LocationResult {
  const LocationFix(this.lat, this.lon);
  final double lat;
  final double lon;
}

class LocationDenied extends LocationResult {
  const LocationDenied();
}

class LocationUnavailable extends LocationResult {
  const LocationUnavailable();
}

abstract final class PhoneLocation {
  static const _channel = MethodChannel('mc_app/location');

  /// One reading. Asks for the permission when there is none.
  static Future<LocationResult> current() async {
    try {
      return _result(await _channel.invokeMapMethod<String, Object?>('current'));
    } on PlatformException {
      return const LocationUnavailable();
    } on MissingPluginException {
      return const LocationUnavailable();
    }
  }

  /// Every new position goes to [onFix] until [unwatch]; one watcher at a
  /// time. False: no permission ([ask]: asked for it first) or no location.
  static Future<bool> watch(void Function(LocationFix) onFix, {required bool ask}) async {
    _channel.setMethodCallHandler((call) async {
      if (call.method != 'position' || call.arguments is! Map) return;
      if (_result((call.arguments as Map).cast<String, Object?>()) case final LocationFix fix) onFix(fix);
    });
    try {
      return await _channel.invokeMethod<bool>('watch', {'ask': ask}) ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  static Future<void> unwatch() async {
    _channel.setMethodCallHandler(null);
    try {
      await _channel.invokeMethod<void>('unwatch');
    } on PlatformException {
      // nothing was watched
    } on MissingPluginException {
      // tests
    }
  }

  static LocationResult _result(Map<String, Object?>? r) => switch (r) {
        {'lat': final double lat, 'lon': final double lon} => LocationFix(lat, lon),
        {'error': 'denied'} => const LocationDenied(),
        _ => const LocationUnavailable(),
      };
}
