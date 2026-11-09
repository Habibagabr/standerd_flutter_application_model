import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';

import '../../extensions/app_themes_extension.dart';
import '../image_viewer/app_image_viewer.dart';

/// An image from the network, for lists and cards:
///
/// - **cache**: kept on disk ([AppImageCache.manager], 30 days, 400 files)
///   and in memory, so scrolling back or reopening the app does not
///   download it again;
/// - **placeholder**: a soft pulsing box while it loads, then a fade in;
/// - **error fallback**: a "broken image" box for a bad, missing or empty
///   url (never a red error);
/// - **memory limit**: decoded at the size it is drawn (× the screen's
///   pixel ratio), not at the file's size. A 4000 px photo in a 120 px
///   tile takes ~0.2 MB of memory instead of ~60 MB.
///
/// ```dart
/// AppNetworkImage(product.imageUrl, width: 120, height: 120,
///     borderRadius: AppRadius.card)
/// AppNetworkImage(product.imageUrl, aspectRatio: 4 / 3, viewable: true)
/// ```
class AppNetworkImage extends StatelessWidget {
  const AppNetworkImage(
    this.url, {
    super.key,
    this.width,
    this.height,
    this.aspectRatio,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.headers,
    this.placeholder,
    this.errorWidget,
    this.viewable = false,
    this.semanticLabel,
  });

  /// Null or empty shows [errorWidget].
  final String? url;
  final double? width;
  final double? height;

  /// Sizes the image from the width it gets (e.g. 1 for squares).
  final double? aspectRatio;
  final BoxFit fit;
  final BorderRadius? borderRadius;

  /// e.g. an Authorization header for private images.
  final Map<String, String>? headers;

  /// Replaces the default pulsing box.
  final Widget? placeholder;

  /// Replaces the default broken-image box.
  final Widget? errorWidget;

  /// Tapping opens it full screen in the image viewer (zoom, rotate).
  final bool viewable;

  final String? semanticLabel;

  bool get _hasUrl => url != null && url!.trim().isNotEmpty;

  /// The provider of this image (same cache), e.g. for the image viewer.
  static ImageProvider providerFor(
    String url, {
    Map<String, String>? headers,
  }) => CachedNetworkImageProvider(
    url,
    headers: headers,
    cacheManager: AppImageCache.manager,
  );

  @override
  Widget build(BuildContext context) {
    Widget image = LayoutBuilder(
      builder: (context, constraints) {
        final double ratio = MediaQuery.devicePixelRatioOf(context);
        final double? drawnWidth = constraints.hasBoundedWidth
            ? constraints.maxWidth
            : width;
        final double? drawnHeight = constraints.hasBoundedHeight
            ? constraints.maxHeight
            : height;
        // One side only, so the decoded image keeps its shape.
        final int? cacheWidth = drawnWidth == null
            ? null
            : (drawnWidth * ratio).round();
        final int? cacheHeight = cacheWidth == null && drawnHeight != null
            ? (drawnHeight * ratio).round()
            : null;

        if (!_hasUrl) return _fallback(context);
        return CachedNetworkImage(
          imageUrl: url!.trim(),
          httpHeaders: headers,
          cacheManager: AppImageCache.manager,
          width: width,
          height: height,
          fit: fit,
          memCacheWidth: cacheWidth,
          memCacheHeight: cacheHeight,
          fadeInDuration: const Duration(milliseconds: 200),
          placeholder: (context, _) =>
              placeholder ?? const AppImagePlaceholder(),
          errorWidget: (context, _, _) => _fallback(context),
        );
      },
    );

    image = SizedBox(width: width, height: height, child: image);
    if (aspectRatio != null) {
      image = AspectRatio(aspectRatio: aspectRatio!, child: image);
    }
    if (borderRadius != null) {
      image = ClipRRect(borderRadius: borderRadius!, child: image);
    }
    if (viewable && _hasUrl) {
      image = GestureDetector(
        onTap: () => showImageViewer(
          context,
          images: [providerFor(url!.trim(), headers: headers)],
        ),
        child: image,
      );
    }
    return Semantics(
      image: true,
      label: semanticLabel,
      button: viewable && _hasUrl,
      child: image,
    );
  }

  Widget _fallback(BuildContext context) =>
      errorWidget ?? const AppImageErrorBox();
}

/// The loading box of [AppNetworkImage]: fades between the theme's
/// shimmer colors.
class AppImagePlaceholder extends StatefulWidget {
  const AppImagePlaceholder({super.key});

  @override
  State<AppImagePlaceholder> createState() => _AppImagePlaceholderState();
}

class _AppImagePlaceholderState extends State<AppImagePlaceholder>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return AnimatedBuilder(
      animation: _pulse,
      builder: (context, _) => ColoredBox(
        color: Color.lerp(
          colors.shimmerBase,
          colors.shimmerHighlight,
          _pulse.value,
        )!,
        child: const SizedBox.expand(),
      ),
    );
  }
}

/// The fallback of [AppNetworkImage] for a bad or missing image.
class AppImageErrorBox extends StatelessWidget {
  const AppImageErrorBox({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return ColoredBox(
      color: colors.tileColor,
      child: Center(
        child: Icon(Icons.broken_image_outlined, color: colors.textSecondary),
      ),
    );
  }
}

/// Limits of the image caches. Call [configure] once at startup.
abstract final class AppImageCache {
  /// Images on disk: kept 30 days, at most 400 files (oldest removed first).
  static BaseCacheManager manager = CacheManager(
    Config(
      'appImages',
      stalePeriod: const Duration(days: 30),
      maxNrOfCacheObjects: 400,
    ),
  );

  /// Decoded images in memory (shared by every Image in the app).
  /// Flutter's default is 100 MB / 1000 images; this keeps it lower for
  /// image-heavy lists on small phones.
  static void configure({int maxMegabytes = 80, int maxImages = 300}) {
    PaintingBinding.instance.imageCache
      ..maximumSizeBytes = maxMegabytes << 20
      ..maximumSize = maxImages;
  }

  /// e.g. on logout, when images were private.
  static Future<void> clear() async {
    PaintingBinding.instance.imageCache
      ..clear()
      ..clearLiveImages();
    await manager.emptyCache();
  }
}
