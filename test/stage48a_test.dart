// Stage 4.8a: previews of image links in chat bubbles.
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mc_app/core/backend/mesh_backend.dart';
import 'package:mc_app/core/storage/config_store.dart';
import 'package:mc_app/features/conversations/chat_bubble.dart';
import 'package:mc_app/features/conversations/image_preview.dart';
import 'package:mc_app/features/conversations/message_text.dart';
import 'package:material_ui/material_ui.dart';

import 'chat_widgets_test.dart' show app, chMsg;

/// Images made once per size (createTestImage cannot run inside a widget
/// test's image load).
final _made = <(int, int), ui.Image>{};

/// An image of a given pixel size, without network or codecs; [fail] gives
/// a load error (as a 404 or an HTML page would).
class FakeImage extends ImageProvider<FakeImage> {
  const FakeImage(this.width, this.height, {this.fail = false});
  final int width;
  final int height;
  final bool fail;

  @override
  Future<FakeImage> obtainKey(ImageConfiguration configuration) => SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(FakeImage key, ImageDecoderCallback decode) => OneFrameImageStreamCompleter(
        fail
            ? Future<ImageInfo>.error(const NotAnImageException('text/html'))
            : SynchronousFuture(ImageInfo(image: _made[(width, height)]!.clone())),
      );

  @override
  bool operator ==(Object other) =>
      other is FakeImage && other.width == width && other.height == height && other.fail == fail;

  @override
  int get hashCode => Object.hash(width, height, fail);
}

