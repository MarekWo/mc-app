// meshcore:// links handed to the app by Android (MainActivity), at a cold
// start and while it runs.
import 'dart:async';

import 'package:flutter/services.dart';

class ContactLinks {
  ContactLinks._() {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'link' && call.arguments is String) _links.add(call.arguments as String);
    });
  }
  static final instance = ContactLinks._();

  static const _channel = MethodChannel('mc_app/links');
  final _links = StreamController<String>.broadcast();

  Stream<String> get links => _links.stream;

  /// The link the app was started with, once.
  Future<String?> initial() async {
    try {
      return await _channel.invokeMethod<String>('initial');
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }
}
