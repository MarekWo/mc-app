import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app_providers.dart';
import '../../l10n/app_localizations.dart';
import '../contacts/add_contact.dart' show disposeLater;
import 'server_config.dart';

/// Asks for the name a server is shown under on this phone and saves it.
Future<void> renameServer(BuildContext context, WidgetRef ref, ServerConfig server) async {
  final l10n = AppLocalizations.of(context);
  final ctl = TextEditingController(text: server.name);
  final name = await showDialog<String>(
    context: context,
    builder: (d) => AlertDialog(
      title: Text(l10n.renameServer),
      content: TextField(
        controller: ctl,
        autofocus: true,
        maxLength: 40,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(
          labelText: l10n.serverNameLabel,
          helperText: l10n.serverNameHelper,
          helperMaxLines: 3,
        ),
        onSubmitted: (v) => Navigator.pop(d, v),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(d), child: Text(l10n.cancel)),
        TextButton(onPressed: () => Navigator.pop(d, ctl.text), child: Text(l10n.save)),
      ],
    ),
  );
  disposeLater(ctl);
  if (name == null || name.trim() == server.name) return;
  await ref.read(configProvider.notifier).renameServer(server.id, name);
}
