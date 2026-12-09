// Previews of images linked in messages (stage 4.8a), as the web UI shows
// them: a thumbnail under the text, the link itself stays in the text.
//
// The image is fetched straight from its host, so the host sees the phone's
// IP address: previews have a switch in Settings (on by default, like the
// web UI). With it off nothing is requested.
//
// Fetching: cached_network_image + flutter_cache_manager (MIT, Baseflow) for
// the disk and memory cache; the download itself goes through
// [GuardedImageFileService] (dio, no server credentials): only image/*
// answers, at most [kImagePreviewMaxBytes], a few redirects.
import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app_providers.dart';
import '../../l10n/app_localizations.dart';
import 'message_text.dart' show linkOpener;

/// Extensions the web UI treats as images (mc-webui v3,
/// app/static/js/message-utils.js isImageUrl).
const kImageExtensions = ['.jpg', '.jpeg', '.png', '.gif', '.webp'];

/// Bigger files are not downloaded (the link stays).
const kImagePreviewMaxBytes = 5 * 1024 * 1024;

/// Thumbnail bounds inside a bubble (logical pixels). The image keeps its
/// aspect ratio inside them; nothing is cropped or stretched.
const kPreviewMaxWidth = 260.0;
const kPreviewMaxHeight = 280.0;

/// Whether [url] points to an image: the web UI's rule (the address ends in
/// one of [kImageExtensions], any case), applied to the path so that a query
/// or fragment (`photo.jpg?w=800`) does not hide it. No host list.
bool isImageUrl(String url) {
  final lower = url.toLowerCase();
  if (kImageExtensions.any(lower.endsWith)) return true;
  final uri = Uri.tryParse(url);
  if (uri == null || !(uri.scheme == 'http' || uri.scheme == 'https') || uri.host.isEmpty) return false;
  final path = uri.path.toLowerCase();
  return kImageExtensions.any(path.endsWith);
}

/// Image previews are wanted (Settings). False until the config is read:
/// nothing is fetched before the user's choice is known.
final imagePreviewsProvider = Provider<bool>(
  (ref) => ref.watch(configProvider).value?.imagePreviews ?? false,
);

/// The image behind [url] (tests replace it). The thumbnail is decoded at
/// display size from this provider (see [ImagePreview]).
ImageProvider Function(String url) previewImageSource =
    (url) => CachedNetworkImageProvider(url, cacheManager: ImagePreviewCache.instance);

/// Empties the preview cache (turning previews off; tests replace it).
Future<void> Function() clearImagePreviewCache = () async {
  try {
    await ImagePreviewCache.instance.emptyCache();
  } catch (_) {}
  PaintingBinding.instance.imageCache.clear();
  ImagePreviewSizes.clear();
};

/// Disk cache of previews: a few weeks, a bounded number of files.
class ImagePreviewCache {
  static const key = 'imagePreviews';
  static final CacheManager instance = CacheManager(Config(
    key,
    stalePeriod: const Duration(days: 14),
    maxNrOfCacheObjects: 80,
    fileService: GuardedImageFileService(),
  ));
}

class ImageTooLargeException implements Exception {
  const ImageTooLargeException();
  @override
  String toString() => 'image larger than $kImagePreviewMaxBytes bytes';
}

class NotAnImageException implements Exception {
  const NotAnImageException(this.contentType);
  final String? contentType;
  @override
  String toString() => 'not an image: $contentType';
}

/// Downloads for the preview cache: a bare dio (no token, no proxy login, no
/// cookies), Content-Type image/*, size capped while streaming.
class GuardedImageFileService extends FileService {
  GuardedImageFileService({Dio? dio, this.maxBytes = kImagePreviewMaxBytes})
      : _dio = dio ??
            Dio(BaseOptions(
              connectTimeout: const Duration(seconds: 15),
              receiveTimeout: const Duration(seconds: 30),
              followRedirects: true,
              maxRedirects: 5,
              responseType: ResponseType.stream,
              // The cache manager checks the status itself (200 / 304).
              validateStatus: (s) => s != null,
              headers: {'Accept': 'image/*', 'User-Agent': 'mc-app'},
            )) {
    concurrentFetches = 4;
  }

