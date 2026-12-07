import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app_providers.dart';
import '../servers/server_config.dart';
import 'web_ui_page.dart';

/// Opens the web UI of a saved server, with its stored proxy login.
/// [path]: a page of the web UI to open (e.g. `/repeaters/manage?pubkey=..`).
Future<void> openWebUi(BuildContext context, WidgetRef ref, ServerConfig s, {String? path}) async {
  final secrets = await ref.read(secretStoreProvider).read(s.id);
  if (!context.mounted) return;
  await Navigator.of(context).push(MaterialPageRoute<void>(
    builder: (_) => WebUiPage(
      baseUrl: s.baseUrl,
      title: s.name,
      proxyUser: s.proxyUser,
      proxyPassword: secrets.proxyPassword,
      path: path,
    ),
  ));
}