void main() {
  setUpAll(() async {
    for (final (w, h) in [(1080, 2400), (1600, 900), (100, 100), (120, 240), (400, 300)]) {
      _made[(w, h)] = await createTestImage(width: w, height: h, cache: false);
    }
  });

  group('isImageUrl (the web UI rule)', () {
    test('known extensions, any case', () {
      for (final u in [
        'https://share.example.org/u/27ZCDB.jpg',
        'https://example.org/a.JPEG',
        'http://example.org/a.png',
        'https://example.org/x/y.gif',
        'https://example.org/z.webp',
      ]) {
        expect(isImageUrl(u), isTrue, reason: u);
      }
    });

    test('a query or fragment after the extension still counts (path)', () {
      expect(isImageUrl('https://example.org/p.jpg?w=800'), isTrue);
      expect(isImageUrl('https://example.org/p.png#x'), isTrue);
    });

    test('as in the web UI, an address that ends in .jpg counts', () {
      expect(isImageUrl('https://example.org/?f=a.jpg'), isTrue);
    });

    test('pages, other files and hosts without an extension do not', () {
      for (final u in [
        'https://ibb.co/gZz6Yg6C',
        'https://example.org/a.jpg.html',
        'https://example.org/a.svg',
        'https://example.org/',
      ]) {
        expect(isImageUrl(u), isFalse, reason: u);
      }
    });
  });

  group('fitPreview keeps the aspect ratio', () {
    test('portrait is bounded by the height', () {
      final s = fitPreview(const Size(1080, 2400), 260, 280);
      expect(s.height, 280);
      expect(s.width / s.height, closeTo(1080 / 2400, 1e-9));
    });

    test('landscape is bounded by the width', () {
      final s = fitPreview(const Size(1600, 900), 260, 280);
      expect(s.width, 260);
      expect(s.width / s.height, closeTo(1600 / 900, 1e-9));
    });

    test('a small image is not scaled up', () {
      expect(fitPreview(const Size(100, 50), 260, 280), const Size(100, 50));
    });
  });

  group('setting', () {
    test('on by default and for configs written before it', () {
      expect(const AppConfig().imagePreviews, isTrue);
      expect(AppConfig.fromJson(const {'version': 1}).imagePreviews, isTrue);
    });

    test('off is kept', () {
      final j = const AppConfig().copyWith(imagePreviews: false).toJson();
      expect(AppConfig.fromJson(j).imagePreviews, isFalse);
    });
  });

  group('bubble', () {
    late List<String> requested;
    late Map<String, FakeImage> images;
    late int bubbleTaps;
    late List<Uri> opened;

    setUp(() {
      requested = [];
      images = {};
      bubbleTaps = 0;
      opened = [];
      ImagePreviewSizes.clear();
      linkOpener = (_, uri) async => opened.add(uri);
      previewImageSource = (url) {
        requested.add(url);
        return images[url] ?? const FakeImage(10, 10, fail: true);
      };
    });

    Future<void> pump(WidgetTester tester, String text, {bool on = true, bool own = false}) async {
      await tester.pumpWidget(app(
        Scaffold(
          body: SingleChildScrollView(
            child: MessageBubble(
              serverId: 's',
              m: chMsg(1, text, own: own),
              kind: ConversationKind.channel,
              onTap: () => bubbleTaps++,
            ),
          ),
        ),
        overrides: [imagePreviewsProvider.overrideWithValue(on)],
      ));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pumpAndSettle();
    }

    Size imageSize(WidgetTester tester) =>
        tester.getSize(find.descendant(of: find.byType(ImagePreview), matching: find.byType(Image)));

    for (final own in [false, true]) {
      testWidgets('portrait keeps its ratio, link stays (own: $own)', (tester) async {
        const url = 'https://example.org/portrait.jpg';
        images[url] = const FakeImage(1080, 2400);
        await pump(tester, 'look $url', own: own);
        final s = imageSize(tester);
        expect(s.height, lessThanOrEqualTo(kPreviewMaxHeight));
        expect(s.width, lessThanOrEqualTo(kPreviewMaxWidth));
        expect(s.width / s.height, closeTo(1080 / 2400, 0.01));
        expect(find.textContaining(url, findRichText: true), findsOneWidget);
      });
    }

    testWidgets('landscape keeps its ratio', (tester) async {
      const url = 'https://example.org/land.png';
      images[url] = const FakeImage(1600, 900);
      await pump(tester, url);
      final s = imageSize(tester);
      expect(s.width, lessThanOrEqualTo(kPreviewMaxWidth));
      expect(s.width / s.height, closeTo(1600 / 900, 0.01));
    });

    testWidgets('an error leaves only the link, and is not asked again', (tester) async {
      const url = 'https://example.org/gone.jpg';
      await pump(tester, url);
      expect(find.byType(Image), findsNothing);
      expect(find.textContaining(url, findRichText: true), findsOneWidget);
      expect(ImagePreviewSizes.failed(url), isTrue);
      requested.clear();
      await pump(tester, '$url again');
      expect(requested, isEmpty);
    });

    testWidgets('setting off: nothing is requested', (tester) async {
      const url = 'https://example.org/p.jpg';
      images[url] = const FakeImage(100, 100);
      await pump(tester, url, on: false);
      expect(requested, isEmpty);
      expect(find.byType(ImagePreview), findsNothing);
    });

    testWidgets('a page link or a quoted image gets no preview', (tester) async {
      await pump(tester, 'https://ibb.co/gZz6Yg6C');
      await pump(tester, '>https://example.org/q.jpg\nnice');
      expect(requested, isEmpty);
    });

    testWidgets('the same image twice is previewed once', (tester) async {
      const url = 'https://example.org/p.jpg';
      images[url] = const FakeImage(100, 100);
      await pump(tester, '$url and $url');
      expect(find.byType(ImagePreview), findsOneWidget);
    });

    testWidgets('a known size is reserved before the image arrives', (tester) async {
      const url = 'https://example.org/p.jpg';
      ImagePreviewSizes.put(url, const Size(120, 240));
      images[url] = const FakeImage(120, 240);
      await tester.pumpWidget(app(
        Scaffold(body: MessageBubble(serverId: 's', m: chMsg(1, url), kind: ConversationKind.channel, onTap: () {})),
        overrides: [imagePreviewsProvider.overrideWithValue(true)],
      ));
      // First frame, nothing decoded yet: the box already has the size.
      expect(imageSize(tester), const Size(120, 240));
    });

    testWidgets('tap opens the viewer, long press the message actions', (tester) async {
      const url = 'https://example.org/p.jpg';
      images[url] = const FakeImage(400, 300);
      await pump(tester, url);
      await tester.longPress(find.byType(ImagePreview));
      expect(bubbleTaps, 1);
      await tester.tap(find.byType(ImagePreview));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pumpAndSettle();
      expect(find.byType(ImageViewerPage), findsOneWidget);
      expect(find.byType(InteractiveViewer), findsOneWidget);
      await tester.tap(find.byTooltip('Open in browser'));
      expect(opened, [Uri.parse(url)]);
      expect(bubbleTaps, 1);
    });

    testWidgets('long press on the text opens the message actions too', (tester) async {
      await pump(tester, 'hello');
      await tester.longPress(find.textContaining('hello', findRichText: true));
      expect(bubbleTaps, 1);
    });
  });
}
