// meshcore:// links handed to the app by Android (MainActivity), at a cold
// start and while it runs.
import 'dart:async';

import 'package:flutter/services.dart';

import '../../core/storage/config_store.dart';
import '../direct/direct_mode.dart';

/// Where a contact or a channel from a link can be added. That is the owner's: a
/// viewer token (e.g. the demo) cannot. Of the radios only the one switched on.
List<({String id, String name})> linkTargets(AppConfig cfg, {bool directBuilt = directModeBuilt}) => [
      for (final s in cfg.servers)
        if (s.active && s.role != 'viewer') (id: s.id, name: s.name),
      if (cfg.activeDevice case final d? when directBuilt) (id: d.id, name: d.name),
    ];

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