  final Dio _dio;
  final int maxBytes;

  @override
  Future<FileServiceResponse> get(String url, {Map<String, String>? headers}) async {
    final r = await _dio.get<ResponseBody>(url, options: Options(headers: headers));
    final body = r.data!;
    final status = r.statusCode ?? 0;
    final type = r.headers.value(HttpHeaders.contentTypeHeader);
    final length = int.tryParse(r.headers.value(HttpHeaders.contentLengthHeader) ?? '');
    if (status == 200) {
      if (type == null || !type.toLowerCase().trim().startsWith('image/')) {
        unawaited(body.stream.listen(null).cancel());
        throw NotAnImageException(type);
      }
      if (length != null && length > maxBytes) {
        unawaited(body.stream.listen(null).cancel());
        throw const ImageTooLargeException();
      }
    }
    return GuardedImageResponse(
      statusCode: status,
      content: capStream(body.stream, maxBytes),
      contentLength: length,
      contentType: type,
      cacheControl: r.headers.value(HttpHeaders.cacheControlHeader),
      eTag: r.headers.value(HttpHeaders.etagHeader),
    );
  }
}

/// [source] as is, or an error once more than [max] bytes went through.
Stream<List<int>> capStream(Stream<Uint8List> source, int max) async* {
  var n = 0;
  await for (final chunk in source) {
    n += chunk.length;
    if (n > max) throw const ImageTooLargeException();
    yield chunk;
  }
}

class GuardedImageResponse implements FileServiceResponse {
  GuardedImageResponse({
    required this.statusCode,
    required this.content,
    this.contentLength,
    this.contentType,
    this.cacheControl,
    this.eTag,
  });

  final DateTime _received = DateTime.now();
  final String? contentType;
  final String? cacheControl;

  @override
  final int statusCode;
  @override
  final Stream<List<int>> content;
  @override
  final int? contentLength;
  @override
  final String? eTag;

  /// A week, or the server's max-age when it gives one (no-cache: a day:
  /// a preview need not be fresher than that).
  @override
  DateTime get validTill {
    var age = const Duration(days: 7);
    for (final s in (cacheControl ?? '').split(',')) {
      final v = s.trim().toLowerCase();
      if (v == 'no-cache' || v == 'no-store') age = const Duration(days: 1);
      if (v.startsWith('max-age=')) {
        final secs = int.tryParse(v.substring(8)) ?? 0;
        if (secs > 0) age = Duration(seconds: secs);
      }
    }
    return _received.add(age);
  }

  @override
  String get fileExtension => switch ((contentType ?? '').toLowerCase().split(';').first.trim()) {
        'image/png' => '.png',
        'image/gif' => '.gif',
        'image/webp' => '.webp',
        _ => '.jpg',
      };
}

/// Sizes of decoded previews, kept across rebuilds and list recycling so a
/// bubble seen before gets its exact box at once (no jump in the list).
/// Failed addresses are kept too: they are not asked again in this run.
class ImagePreviewSizes {
  static final _sizes = <String, Size>{};
  static final _failed = <String>{};
  static const _max = 500;

  static Size? of(String url) => _sizes[url];
  static bool failed(String url) => _failed.contains(url);

  static void put(String url, Size s) {
    _sizes.remove(url);
    _sizes[url] = s;
    if (_sizes.length > _max) _sizes.remove(_sizes.keys.first);
  }

  static void fail(String url) {
    if (_failed.length > _max) _failed.clear();
    _failed.add(url);
  }

  static void clear() {
    _sizes.clear();
    _failed.clear();
  }
}

/// The box for an image of [image] pixels (taken as logical pixels, as a
/// browser does) inside [maxW] x [maxH]: scaled down to fit, never up,
/// aspect ratio kept.
Size fitPreview(Size image, double maxW, double maxH) {
  if (image.width <= 0 || image.height <= 0) return Size.zero;
  final scale = math.min(1.0, math.min(maxW / image.width, maxH / image.height));
  return Size(image.width * scale, image.height * scale);
}

