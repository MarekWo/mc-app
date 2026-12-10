import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app_providers.dart';
import '../../core/backend/mesh_backend.dart';
import '../servers/server_config.dart';
import 'web_links.dart';
import 'web_ui_page.dart';

/// Opens the web UI of a saved server, with its stored proxy login.
/// [path]: a page of the web UI to open (e.g. `/repeaters/manage?pubkey=..`).
/// [title]: the screen's title (default: the server's name).
///
/// Where the server signs the web view on (API revision 8, `auth.web_session`)
/// the view is signed in as this device with the app's look; otherwise it
/// shows the web UI's own login, as before.
Future<void> openWebUi(
  BuildContext context,
  WidgetRef ref,
  ServerConfig s, {
  String? path,
  String? title,
}) async {
  final secrets = await ref.read(secretStoreProvider).read(s.id);
  MeshBackend? backend;
  var support = WebUiSupport.none;
  var role = DeviceRole.unknown;
  try {
    final b = await ref.read(backendProvider(s.id).future);
    backend = b;
    support = await b.webUiSupport();
    if (support.signOn) role = await b.role();
  } catch (_) {
    // No session (a removed or revoked server): the plain web UI.
  }
  if (!context.mounted) return;
  final b = backend;
  final p = path ?? '/';
  await Navigator.of(context).push(MaterialPageRoute<void>(
    builder: (_) => WebUiPage(
      baseUrl: s.baseUrl,
      title: title ?? s.name,
      proxyUser: s.proxyUser,
      proxyPassword: secrets.proxyPassword,
      path: p,
      signOn: support.signOn && b != null ? b.webSignOnCode : null,
      // Only a confirmed owner may keep an older session of this view.
      logoutFirst: role != DeviceRole.owner,
      closesItself: WebLink(p).closesItself,
      embed: WebLink(p).embedded,
    ),
  ));
}

/// Opens one hybrid screen ([link]) by the server's id.
Future<void> openWebLink(BuildContext context, WidgetRef ref, String serverId, WebLink link, {String? title}) async {
  final server = ref.read(configProvider).value?.server(serverId);
  if (server == null) return;
  await openWebUi(context, ref, server, path: link.path, title: title);
}
