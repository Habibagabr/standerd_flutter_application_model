import 'package:flutter/material.dart';

import '../theme/theme.dart';

Future<T?> showAppBottomSheet<T>({
  required BuildContext context,
  required Widget child,
  bool isDismissible = true,
  bool enableDrag = true,
  bool scrollable = true,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    isDismissible: isDismissible,
    enableDrag: enableDrag,
    showDragHandle: enableDrag,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
    ),
    clipBehavior: Clip.antiAlias,
    builder: (_) => _AppBottomSheetBody(
      closeOnOverscroll: enableDrag,
      scrollable: scrollable,
      child: child,
    ),
  );
}

class _AppBottomSheetBody extends StatefulWidget {
  const _AppBottomSheetBody({
    required this.child,
    required this.closeOnOverscroll,
    required this.scrollable,
  });

  final Widget child;
  final bool closeOnOverscroll;
  final bool scrollable;

  @override
  State<_AppBottomSheetBody> createState() => _AppBottomSheetBodyState();
}

class _AppBottomSheetBodyState extends State<_AppBottomSheetBody> {
  static const double _closeDistance = 80;

  double _pulled = 0;
  bool _closing = false;

  bool _onScroll(ScrollNotification notification) {
    if (notification.depth != 0) return false;
    if (notification is OverscrollNotification &&
        notification.dragDetails != null &&
        notification.overscroll < 0) {
      _pulled -= notification.overscroll;
      if (_pulled >= _closeDistance && !_closing) {
        _closing = true;
        Navigator.of(context).maybePop();
      }
    } else if (notification is ScrollEndNotification ||
        (notification is ScrollUpdateNotification &&
            (notification.scrollDelta ?? 0) > 0)) {
      _pulled = 0;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    Widget content = widget.child;

    if (widget.scrollable) {
      content = SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
        padding: padding(
          left: AppSpacing.md,
          right: AppSpacing.md,
          bottom: AppSpacing.md,
        ),
        child: content,
      );
    }

    if (widget.closeOnOverscroll) {
      content = NotificationListener<ScrollNotification>(
        onNotification: _onScroll,
        child: content,
      );
    }

    return Padding(
      // Lifts the sheet above the keyboard when a field inside it is focused.
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [Flexible(child: content)],
      ),
    );
  }
}
