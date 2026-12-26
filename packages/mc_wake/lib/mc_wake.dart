import 'package:flutter/services.dart';

/// How an alarm was set.
enum AlarmKind {
  /// On time, also in deep sleep: the app is exempt from battery restrictions,
  /// or the system is older than Android 12.
  exact,

  /// The system may let it come many minutes late.
  inexact,

  /// Not at all: another system than Android.
  none,
}

/// One wake lock and one alarm per Flutter engine.
///
/// The lock keeps the processor awake, not the screen, and ends by itself: at
/// the latest after [longest]. The app must declare
/// android.permission.WAKE_LOCK; without it, and on other systems, [hold] does
/// nothing.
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

  static void Function()? _ring;

  /// Wakes the phone in [time] and calls [ring], instead of the alarm set
  /// before; null: takes that one back. It lives as long as the app's process.
  /// The processor then stays awake for some seconds, for [ring] to ask for more.
  static Future<AlarmKind> alarm(Duration? time, void Function() ring) async {
    _ring = time == null ? null : ring;
    try {
      _channel.setMethodCallHandler((call) async {
        if (call.method == 'alarm') _ring?.call();
      });
      final ms = time == null ? -1 : (time.isNegative ? 0 : time.inMilliseconds);
      return switch (await _channel.invokeMethod<bool>('alarm', ms)) {
        true => AlarmKind.exact,
        false => AlarmKind.inexact,
        null => AlarmKind.none,
      };
    } on MissingPluginException {
      return AlarmKind.none;
    } on PlatformException {
      return AlarmKind.none;
    }
  }
}
