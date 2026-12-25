import 'package:flutter/services.dart';

/// One wake lock per Flutter engine. It keeps the processor awake, not the
/// screen, and ends by itself: at the latest after [longest].
///
/// The app must declare android.permission.WAKE_LOCK; without it, and on other
/// systems, [hold] does nothing.
abstract final class McWake {
  static const _channel = MethodChannel('it.wojtaszek/mc_wake');

  /// The platform side cuts longer times to this too.
  static const longest = Duration(minutes: 3);

  /// Awake for [time] from now, instead of what was asked before. Zero or
  /// less: let go now. True: the lock is held.
  static Future<bool> hold(Duration time) async {
    final ms = time.inMilliseconds.clamp(0, longest.inMilliseconds);
    try {
      return await _channel.invokeMethod<bool>('hold', ms) ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }
}
