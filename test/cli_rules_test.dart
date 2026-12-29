// The rules of a repeater's console: the cases of tests/test_repeater_cli_replies.py
// and tests/test_api_v1_repeaters.py in mc-webui.
import 'package:flutter_test/flutter_test.dart';
import 'package:mc_app/core/backend/cli_rules.dart';
import 'package:mc_app/core/backend/mesh_backend.dart';
import 'package:mc_app/features/radio/repeater_settings.dart' show settingSpecs;

void main() {
  test('the settings are those of the screen', () {
    expect({...repeaterSettingFields, 'password'}, settingSpecs.keys.toSet());
  });

  test('what a line writes, and what cannot be written', () {
    expect(settingLine('tx', '5'), 'set tx 5');
    expect(settingLine('password', 'n3w'), 'password n3w');
    expect(settingLine('name', 'Nancy'), 'set name Nancy');
    expect(settingLine('owner.info', 'info'), 'set owner.info info');
    expect(settingLine('owner.info', ''), 'set owner.info ');
    expect(settingLine('loop.detect', 'minimal'), 'set loop.detect minimal');
    expect(settingLine('owner.info', 'x' * 119), isNotNull);
    expect([settingLine('flood.max', '255'), settingLine('tx', '-9')], ['set flood.max 255', 'set tx -9']);
    for (final (f, v) in [
      ('tx', ''), ('tx', 'nan'), ('lat', 'NaN'), ('lon', '-inf'), ('radio', '869.5,nan,8,8'), ('name', 'a\nb'), //
      ('name', 'ż' * 16), ('password', 'x' * 16), ('password', ' x'), ('guest.password', 'x '), ('prv.key', '00'),
      ('owner.info', 'x' * 120), ('flood.max', '256'), ('flood.max.advert', '-200'), ('path.hash.mode', '256'), ('tx', '300'),
      ('agc.reset.interval', '1200'),
    ]) {
      expect(settingLine(f, v), isNull, reason: '$f $v');
    }
  });

  test('what `get` answers', () {
    expect(settingRead('> 869.525,250.00,11,5'), {'status': 'value', 'value': '869.525,250.00,11,5'});
    expect(settingRead('> '), {'status': 'value', 'value': ''});
    for (final r in ['??: cad', 'unknown config: cad on', 'Error: unsupported', 'Error: unsupported by this board', '  ??: x ', 'ERROR: UNSUPPORTED']) {
      expect(settingRead(r)['status'], 'unsupported', reason: r);
    }
    for (final r in ['OK', 'Error, max 64', 'what?', '']) {
      expect(settingRead(r), {'status': 'failed', 'error': 'unexpected_reply'}, reason: r);
    }
  });

  test('what `set` answers', () {
    String of(String field, String value, String reply) {
      final m = settingWritten(field, value, reply);
      return '${m['error'] ?? m['status']}';
    }

    expect(of('tx', '5', 'OK'), 'applied');
    expect(of('repeat', 'on', 'OK - repeat is now ON'), 'applied');
    expect(of('cad', '1', 'OK - reboot to apply'), 'reboot_required');
    expect(of('radio.rxgain', 'on', 'Error: unsupported'), 'unsupported');
    expect(settingWritten('lat', 'x', 'Error, min is -90'), {'status': 'failed', 'error': 'refused', 'message': 'Error, min is -90'});
    expect(settingWritten('guest.password', 'x', 'Error, x'), {'status': 'failed', 'error': 'refused'});
    expect(of('tx', '5', ''), 'empty_reply');
    // A late one to another line.
    expect(of('tx', '5', '> 22'), 'unexpected_reply');
    expect(of('tx', '5', 'password now: x'), 'unexpected_reply');
    expect(of('password', 'n3w', 'password now: n3w'), 'applied');
    for (final r in ['OK', 'password now: other']) {
      expect(of('password', 'n3w', r), 'unexpected_reply');
    }
    expect(of('password', 'n3w', ''), 'empty_reply');
  });

  test('actions and neighbours', () {
    expect([for (final a in RepeaterAction.values) actionLine(a, 1000)],
        ['advert.zerohop', 'advert', 'time 1000', 'discover.neighbors', 'reboot', 'poweroff']);
    expect(neighbourRemoveLine('ab12'), 'neighbor.remove ab12');
    expect(neighbourRemoveLine(''), 'neighbor.remove ');
    expect([for (final p in ['abc', 'xy', 'ab' * 33, 'ab ']) neighbourRemoveLine(p)], everyElement(isNull));
    expect(nodeNameConfirmed(' hilltop ', 'Hilltop'), isTrue);
    expect([nodeNameConfirmed('', ''), nodeNameConfirmed(null, null), nodeNameConfirmed('Lake', 'Hill')], everyElement(isFalse));
  });

  test('a typed name: letters and digits count, nothing else (B11)', () {
    for (final (typed, name) in [
      ('hill', 'Hill'), ('PL-KRA Wieclawice', 'pl kra wieclawice'), ('bukq', 'BukQ⁸'), ('dgl01głogów', 'DGL-01 Głogów ☀️'),
      ('5', '⁵⁵5⁵⁵⁶⅚⅝'), ('ab', '𝕏 ab'),
    ]) {
      expect(nameTyped(typed, name), isTrue, reason: name);
    }
    for (final (typed, name) in [('', 'Hill'), ('hil', 'Hill'), ('hill 2', 'Hill'), ('', '☀️'), ('x', '☀️')]) {
      expect(nameTyped(typed, name), isFalse, reason: name);
    }
    expect([for (final n in ['☀️🌳', '', '⁵⅚', ' - ']) nameCanBeTyped(n)], everyElement(isFalse));
    expect([for (final c in ['poweroff', 'erase', 'set radio 1', 'set freq 1', 'reboot', 'ver']) cliByButton(c)], everyElement(isNull));
  });

  test('only known answers count as applied', () {
    for (final (r, o) in [
      ('OK - Advert sent', 'applied'), ('(ERR: clock cannot go backwards)', 'refused'), ('Err - not found', 'refused'), //
      ('Unknown command', 'unsupported'), ('??: x', 'unsupported'), ('1.18', 'failed'), ('', 'failed'),
      ('password now: x', 'failed'), ('home is now pl', 'failed'),
    ]) {
      expect(replyOutcome(r), o, reason: r);
    }
    for (final (a, r, o) in [
      (RegionEdit.setHome, ' home is now pl', 'applied'), (RegionEdit.setHome, 'OK', 'failed'), //
      (RegionEdit.setHome, 'Err - unknown region', 'refused'), (RegionEdit.setHome, ' home is now pl-north', 'failed'),
      (RegionEdit.setHome, ' home is now #pl', 'applied'),
      (RegionEdit.setDefault, ' default scope is now pl', 'applied'),
      (RegionEdit.setDefault, ' default scope is now <null>', 'failed'),
      (RegionEdit.clearDefault, ' default scope is now <null>', 'applied'),
      (RegionEdit.clearDefault, ' default scope is now pl', 'failed'),
      (RegionEdit.add, 'OK - (flood allowed)', 'applied'),
    ]) {
      expect(regionOutcome(a, 'pl', r), o, reason: '$a $r');
    }
  });

  group('the tree of regions', () {
    List<(String, int, String?, bool)> of(String raw) =>
        [for (final e in parseRegionTree(raw).entries) (e.name, e.depth, e.parent, e.floodAllowed)];

    test('levels, flood and the home region', () {
      expect(of('* F\n pl F\n  kra^ F\n  waw\n de\n'),
          [('*', 0, null, true), ('pl', 1, '*', true), ('kra', 2, 'pl', true), ('waw', 2, 'pl', false), ('de', 1, '*', false)]);
      final live = parseRegionTree('*^ F\n pl F\n').entries;
      expect([for (final e in live) (e.isHome, e.isRoot)], [(true, true), (false, false)]);
      expect(of('* F\n F F\n G\n').sublist(1), [('F', 1, '*', true), ('G', 1, '*', false)]);
      expect(of('* F\n #pl F\n')[1].$1, 'pl');
      expect([of(''), of('\n\n')], [isEmpty, isEmpty]);
      expect(of('* F\n\n pl F\n'), hasLength(2));
    });

    test('one that was cut', () {
      final raw = '* F\n${[for (var i = 10; i < 24; i++) ' region$i F\n'].join()}';
      // By the node, by an older radio, and by one over BLE.
      for (final n in [159, 156, 157]) {
        expect(parseRegionTree(raw.substring(0, n)).truncated, isTrue, reason: '$n');
      }
      expect(parseRegionTree('* F\n pl F\n kra').truncated, isTrue);
      // Cut or whole: there is no telling.
      expect(parseRegionTree('* F\n ${'a' * 153}\n').truncated, isTrue);
      expect(parseRegionTree('*^ F\n pl F\n').truncated, isFalse);
    });

    test('the default', () {
      expect(parseDefaultScope(' default scope is #pl'), (known: true, name: 'pl'));
      expect(parseDefaultScope(' default scope is <null>'), (known: true, name: null));
      expect(parseDefaultScope('OK'), (known: false, name: null));
    });
  });

  test('the lines that change regions', () {
    for (final (a, n, p, line) in [
      (RegionEdit.add, 'pl', '', 'region put pl'), (RegionEdit.add, 'kra', 'pl', 'region put kra pl'), //
      (RegionEdit.add, 'pl', '*', 'region put pl'), (RegionEdit.remove, 'pl', '', 'region remove pl'),
      (RegionEdit.allowFlood, 'pl', '', 'region allowf pl'), (RegionEdit.denyFlood, 'pl', '', 'region denyf pl'),
      (RegionEdit.setHome, 'pl', '', 'region home pl'), (RegionEdit.setDefault, 'pl', '', 'region default pl'),
      (RegionEdit.clearDefault, '', '', 'region default <null>'), (RegionEdit.save, '', '', 'region save'),
      (RegionEdit.allowFlood, '*', '', 'region allowf *'),
      (RegionEdit.add, 'pl;reboot', '', null), (RegionEdit.add, 'ab cd', '', null), (RegionEdit.add, 'a\nb', '', null),
      (RegionEdit.add, 'pl', 'a b', null), (RegionEdit.add, 'a' * 31, '', null), (RegionEdit.add, '', '', null),
      (RegionEdit.add, '*', '', null), (RegionEdit.remove, '*', '', null), (RegionEdit.setDefault, '*', '', null),
      (RegionEdit.move, '*', 'pl', null),
    ]) {
      expect(regionLine(a, n, p), line, reason: '$a "$n" "$p"');
    }
  });
}
