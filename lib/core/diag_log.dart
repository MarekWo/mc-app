import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'log.dart';

/// The folder of the diagnostic log: the app's own external files folder
/// (`Android/data/<package>/files/logs`), readable with adb from a release
/// build. Null where there is none.
Future<Directory?> diagnosticLogDir() async {
  final ext = Platform.isAndroid ? await getExternalStorageDirectory() : null;
  if (ext == null) return null;
  return Directory(p.join(ext.path, 'logs'));
}

/// Switches this isolate's file log on or off. [name]: `ui` or `svc`.
Future<void> applyDiagnosticLog(bool on, String name) async {
  if (!on) {
    Log.sink = null;
    return;
  }
  if (Log.sink != null) return;
  final dir = await diagnosticLogDir();
  if (dir == null) return;
  Log.sink = FileLogSink(dir, name);
  Log('log').i('file_log_on', {'isolate': name});
}
