// The rules of mc-webui's app/domain/notify_rules.py, ported. Both sides must
// give these answers.
import 'package:flutter_test/flutter_test.dart';
import 'package:mc_app/core/backend/mesh_backend.dart';
import 'package:mc_app/features/notifications/notify_rules.dart';

void main() {
  const mention = NotifyRule(NotifyRuleType.mention);
  NotifyRule text(String v) => NotifyRule(NotifyRuleType.text, v);
  NotifyRule sender(String v) => NotifyRule(NotifyRuleType.sender, v);
  bool ok(List<NotifyRule> rules, {String from = 'Ola', String body = 'hej', String own = 'Marek', bool all = false, bool unknown = false}) =>
      profileMatches(NotifyProfile(id: 'p', name: 'p', rules: rules, matchAll: all, hasUnknownRules: unknown),
          sender: from, text: body, ownName: own);

  test('letters: case and accents do not matter', () {
    expect(normalizeForRules('ZAŻÓŁĆ Gęślą Straße'), 'zazolc gesla strasse');
    expect(ok([text('Krakow')], body: 'jadę do KRAKÓWA'), isTrue);
    expect(ok([text('łódź')], body: 'Lodz'), isTrue);
  });

  test('each rule looks at its own part', () {
    expect(ok([mention], body: 'cześć @[marek]!'), isTrue);
    expect(ok([mention], body: 'cześć'), isFalse);
    expect(ok([mention], from: 'Marek', body: 'cześć'), isFalse);
    expect(ok([mention], own: '', body: 'cześć'), isFalse);
    expect(ok([text('ola')], body: 'cześć'), isFalse);
    expect(ok([sender('OL')]), isTrue);
    expect(ok([sender('hej')]), isFalse);
    expect(ok([text('')]), isFalse);
  });

  test('any, all, and nothing to go by', () {
    expect(ok([mention, sender('ola')]), isTrue);
    expect(ok([mention, sender('ola')], all: true), isFalse);
    expect(ok([text('hej'), sender('ola')], all: true), isTrue);
    expect(ok([]), isFalse);
    expect(ok([], all: true), isFalse);
    expect(ok([text('hej')], unknown: true), isTrue);
    expect(ok([text('hej')], unknown: true, all: true), isFalse);
  });
}
