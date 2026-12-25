import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mc_app/app_providers.dart';
import 'package:mc_app/core/storage/config_store.dart';

void main() {
  late Directory dir;
  late ProviderContainer c;
  setUp(() {
    dir = Directory.systemTemp.createTempSync('mcapp_cfg');
    c = ProviderContainer(overrides: [appDirProvider.overrideWith((ref) async => dir)]);
  });
  tearDown(() {
    c.dispose();
    dir.deleteSync(recursive: true);
  });

  test('changes made at the same moment are all kept', () async {
    final n = c.read(configProvider.notifier);
    await Future.wait([
      n.setTheme('dark'),
      n.setChatSort('name'),
      n.setImagePreviews(false),
      n.setRouteMapAllPaths(false),
      n.setDiagnosticLog(true),
    ]);
    for (final cfg in [await c.read(configProvider.future), await ConfigStore(dir).load()]) {
      expect((cfg.theme, cfg.chatSort, cfg.imagePreviews, cfg.routeMapAllPaths, cfg.diagnosticLog),
          ('dark', 'name', false, false, true));
    }
  });

  test('a change that cannot be saved fails alone; the next one is saved', () async {
    await c.read(configProvider.future);
    final n = c.read(configProvider.notifier);
    // A folder in the way of the temporary file.
    final block = Directory('${dir.path}/config.json.tmp')..createSync();
    await expectLater(n.setTheme('dark'), throwsA(isA<FileSystemException>()));
    block.deleteSync();
    await n.setChatSort('name');
    final cfg = await ConfigStore(dir).load();
    expect((cfg.theme, cfg.chatSort), ('system', 'name'));
  });
}