/// The previews of the image links in a message, one under another. Nothing
/// when previews are off.
class ImagePreviews extends ConsumerWidget {
  const ImagePreviews({super.key, required this.urls, this.onLongPress});
  final List<String> urls;

  /// A long press on a thumbnail: the message's own actions.
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (urls.isEmpty || !ref.watch(imagePreviewsProvider)) return const SizedBox.shrink();
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [for (final u in urls) ImagePreview(key: ValueKey(u), url: u, onLongPress: onLongPress)],
    );
  }
}

class ImagePreview extends StatefulWidget {
  const ImagePreview({super.key, required this.url, this.onLongPress});
  final String url;
  final VoidCallback? onLongPress;

  @override
  State<ImagePreview> createState() => _ImagePreviewState();
}

class _ImagePreviewState extends State<ImagePreview> {
  ImageProvider? _provider;
  ImageStream? _stream;
  ImageStreamListener? _listener;
  Size? _size;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _size = ImagePreviewSizes.of(widget.url);
    _failed = ImagePreviewSizes.failed(widget.url);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_provider == null && !_failed) _resolve();
  }

  @override
  void didUpdateWidget(ImagePreview old) {
    super.didUpdateWidget(old);
    if (old.url != widget.url) {
      _stop();
      _provider = null;
      _size = ImagePreviewSizes.of(widget.url);
      _failed = ImagePreviewSizes.failed(widget.url);
      if (!_failed) _resolve();
    }
  }

  void _resolve() {
    final dpr = MediaQuery.maybeDevicePixelRatioOf(context) ?? 2.0;
    // Decoded at display size: a 12 MP photo costs no more memory than its
    // thumbnail. ResizeImage fit keeps the aspect ratio and never upscales.
    final provider = ResizeImage(
      previewImageSource(widget.url),
      width: (kPreviewMaxWidth * dpr).round(),
      height: (kPreviewMaxHeight * dpr).round(),
      policy: ResizeImagePolicy.fit,
    );
    _provider = provider;
    final stream = provider.resolve(createLocalImageConfiguration(context));
    final listener = ImageStreamListener(
      (info, _) {
        final s = Size(info.image.width / dpr, info.image.height / dpr);
        // Pixels decoded at up to dpr x the box: back to logical pixels; a
        // small image that was not resized shows at its own pixel size, as
        // in a browser.
        final logical = info.image.width >= kPreviewMaxWidth * dpr - 1 ||
                info.image.height >= kPreviewMaxHeight * dpr - 1
            ? s
            : Size(info.image.width.toDouble(), info.image.height.toDouble());
        info.dispose();
        ImagePreviewSizes.put(widget.url, logical);
        if (mounted && _size != logical) setState(() => _size = logical);
      },
      onError: (_, _) {
        ImagePreviewSizes.fail(widget.url);
        if (mounted) setState(() => _failed = true);
      },
    );
    stream.addListener(listener);
    _stream = stream;
    _listener = listener;
  }

  void _stop() {
    final l = _listener;
    if (l != null) _stream?.removeListener(l);
    _stream = null;
    _listener = null;
  }

  @override
  void dispose() {
    _stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Error or not an image: the link in the text is all that is left.
    if (_failed) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    return LayoutBuilder(builder: (context, c) {
      final maxW = math.min(kPreviewMaxWidth, c.maxWidth.isFinite ? c.maxWidth : kPreviewMaxWidth);
      final size = _size;
      final Widget child;
      final Size box;
      if (size == null || _provider == null) {
        box = Size(math.min(200, maxW), 150);
        child = ColoredBox(
          color: scheme.surfaceContainerHighest.withValues(alpha: 0.6),
          child: Center(
            child: Icon(Icons.image_outlined, size: 32, color: scheme.onSurfaceVariant.withValues(alpha: 0.6)),
          ),
        );
      } else {
        box = fitPreview(size, maxW, kPreviewMaxHeight);
        child = Image(
          image: _provider!,
          width: box.width,
          height: box.height,
          // The box has the image's own ratio, so this neither crops nor
          // leaves bars.
          fit: BoxFit.contain,
          gaplessPlayback: true,
          semanticLabel: l10n.imagePreviewLabel,
          errorBuilder: (_, _, _) => const SizedBox.shrink(),
        );
      }
      return Padding(
        padding: const EdgeInsets.only(top: 6, bottom: 2),
        child: Semantics(
          button: true,
          label: l10n.imagePreviewLabel,
          child: GestureDetector(
            onTap: () => openImageViewer(context, widget.url),
            onLongPress: widget.onLongPress,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: DecoratedBox(
                position: DecorationPosition.foreground,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.7)),
                ),
                child: SizedBox(width: box.width, height: box.height, child: child),
              ),
            ),
          ),
        ),
      );
    });
  }
}

