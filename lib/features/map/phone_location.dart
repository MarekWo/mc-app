// The phone's position for "jump to my location". Android's own
// LocationManager over a method channel (MainActivity): no Google Play
// services. The permission is asked only when the user taps the button.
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

  static Future<LocationResult> current() async {
    try {
      final r = await _channel.invokeMapMethod<String, Object?>('current');
      if (r == null) return const LocationUnavailable();
      if (r['error'] == 'denied') return const LocationDenied();
      final lat = r['lat'], lon = r['lon'];
      if (lat is double && lon is double) return LocationFix(lat, lon);
      return const LocationUnavailable();
    } on PlatformException {
      return const LocationUnavailable();
    } on MissingPluginException {
      return const LocationUnavailable();
    }
  }
}
