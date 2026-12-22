// T27-T30 (2026-12-22): a DM to a contact off the radio, the repeater
// screen's buttons, "Keep path", contact cleanup.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mc_app/app_providers.dart';
import 'package:mc_app/core/backend/mesh_backend.dart';
import 'package:mc_app/features/contacts/paths_page.dart';
import 'package:mc_app/features/conversations/messages_page.dart';
import 'package:mc_app/features/sync/outbox.dart';
import 'package:mc_app/l10n/app_localizations_en.dart';

import 'chat_widgets_test.dart' show FakeBackend, app;
import 'support/fake_server.dart' show httpError;

const bobKey = 'b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0';
final en = AppLocalizationsEn();

/// A failed DM to Bob.
class FailedDmBackend extends FakeBackend {
  FailedDmBackend(this.error, {this.onDevice = false, super.myRole, this.pushFails})
      : super(
          conversation: const ConversationSummary(
              id: 'd:$bobKey', kind: ConversationKind.direct, name: 'Bob', unreadCount: 0, attentionCount: 0, muted: false, favorite: false),
        );
  final String error;
  final bool onDevice;
  final Object? pushFails;
  final calls = <String>[];

  @override
  Stream<Contact?> watchContact(String publicKey) =>
      Stream.value(Contact(publicKey: bobKey, name: 'Bob', type: NodeType.chat, onDevice: onDevice));
  @override
  Stream<List<OutgoingMessage>> watchOutgoing(String conversationId) => Stream.value([
        OutgoingMessage(
            clientId: 'x', conversationId: conversationId, text: 'hi', createdAt: 0, state: OutgoingState.failed, error: error),
      ]);
  @override
  Future<void> pushToRadio(String publicKey) async {
    calls.add('push');
    final f = pushFails;
    if (f != null) throw f;
  }

  @override
  Future<void> retryOutgoing(String clientId) async => calls.add('retry $clientId');
}

/// Bob's path; [keep] as the server has it.
class KeepBackend extends FakeBackend {
  KeepBackend({super.myRole, this.keep = false});
  bool keep;
  final writes = <bool>[];
  final _changes = StreamController<void>.broadcast();
  Contact get _bob => Contact(
      publicKey: bobKey, name: 'Bob', type: NodeType.chat, onDevice: true, path: 'a1', hashSize: 1, noAutoFlood: keep);
  @override
  Stream<Contact?> watchContact(String publicKey) async* {
    yield _bob;
    yield* _changes.stream.map((_) => _bob);
  }

  @override
  Future<List<SavedPath>> savedPaths(String publicKey) async => const [];
  @override
  Future<void> setKeepPath(String publicKey, bool on) async {
    writes.add(on);
    keep = on;
    _changes.add(null);
  }
}

void main() {
  group('T29: "Keep path" in the Paths screen', () {
    Future<void> open(WidgetTester t, KeepBackend b) async {
      await t.pumpWidget(app(const PathsPage(serverId: 's', publicKey: bobKey),
          overrides: [backendProvider.overrideWith((ref, id) async => b)]));
      await t.pumpAndSettle();
    }

    testWidgets('an owner switches it on and off', (t) async {
      final b = KeepBackend();
      await open(t, b);
      bool on() => t.widget<SwitchListTile>(find.byKey(const Key('keep-path'))).value;
      expect(on(), isFalse);
      await t.tap(find.byType(Switch));
      await t.pumpAndSettle();
      expect(on(), isTrue);
      await t.tap(find.byType(Switch));
      await t.pumpAndSettle();
      expect(b.writes, [true, false]);
    });

    testWidgets('a viewer sees only the lock', (t) async {
      await open(t, KeepBackend(myRole: DeviceRole.viewer, keep: true));
      expect(find.byKey(const Key('keep-path')), findsNothing);
      expect(find.byIcon(Icons.lock_outline), findsOneWidget);
    });
  });


  group('T27: a DM to a contact that is not on the radio', () {
    Future<FailedDmBackend> open(WidgetTester t, FailedDmBackend b) async {
      await t.pumpWidget(app(const MessagesPage(serverId: 's', conversationId: 'd:$bobKey'),
          overrides: [backendProvider.overrideWith((ref, id) async => b)]));
      await t.pumpAndSettle();
      return b;
    }

    for (final code in ['not_on_device', 'not_found']) {
      testWidgets('$code: says so; put on the radio, then sent again', (t) async {
        final b = await open(t, FailedDmBackend(code));
        expect(find.textContaining(en.outNotOnRadio), findsOneWidget);
        expect(find.textContaining(code), findsNothing);
        await t.tap(find.text('hi'));
        await t.pumpAndSettle();
        await t.tap(find.byKey(const Key('outgoing-push')));
        await t.pumpAndSettle();
        expect(b.calls, ['push', 'retry x']);
      });
    }

    testWidgets('no room on the radio: nothing is sent again', (t) async {
      final b = await open(t, FailedDmBackend('not_on_device', pushFails: const ActionFailed('contacts_full')));
      await t.tap(find.text('hi'));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('outgoing-push')));
      await t.pumpAndSettle();
      expect(b.calls, ['push']);
      expect(find.text(en.errContactsFull), findsOneWidget);
    });

    testWidgets('on the radio again, or a viewer: only "Send again"', (t) async {
      for (final b in [
        FailedDmBackend('not_on_device', onDevice: true),
        FailedDmBackend('not_on_device', myRole: DeviceRole.viewer),
      ]) {
        await t.pumpWidget(const SizedBox());
        await open(t, b);
        await t.tap(find.text('hi'));
        await t.pumpAndSettle();
        expect(find.byKey(const Key('outgoing-push')), findsNothing);
        expect(find.text(en.sendAgain), findsOneWidget);
      }
    });

    test('the other codes in words', () {
      String reason(String conv, String? code) => outgoingReason(
          en,
          OutgoingMessage(clientId: 'x', conversationId: conv, text: '', createdAt: 0, state: OutgoingState.failed, error: code),
          null);
      expect(reason('c:1', 'not_found'), en.outChannelUnknown);
      expect(reason('d:$bobKey', 'not_found'), en.outContactUnknown);
      expect(reason('d:$bobKey', 'recipient_unknown'), en.outNotOnRadio);
      expect(reason('c:1', 'radio_timeout'), en.outRadioTimeout);
      expect(reason('c:1', 'odd_code'), 'odd_code');
    });

    test('409 not_on_device: surely not sent', () {
      expect(classifySendError(httpError(409, {'error': {'code': 'not_on_device', 'message': 'x'}})), SendVerdict.failed);
    });
  });
}
