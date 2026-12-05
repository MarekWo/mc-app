import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'features/notifications/service_bridge.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  ServiceBridge.instance.attach();
  runApp(const ProviderScope(child: McApp()));
}
