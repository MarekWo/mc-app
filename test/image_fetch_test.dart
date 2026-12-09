// Stage 4.8a: the preview downloader (type check, size cap, redirects).
// Apart from the widget tests: their binding answers every real HTTP
// request with 400.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mc_app/features/conversations/image_preview.dart';

void main() {
  group('GuardedImageFileService', () {
    late HttpServer server;
    late String base;

    setUp(() async {
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      base = 'http://127.0.0.1:${server.port}';
      server.listen((req) async {
        final r = req.response;
        switch (req.uri.path) {
          case '/ok.png':
            r.headers.contentType = ContentType('image', 'png');
            r.headers.set('cache-control', 'max-age=60');
            r.add(List.filled(100, 1));
          case '/page.jpg':
            r.headers.contentType = ContentType.html;
            r.write('<html></html>');
          case '/big.jpg':
            r.headers.contentType = ContentType('image', 'jpeg');
            r.contentLength = 2000;
            r.add(List.filled(2000, 1));
          case '/chunked.jpg':
            r.headers.contentType = ContentType('image', 'jpeg');
            for (var i = 0; i < 5; i++) {
              r.add(List.filled(400, 1));
              await r.flush();
            }
          case '/redirect.jpg':
            await r.redirect(Uri.parse('$base/ok.png'));
            return;
          default:
            r.statusCode = 404;
        }
        await r.close();
      });
    });

    tearDown(() => server.close(force: true));

    test('an image comes through with its type and cache time', () async {
      final r = await GuardedImageFileService(maxBytes: 1000).get('$base/ok.png');
      expect(r.statusCode, 200);
      expect(r.fileExtension, '.png');
      final bytes = await r.content.fold<int>(0, (n, c) => n + c.length);
      expect(bytes, 100);
      expect(r.validTill.difference(DateTime.now()).inSeconds, inInclusiveRange(55, 60));
    });

    test('redirects are followed', () async {
      final r = await GuardedImageFileService(maxBytes: 1000).get('$base/redirect.jpg');
      expect(r.statusCode, 200);
    });

    test('an HTML page behind an image name is refused', () async {
      expect(GuardedImageFileService(maxBytes: 1000).get('$base/page.jpg'), throwsA(isA<NotAnImageException>()));
    });

    test('a declared size over the cap is refused before download', () async {
      expect(GuardedImageFileService(maxBytes: 1000).get('$base/big.jpg'), throwsA(isA<ImageTooLargeException>()));
    });

    test('a chunked answer is cut at the cap', () async {
      final r = await GuardedImageFileService(maxBytes: 1000).get('$base/chunked.jpg');
      expect(r.content.drain<void>(), throwsA(isA<ImageTooLargeException>()));
    });

    test('a 404 goes to the cache manager as a status (it refuses it)', () async {
      final r = await GuardedImageFileService(maxBytes: 1000).get('$base/missing.jpg');
      expect(r.statusCode, 404);
    });
  });

}
