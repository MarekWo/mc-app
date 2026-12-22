// T31-T32 (2026-12-22): contact cleanup only for an owner; a direct chat says
// before typing that the contact is not on the radio.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mc_app/app.dart';
import 'package:mc_app/app_providers.dart';
import 'package:mc_app/core/backend/mesh_backend.dart';
import 'package:mc_app/features/contacts/contacts_page.dart';
import 'package:mc_app/features/conversations/messages_page.dart';
import 'package:mc_app/features/webui/web_tools_page.dart';
import 'package:mc_app/l10n/app_localizations.dart';
import 'package:mc_app/l10n/app_localizations_en.dart';

import 'chat_widgets_test.dart' show FakeBackend, app;
import 'feedback_t27_t30_test.dart' show CleanupBackend, bobKey;

final en = AppLocalizationsEn();

/// A chat whose contact changes as the database would tell it.
class OffRadioBackend extends FakeBackend {
  OffRadioBackend({this.id = 'd:$bobKey', ConversationKind kind = ConversationKind.direct, super.myRole, this.initial})
      : super(
          conversation: ConversationSummary(
              id: id, kind: kind, name: 'Bob', unreadCount: 0, attentionCount: 0, muted: false, favorite: false),
        );
  final String id;
  final Contact? initial;
  final changes = StreamController<Contact?>.broadcast();
  final calls = <String>[];
  Completer<void> pushed = Completer();

  @override
  Stream<Contact?> watchContact(String publicKey) async* {
    yield initial;
    yield* changes.stream;
  }

  @override
  Future<void> pushToRadio(String publicKey) async {
    calls.add('push $publicKey');
    await pushed.future;
    changes.add(bob(onDevice: true));
  }

  @override
  Future<List<RoomInfo>> rooms() async => [RoomInfo(publicKey: bobKey, name: 'Bob', conversationId: id, canPost: false)];
  @override
  Future<void> send(String conversationId, String text) async => calls.add('send $text');
}

Contact bob({bool onDevice = false, NodeType type = NodeType.chat}) =>
    Contact(publicKey: bobKey, name: 'Bob', type: type, onDevice: onDevice);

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

  group('T32: a direct chat to a contact off the radio', () {
    final hint = find.byKey(const Key('off-radio-hint'));
    final push = find.byKey(const Key('off-radio-push'));

    Future<OffRadioBackend> open(WidgetTester t, OffRadioBackend b) async {
      await t.pumpWidget(const SizedBox());
      await t.pumpWidget(app(MessagesPage(serverId: 's', conversationId: b.id),
          overrides: [backendProvider.overrideWith((ref, id) async => b)]));
      await t.pumpAndSettle();
      return b;
    }

    testWidgets('shown to an owner; typing and sending still work', (t) async {
      final b = await open(t, OffRadioBackend(initial: bob()));
      expect(find.text(en.dmNotOnRadioHint), findsOneWidget);
      expect(find.descendant(of: hint, matching: find.text(en.pushToRadio)), findsOneWidget);
      // One hint at a time.
      expect(find.text(en.dmMutualHint), findsNothing);
      await t.enterText(find.byType(TextField), 'hi');
      await t.pump();
      await t.tap(find.byIcon(Icons.send));
      await t.pumpAndSettle();
      expect(b.calls, ['send hi']);
    });

    testWidgets('hidden: on the radio, unknown or loading contact, channel, viewer', (t) async {
      for (final (why, b) in [
        ('on the radio', OffRadioBackend(initial: bob(onDevice: true))),
        ('unknown', OffRadioBackend()),
        ('channel', OffRadioBackend(id: 'c:1', kind: ConversationKind.channel, initial: bob())),
        ('viewer', OffRadioBackend(initial: bob(), myRole: DeviceRole.viewer)),
      ]) {
        await open(t, b);
        expect(find.byType(TextField), findsOneWidget, reason: why);
        expect(hint, findsNothing, reason: why);
      }
    });

    testWidgets('no flash while a contact on the radio loads', (t) async {
      final b = OffRadioBackend(initial: bob(onDevice: true));
      await t.pumpWidget(app(MessagesPage(serverId: 's', conversationId: b.id),
          overrides: [backendProvider.overrideWith((ref, id) async => b)]));
      for (var i = 0; i < 10; i++) {
        expect(hint, findsNothing);
        await t.pump(const Duration(milliseconds: 10));
      }
      await t.pumpAndSettle();
    });

    testWidgets('push: progress, one tap counts, nothing is sent, the hint goes', (t) async {
      final b = await open(t, OffRadioBackend(initial: bob()));
      await t.tap(push);
      await t.tap(push);
      await t.pump();
      expect(find.descendant(of: hint, matching: find.byType(CircularProgressIndicator)), findsOneWidget);
      await t.tap(push);
      await t.pump();
      expect(b.calls, ['push $bobKey']);
      b.pushed.complete();
      await t.pumpAndSettle();
      expect(hint, findsNothing);
      expect(find.text(en.pushedToRadio), findsOneWidget);
      expect(b.calls, ['push $bobKey']);
    });

    testWidgets('push fails: the reason in words, and it can be tried again', (t) async {
      for (final (code, text) in [('contacts_full', en.errContactsFull), ('radio_timeout', en.errRadioTimeout)]) {
        final b = await open(t, OffRadioBackend(initial: bob()));
        await t.tap(push);
        await t.pump();
        b.pushed.completeError(ActionFailed(code));
        await t.pumpAndSettle();
        expect(find.text(text), findsOneWidget);
        expect(hint, findsOneWidget);
        expect(t.widget<TextButton>(push).onPressed, isNotNull);
      }
    });

    testWidgets('put on the radio elsewhere: the hint goes with the sync, and comes back', (t) async {
      final b = await open(t, OffRadioBackend(initial: bob()));
      expect(hint, findsOneWidget);
      b.changes.add(bob(onDevice: true));
      await t.pumpAndSettle();
      expect(hint, findsNothing);
      b.changes.add(bob());
      await t.pumpAndSettle();
      expect(hint, findsOneWidget);
      expect(b.calls, isEmpty);
    });

    testWidgets('a room: the same hint first, the login once it is on the radio', (t) async {
      final b = await open(t, OffRadioBackend(kind: ConversationKind.room, initial: bob(type: NodeType.room)));
      expect(hint, findsOneWidget);
      expect(find.text(en.roomLoginToPost), findsNothing);
      b.changes.add(bob(type: NodeType.room, onDevice: true));
      await t.pumpAndSettle();
      expect(hint, findsNothing);
      expect(find.text(en.roomLoginToPost), findsOneWidget);
    });

    testWidgets('a narrow phone, Polish, larger text: nothing overflows', (t) async {
      t.view
        ..physicalSize = const Size(320, 640)
        ..devicePixelRatio = 1;
      addTearDown(t.view.reset);
      final b = OffRadioBackend(initial: bob());
      await t.pumpWidget(ProviderScope(
        overrides: [backendProvider.overrideWith((ref, id) async => b)],
        child: MaterialApp(
          locale: const Locale('pl'),
          localizationsDelegates: McApp.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (c, child) =>
              MediaQuery(data: MediaQuery.of(c).copyWith(textScaler: const TextScaler.linear(1.3)), child: child!),
          home: MessagesPage(serverId: 's', conversationId: b.id),
        ),
      ));
      await t.pumpAndSettle();
      expect(find.text('Tego kontaktu nie ma w radiu, więc wiadomości nie wyjdą.'), findsOneWidget);
      expect(find.text('Wgraj do radia'), findsOneWidget);
    });
  });
}
