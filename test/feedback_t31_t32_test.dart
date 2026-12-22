// T31-T32 (2026-12-22): contact cleanup only for an owner; a direct chat says
// before typing that the contact is not on the radio.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mc_app/app_providers.dart';
import 'package:mc_app/core/backend/mesh_backend.dart';
import 'package:mc_app/features/contacts/contacts_page.dart';
import 'package:mc_app/features/webui/web_tools_page.dart';
import 'package:mc_app/l10n/app_localizations_en.dart';

import 'chat_widgets_test.dart' show app;
import 'feedback_t27_t30_test.dart' show CleanupBackend;

final en = AppLocalizationsEn();

void main() {
  group('T31: contact cleanup is for an owner', () {
    for (final role in DeviceRole.values) {
      for (final native in [true, false]) {
        final owner = role == DeviceRole.owner;
        final server = native ? 'a server that has it' : 'an older server';
        CleanupBackend backend() =>
            CleanupBackend(myRole: role, features: native ? const {contactsCleanupFeature} : const {});

        testWidgets('Contacts menu, ${role.name}, $server', (t) async {
          await t.pumpWidget(app(const ContactsPage(serverId: 's'),
              overrides: [backendProvider.overrideWith((ref, id) async => backend())]));
          await t.pumpAndSettle();
          await t.tap(find.byWidgetPredicate((w) => w is PopupMenuButton<String>));
          await t.pumpAndSettle();
          expect(find.text(en.blockedTitle), findsOneWidget); // the menu is open
          expect(find.text(en.webContactCleanup), owner ? findsOneWidget : findsNothing);
        });

        testWidgets('web tools, ${role.name}, $server', (t) async {
          await t.pumpWidget(app(const WebToolsPage(serverId: 's'),
              overrides: [backendProvider.overrideWith((ref, id) async => backend())]));
          await t.pumpAndSettle();
          expect(find.text(en.webArchive), findsOneWidget);
          expect(find.text(en.webContactCleanup), owner && !native ? findsOneWidget : findsNothing);
        });
      }
    }
  });
}
