import 'package:flutter/material.dart';

import '../../extensions/localization_extension.dart';
import '../../theme/theme.dart';

/// Opens [images] full screen, starting at [initialIndex], to look at them
/// only: pinch or double-tap to zoom, drag to move, rotate with the
/// buttons, swipe to the next one. No editing, sharing or deleting.
///
/// Works with any image: `FileImage`, `NetworkImage`, `MemoryImage`, …
///
/// ```dart
/// showImageViewer(context, images: [NetworkImage(url)]);
/// ```
Future<void> showImageViewer(
  BuildContext context, {
  required List<ImageProvider> images,
  int initialIndex = 0,
  List<String>? titles,
}) {
  assert(images.isNotEmpty, 'Nothing to show');
  return Navigator.of(context).push(
    // Fades in over the screen, like opening a photo in a gallery.
    PageRouteBuilder<void>(
      transitionDuration: const Duration(milliseconds: 200),
      reverseTransitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (_, _, _) => AppImageViewer(
        images: images,
        initialIndex: initialIndex.clamp(0, images.length - 1),
        titles: titles,
      ),
      transitionsBuilder: (_, animation, _, child) =>
          FadeTransition(opacity: animation, child: child),
    ),
  );
}

/// The screen opened by [showImageViewer].
class AppImageViewer extends StatefulWidget {
  const AppImageViewer({
    super.key,
    required this.images,
    this.initialIndex = 0,
    this.titles,
  });

  final List<ImageProvider> images;
  final int initialIndex;

  /// Shown at the top for each image, e.g. its file name.
  final List<String>? titles;

  @override
  State<AppImageViewer> createState() => _AppImageViewerState();
}

class _AppImageViewerState extends State<AppImageViewer> {
  late final PageController _pages = PageController(
    initialPage: widget.initialIndex,
  );
  late int _index = widget.initialIndex;

  /// Quarter turns per image, kept while swiping back and forth.
  final Map<int, int> _turns = {};
  bool _zoomed = false;

  void _rotate(int quarterTurns) => setState(
    () => _turns[_index] = ((_turns[_index] ?? 0) + quarterTurns) % 4,
  );

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final int count = widget.images.length;
    final String? title = widget.titles?.elementAtOrNull(_index);

    return Scaffold(
      // A photo viewer stays dark in both themes, like a gallery.
      backgroundColor: AppPalette.black,
      appBar: AppBar(
        backgroundColor: AppPalette.black.withValues(alpha: 0.4),
        foregroundColor: AppPalette.white,
        elevation: 0,
        leading: IconButton(
          tooltip: context.tr.close,
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (title != null)
              Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
            if (count > 1)
              Text(
                context.tr.imageCounter(_index + 1, count),
                style: AppTextStyles.bodySmall(color: AppPalette.white),
              ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: context.tr.rotateLeft,
            icon: const Icon(Icons.rotate_left_rounded),
            onPressed: () => _rotate(-1),
          ),
          IconButton(
            tooltip: context.tr.rotateRight,
            icon: const Icon(Icons.rotate_right_rounded),
            onPressed: () => _rotate(1),
          ),
        ],
      ),
      extendBodyBehindAppBar: true,
      body: PageView.builder(
        controller: _pages,
        itemCount: count,
        // While zoomed, a drag moves the photo instead of changing it.
        physics: _zoomed
            ? const NeverScrollableScrollPhysics()
            : const PageScrollPhysics(),
        onPageChanged: (index) => setState(() {
          _index = index;
          _zoomed = false;
        }),
        itemBuilder: (context, index) => _ZoomableImage(
          key: ValueKey(index),
          image: widget.images[index],
          quarterTurns: _turns[index] ?? 0,
          onZoomChanged: (zoomed) {
            if (index == _index && zoomed != _zoomed) {
              setState(() => _zoomed = zoomed);
            }
          },
        ),
      ),
    );
  }
}

/// One photo: pinch / double-tap zoom up to [maxScale], drag to move.
class _ZoomableImage extends StatefulWidget {
  const _ZoomableImage({
    super.key,
    required this.image,
    required this.quarterTurns,
    required this.onZoomChanged,
  });

  final ImageProvider image;
  final int quarterTurns;
  final ValueChanged<bool> onZoomChanged;

  static const double maxScale = 5;
  static const double doubleTapScale = 2.5;

  @override
  State<_ZoomableImage> createState() => _ZoomableImageState();
}

class _ZoomableImageState extends State<_ZoomableImage> {
  final TransformationController _transform = TransformationController();
  TapDownDetails? _doubleTap;

  bool get _isZoomed => _transform.value.getMaxScaleOnAxis() > 1.01;

  @override
  void initState() {
    super.initState();
    _transform.addListener(() => widget.onZoomChanged(_isZoomed));
  }

  @override
  void didUpdateWidget(_ZoomableImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    // A rotated photo starts again from fitting the screen.
    if (oldWidget.quarterTurns != widget.quarterTurns) {
      _transform.value = Matrix4.identity();
    }
  }

  /// Zooms in on the tapped point, or back out.
  void _toggleZoom() {
    if (_isZoomed) {
      _transform.value = Matrix4.identity();
      return;
    }
    final Offset point = _doubleTap?.localPosition ?? Offset.zero;
    const double s = _ZoomableImage.doubleTapScale;
    _transform.value = Matrix4.identity()
      ..translateByDouble(-point.dx * (s - 1), -point.dy * (s - 1), 0, 1)
      ..scaleByDouble(s, s, 1, 1);
  }

  @override
  void dispose() {
    _transform.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onDoubleTapDown: (details) => _doubleTap = details,
      onDoubleTap: _toggleZoom,
      child: InteractiveViewer(
        transformationController: _transform,
        maxScale: _ZoomableImage.maxScale,
        child: SizedBox.expand(
          child: RotatedBox(
            quarterTurns: widget.quarterTurns,
            child: Image(
              image: widget.image,
              fit: BoxFit.contain,
              loadingBuilder: (context, child, progress) => progress == null
                  ? child
                  : const Center(
                      child: CircularProgressIndicator(color: AppPalette.white),
                    ),
              errorBuilder: (context, error, stack) => const Center(
                child: Icon(
                  Icons.broken_image_rounded,
                  color: AppPalette.white,
                  size: AppSizes.iconLg,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
