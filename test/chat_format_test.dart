import 'package:flutter_test/flutter_test.dart';
import 'package:mc_app/core/backend/mesh_backend.dart';
import 'package:mc_app/features/conversations/chat_format.dart';

String describe(List<ChatPart> parts) => parts
    .map((p) => (p.quoted ? 'q:' : '') +
        switch (p) {
          PlainPart(:final text) => 'T($text)',
          MentionPart(:final name) => 'M($name)',
          ChannelLinkPart(:final name) => 'C($name)',
          UrlPart(:final url) => 'U($url)',
          EmailPart(:final address) => 'E($address)',
          SharePart(:final share) => switch (share) {
              ContactShare(:final name) => 'SC($name)',
              ChannelShare(:final name) => 'SH($name)',
              LocationShare(:final coords) => 'SL($coords)',
            },
        })
    .join(' ');

ChatMessage msg({bool own = false, int? hops, double? snr, int? hashSize, int ts = 100}) => ChatMessage(
      id: 'cm:1',
      conversationId: 'c:x',
      text: 't',
      ts: ts,
      own: own,
      hops: hops,
      snr: snr,
      hashSize: hashSize,
    );

void main() {
  group('parseMessage (processMessageContent)', () {
    test('mentions become pills, text around stays', () {
      expect(describe(parseMessage('@[Ala Ma] hi @[Bob]!')), 'M(Ala Ma) T( hi ) M(Bob) T(!)');
    });

    test('a quote line after a mention, the answer below', () {
      expect(describe(parseMessage('@[Ala] >how are you\nfine')), 'M(Ala) T( ) q:T(how are you) T(\nfine)');
    });

    test('quotes only at a line start or after a mention, not mid sentence', () {
      expect(describe(parseMessage('5 > 3')), 'T(5 > 3)');
      expect(describe(parseMessage('>a\n>b')), 'q:T(a) T(\n) q:T(b)');
      expect(describe(parseMessage('> ')), 'T(> )');
    });

    test('legacy guillemet quotes', () {
      expect(describe(parseMessage('»old text« reply')), 'q:T(old text) T(\nreply)');
    });

    test('channel links in channels only, at least two characters', () {
      expect(describe(parseMessage('join #test-1 or #a')), 'T(join ) C(test-1) T( or #a)');
      expect(describe(parseMessage('join #test', channelLinks: false)), 'T(join #test)');
      expect(describe(parseMessage('x#test')), 'T(x#test)');
    });

    test('links, also inside quotes; not inside mentions', () {
      expect(describe(parseMessage('see https://a.pl/x?y=1, ok')), 'T(see ) U(https://a.pl/x?y=1,) T( ok)');
      expect(describe(parseMessage('>https://a.pl')), 'q:U(https://a.pl)');
      expect(describe(parseMessage('@[http://x]')), 'M(http://x)');
      expect(describe(parseMessage('ftp://a.pl')), 'T(ftp://a.pl)');
    });

    test('e-mail addresses (the app adds them)', () {
      expect(describe(parseMessage('mail jan.k@ex-ample.pl now')), 'T(mail ) E(jan.k@ex-ample.pl) T( now)');
      expect(describe(parseMessage('@[Jan] x')), 'M(Jan) T( x)');
    });

    test('share tokens: compact contact, contact and channel links, positions', () {
      final key = 'ab' * 32;
      expect(describe(parseMessage('<$key:2:Rep #1> hi')), 'SC(Rep #1) T( hi)');
      expect(describe(parseMessage('meshcore://contact/add?name=Ala&public_key=$key&type=1')), 'SC(Ala)');
      expect(describe(parseMessage('meshcore://channel/add?name=%23test')), 'SH(#test)');
      // A private channel needs its secret.
      expect(describe(parseMessage('meshcore://channel/add?name=priv')), 'T(meshcore://channel/add?name=priv)');
      expect(describe(parseMessage('I am at 52.229700, 21.012200 now')), 'T(I am at ) SL(52.229700,21.012200) T( now)');
    });

    test('positions: not short numbers, not 0,0, not inside a link', () {
      expect(describe(parseMessage('version 2,10 and 1.5,2.5')), 'T(version 2,10 and 1.5,2.5)');
      expect(describe(parseMessage('0.000,0.000')), 'T(0.000,0.000)');
      expect(describe(parseMessage('https://maps.x/?q=52.2297,21.0122')), 'U(https://maps.x/?q=52.2297,21.0122)');
      expect(describe(parseMessage('95.123,10.123')), 'T(95.123,10.123)');
    });

    test('a share token is not torn apart by the later passes', () {
      final key = 'cd' * 32;
      expect(describe(parseMessage('>quote <$key:1:@[x] #chan>')), 'q:T(quote ) q:SC(@[x] #chan)');
    });

    test('review: legacy quote then > is not a second quote (web: <br>)', () {
      expect(describe(parseMessage('»old« >new')), 'q:T(old) T(\n>new)');
    });

    test('review: #channel after quotes or brackets (web: escaped HTML)', () {
      expect(describe(parseMessage('"#test"')), 'T(") C(test) T(")');
    });

    test('review: no share token or line break inside a mention', () {
      final key = 'ab' * 32;
      expect(describe(parseMessage('@[x <$key:1:N> y]')), 'T(@[x ) SC(N) T( y])');
      expect(describe(parseMessage('>x @[a\nb] t\nnext')), 'q:T(x @[a) T(\nb] t\nnext)');
    });

    test('private-use characters in the text are not read as structure', () {
      expect(describe(parseMessage('a\uE010b\uE011')), 'T(a\uFFFDb\uFFFD)');
    });
  });

  test('emoji-only messages (mentions aside)', () {
    expect(isEmojiOnly('👍'), isTrue);
    expect(isEmojiOnly('@[Ala] 🎉🎉'), isTrue);
    expect(isEmojiOnly('ok 👍'), isFalse);
    expect(isEmojiOnly('@[Ala]'), isFalse);
    // The web UI enlarges these (digits are emoji components); the app not.
    expect(isEmojiOnly('123'), isFalse);
    expect(isEmojiOnly('73'), isFalse);
  });

  group('reply and quote', () {
    test('reply prefix and quote block', () {
      expect(replyPrefix('Ala'), '@[Ala] ');
      expect(quoteBlock('Ala', 'one\ntwo'), '@[Ala] >one\n>two\n');
    });

    test('truncate by UTF-8 bytes, never inside a character', () {
      expect(truncateToBytes('abc', 20), 'abc');
      expect(truncateToBytes('zażółć gęślą jaźń', 10), 'zażółć');
      expect(truncateToBytes('😀😀', 5), '😀');
    });

    test('insert at the cursor', () {
      expect(insertAt('hello', 5, 5, ' x'), ('hello x', 7));
      expect(insertAt('', 0, 0, '@[A] '), ('@[A] ', 5));
      expect(insertAt('abcd', 1, 3, 'X'), ('aXd', 2));
      expect(insertAt('ab', -1, -1, 'X'), ('abX', 3));
    });
  });

  group('mention autocomplete', () {
    test('the query before the cursor', () {
      expect(mentionQueryAt('hi @Al', 6), (start: 3, query: 'Al'));
      expect(mentionQueryAt('hi @', 4), (start: 3, query: ''));
      expect(mentionQueryAt('hi @Al x', 8), isNull);
      expect(mentionQueryAt('no at', 5), isNull);
      expect(mentionQueryAt('@[Ala] ok', 9), isNull);
      expect(mentionQueryAt('@[Al', 4), (start: 0, query: 'Al'));
    });

    test('apply replaces the query with the mention', () {
      expect(applyMention('hi @Al and', 3, 6, 'Ala Ma'), ('hi @[Ala Ma]  and', 13));
    });

    test('candidates: recent senders first, anywhere in the name, ten at most', () {
      expect(mentionCandidates('a', ['Bart', 'Ala'], ['Ala', 'Adam', 'Zed']), ['Bart', 'Ala', 'Adam']);
      expect(mentionCandidates('', [], [for (var i = 0; i < 20; i++) 'n$i']).length, 10);
      expect(mentionCandidates('x', [], ['bad]x']), isEmpty);
    });
  });

  test('avatar colour matches the web UI (vectors from node)', () {
    const vectors = {
      'Marek': 76,
      'MarWoj Tester': 299,
      'Łódź Ślężna 🚀': 339,
      '🐻 Bear': 50,
      'a': 97,
      'SP7XYZ-mobile': 256,
      'Zażółć gęślą jaźń': 268,
      'A very long node name with many words 1234567890': 201,
      'ÿ': 255,
      '😀😀': 38,
    };
    vectors.forEach((name, hue) => expect(avatarHue(name), hue, reason: name));
  });

  test('initials and emoji avatars', () {
    expect(initials('MarWoj Tester'), 'MT');
    expect(initials('sp7-xyz'), 'SX');
    expect(initials('ala'), 'A');
    expect(initials('🚀'), '?');
    expect(firstEmoji('🐻 Bear'), '🐻');
    expect(firstEmoji('Bear'), isNull);
  });

  group('routes and echoes', () {
    test('segments and the short route', () {
      expect(routeSegments('a1b2c3', 1), ['A1', 'B2', 'C3']);
      expect(routeSegments('a1b2c3d4', 2), ['A1B2', 'C3D4']);
      expect(routeSegments('xyz', 1), isEmpty);
      expect(shortRoute('a1b2c3d4e5', 1), 'A1\u2192\u2026\u2192E5');
      expect(shortRoute('a1b2c3d4', 1), 'A1\u2192\u2026\u2192D4');
      expect(shortRoute('a1b2c3', 1), 'A1\u2192B2\u2192C3');
      expect(shortRoute('a1b2', 1), 'A1\u2192B2');
    });

    test('the delivered copy matches hops and SNR within 0.26 dB', () {
      final m = msg(hops: 2, snr: 5.0, hashSize: 1);
      final v = echoViews(m, const [
        EchoInfo(path: 'a1', snr: 5.0, hashSize: 1),
        EchoInfo(path: 'a1b2', snr: 9.0, hashSize: 1),
        EchoInfo(path: 'c3d4', snr: 5.25, hashSize: 1),
        EchoInfo(path: 'e5f6', snr: 5.0, hashSize: 1),
        EchoInfo(path: '', snr: 1),
        EchoInfo(path: null),
      ]);
      expect(v.map((e) => e.delivered).toList(), [false, false, true, false, false, false]);
      expect(v[4].direct, isTrue);
      expect(v[5].damaged, isTrue);
      expect(v[5].direct, isFalse);
    });

    test('own messages have no delivered copy', () {
      final v = echoViews(msg(own: true, hops: 1), const [EchoInfo(path: 'a1', hashSize: 1)]);
      expect(v.single.delivered, isFalse);
    });

    test('repeaters of an own message: distinct first hops', () {
      expect(
        echoRepeaters(const [
          EchoInfo(path: 'a1b2', hashSize: 1),
          EchoInfo(path: 'a1c3', hashSize: 1),
          EchoInfo(path: 'd4', hashSize: 1),
          EchoInfo(path: ''),
          EchoInfo(path: null),
        ], null),
        ['A1', 'D4'],
      );
      expect(echoRepeaters(const [EchoInfo(path: 'a1b2c3d4', hashSize: 2)], 1), ['A1B2']);
    });
  });

  test('time: today the clock, yesterday a word, older a date', () {
    final now = DateTime(2026, 12, 7, 10, 0);
    String fmt(DateTime t) => messageTime(t.millisecondsSinceEpoch ~/ 1000,
        now: now,
        yesterday: 'Yesterday',
        clock: (d) => '${d.hour}:${d.minute.toString().padLeft(2, '0')}',
        date: (d) => '${d.day}.${d.month}');
    expect(fmt(DateTime(2026, 12, 7, 0, 5)), '0:05');
    expect(fmt(DateTime(2026, 12, 6, 23, 59)), 'Yesterday 23:59');
    expect(fmt(DateTime(2026, 12, 5, 8, 1)), '5.12 8:01');
    // Across a month boundary.
    expect(
        messageTime(DateTime(2026, 11, 30, 12).millisecondsSinceEpoch ~/ 1000,
            now: DateTime(2026, 12, 1, 9),
            yesterday: 'Y',
            clock: (d) => 'c',
            date: (d) => 'd'),
        'Y c');
  });

  test('unread divider: first unread message from someone else', () {
    final list = [msg(ts: 10), msg(ts: 20, own: true), msg(ts: 30), msg(ts: 40)];
    expect(unreadDividerIndex(list, 15), 2);
    expect(unreadDividerIndex(list, 0), isNull);
    expect(unreadDividerIndex(list, 40), isNull);
  });

  test('distance and bearing', () {
    final (d, b) = distanceAndBearing(52.0, 21.0, 52.1, 21.0);
    expect(formatDistance(d), '11 km');
    expect(b, 'N');
    expect(formatDistance(850.4), '850 m');
    expect(formatDistance(3240), '3.2 km');
  });
}
