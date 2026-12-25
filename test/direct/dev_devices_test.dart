import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mc_app/app_providers.dart';
import 'package:mc_app/features/direct/dev_devices.dart';

void main() {
  testWidgets('two quick taps on "Add device" open one dialog; closing it leaves the screen', (t) async {
    await t.pumpWidget(ProviderScope(
      overrides: [appDirProvider.overrideWith((ref) async => Directory.systemTemp.createTempSync('mcapp_dev'))],
      child: const MaterialApp(home: Scaffold(body: DevDevices())),
    ));
    final add = find.text('Add device (dev)');
    await t.tap(add);
    await t.tap(add, warnIfMissed: false);
    await t.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    await t.tap(find.text('Cancel'));
    await t.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(add, findsOneWidget);
  });
}