Future<void> openImageViewer(BuildContext context, String url) => Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => ImageViewerPage(url: url)),
    );

/// The image on its own, full screen, with pinch-zoom; the browser and the
/// link are one tap away.
class ImageViewerPage extends StatefulWidget {
  const ImageViewerPage({super.key, required this.url});
  final String url;

  @override
  State<ImageViewerPage> createState() => _ImageViewerPageState();
}

class _ImageViewerPageState extends State<ImageViewerPage> {
  final _zoom = TransformationController();

  @override
  void dispose() {
    _zoom.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final uri = Uri.tryParse(widget.url);
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final screen = MediaQuery.sizeOf(context);
    // Enough pixels to zoom in a few times, bounded so a huge photo does not
    // take hundreds of MB.
    final side = (math.max(screen.width, screen.height) * dpr * 2).clamp(1024, 4096).round();
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        title: Text(uri?.host ?? '', style: const TextStyle(fontSize: 16)),
        actions: [
          IconButton(
            tooltip: l10n.copyLink,
            icon: const Icon(Icons.copy),
            onPressed: () async {
              final messenger = ScaffoldMessenger.of(context);
              await Clipboard.setData(ClipboardData(text: widget.url));
              messenger.showSnackBar(SnackBar(content: Text(l10n.copied)));
            },
          ),
          if (uri != null)
            IconButton(
              tooltip: l10n.imageOpenBrowser,
              icon: const Icon(Icons.open_in_browser),
              onPressed: () => linkOpener(context, uri),
            ),
        ],
      ),
      body: GestureDetector(
        // Double tap: zoom in, again: back.
        onDoubleTapDown: (d) {
          final zoomed = _zoom.value.getMaxScaleOnAxis() > 1.01;
          if (zoomed) {
            _zoom.value = Matrix4.identity();
          } else {
            final p = d.localPosition;
            _zoom.value = Matrix4.identity()
              ..translateByDouble(-p.dx * 1.5, -p.dy * 1.5, 0, 1)
              ..scaleByDouble(2.5, 2.5, 1, 1);
          }
        },
        onDoubleTap: () {},
        child: InteractiveViewer(
          transformationController: _zoom,
          minScale: 1,
          maxScale: 8,
          child: SizedBox.expand(
            child: Image(
              image: ResizeImage(previewImageSource(widget.url),
                  width: side, height: side, policy: ResizeImagePolicy.fit),
              fit: BoxFit.contain,
              semanticLabel: l10n.imagePreviewLabel,
              frameBuilder: (context, child, frame, sync) => frame == null && !sync
                  ? const Center(child: CircularProgressIndicator(color: Colors.white70))
                  : child,
              errorBuilder: (context, _, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.broken_image_outlined, color: Colors.white70, size: 48),
                    const SizedBox(height: 12),
                    Text(l10n.imageLoadFailed,
                        textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70)),
                    if (uri != null) ...[
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(foregroundColor: Colors.white),
                        onPressed: () => linkOpener(context, uri),
                        icon: const Icon(Icons.open_in_browser),
                        label: Text(l10n.imageOpenBrowser),
                      ),
                    ],
                  ]),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
