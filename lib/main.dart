import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'features/notifications/notification_ui.dart';
import 'features/notifications/service_bridge.dart';
import 'features/servers/wrapper_import.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  ServiceBridge.instance.attach();
  // Before the first frame: a tap that started the app is read here.
  await NotificationUi.instance.init();
  // Leftovers of the WebView app this one replaced (no-op otherwise).
  unawaited(WrapperImport.deleteOldChannels());
  runApp(const ProviderScope(child: McApp()));
}
