import 'package:flutter/services.dart';

/// For a screen that shows or takes a secret.
abstract final class SecretScreen {
  static const _channel = MethodChannel('mc_app/screen');

  /// The screens that want it now: one may open before another is gone.
  static int _open = 0;

  /// No screenshots, and no picture among the recent apps, until [leave].
  static Future<void> enter() async {
    if (++_open == 1) await _set(true);
  }

  static Future<void> leave() async {
    if (--_open == 0) await _set(false);
  }

  static Future<void> _set(bool on) async {
    try {
      await _channel.invokeMethod<void>('secure', on);
    } on MissingPluginException {
      // a test
    }
  }

  /// Copies [text] marked as a secret, which Android 13+ does not show.
  static Future<void> copy(String text) async {
    try {
      await _channel.invokeMethod<void>('copySecret', text);
    } on MissingPluginException {
      await Clipboard.setData(ClipboardData(text: text));
    }
  }
}
