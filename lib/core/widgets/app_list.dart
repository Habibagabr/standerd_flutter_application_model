import 'package:flutter/material.dart';

import '../extensions/app_themes_extension.dart';
import '../extensions/localization_extension.dart';
import '../theme/theme.dart';
import 'states/app_state_type.dart';
import 'states/app_state_view.dart';

/// The app's list, with two features you switch on:
///
/// * [isPaginatedList]: when the user nears the bottom, [onLoadMore] is called
///   to fetch the next page, with a spinner under the last item. Stops when
///   [hasMore] is false. If [onLoadMore] throws, a Retry row replaces the
///   spinner.
/// * [isRefreshable]: pulling down from the top calls [onRefresh].
///
/// Both start off (false). The list does not keep the items: hold them in
/// your cubit, add the new page in [onLoadMore], and pass the longer list.
///
/// ```dart
/// AppList<Order>(
///   items: state.orders,
///   itemBuilder: (context, order, index) => OrderTile(order),
///   isPaginatedList: true,
///   hasMore: state.hasMore,
///   onLoadMore: cubit.loadNextPage,
///   isRefreshable: true,
///   onRefresh: cubit.refresh,
/// )
/// ```
class AppList<T> extends StatefulWidget {
  const AppList({
    super.key,
    required this.items,
    required this.itemBuilder,
    this.separatorBuilder,
    this.isPaginatedList = false,
    this.hasMore = false,
    this.onLoadMore,
    this.isRefreshable = false,
    this.onRefresh,
    this.emptyState = const EmptyState(),
    this.padding,
    this.controller,
    this.loadMoreThreshold = 300,
  }) : assert(
         !isPaginatedList || onLoadMore != null,
         'isPaginatedList needs onLoadMore',
       ),
       assert(
         !isRefreshable || onRefresh != null,
         'isRefreshable needs onRefresh',
       );

  final List<T> items;
  final Widget Function(BuildContext context, T item, int index) itemBuilder;

  /// Widget between two items (a Divider, a gap). None by default.
  final IndexedWidgetBuilder? separatorBuilder;

  /// Loads the next page when the user scrolls near the bottom.
  final bool isPaginatedList;

  /// Whether there is another page to load. Set it false on the last page.
  final bool hasMore;

  /// Fetches the next page. The list waits for it and shows a spinner.
  final Future<void> Function()? onLoadMore;

  /// Pulling down from the top refreshes the list.
  final bool isRefreshable;

  /// Reloads the list. The refresh spinner stays until it completes.
  final Future<void> Function()? onRefresh;

  /// Shown when [items] is empty. Can still be pulled to refresh.
  final AppStateType emptyState;

  final EdgeInsetsGeometry? padding;
  final ScrollController? controller;

  /// How close to the bottom (in pixels) the next page starts loading.
  final double loadMoreThreshold;

  @override
  State<AppList<T>> createState() => _AppListState<T>();
}

class _AppListState<T> extends State<AppList<T>> {
  ScrollController? _ownController;
  bool _loadingMore = false;
  bool _loadMoreFailed = false;

  ScrollController get _controller =>
      widget.controller ?? (_ownController ??= ScrollController());

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onScroll);
    _fillScreenAfterLayout();
  }

  @override
  void didUpdateWidget(AppList<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      (oldWidget.controller ?? _ownController)?.removeListener(_onScroll);
      _controller.addListener(_onScroll);
    }
    if (oldWidget.items.length != widget.items.length) {
      _fillScreenAfterLayout();
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onScroll);
    _ownController?.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_controller.hasClients) return;
    if (_controller.position.extentAfter < widget.loadMoreThreshold) {
      _loadMore();
    }
  }

  /// A short first page does not fill the screen, so the user cannot scroll
  /// to trigger the next one: keep loading until it fills or runs out.
  void _fillScreenAfterLayout() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_controller.hasClients) return;
      if (_controller.position.extentAfter < widget.loadMoreThreshold) {
        _loadMore();
      }
    });
  }

  Future<void> _loadMore() async {
    if (!widget.isPaginatedList ||
        !widget.hasMore ||
        _loadingMore ||
        _loadMoreFailed ||
        widget.items.isEmpty) {
      return;
    }
    setState(() => _loadingMore = true);
    try {
      await widget.onLoadMore!();
    } catch (_) {
      if (mounted) setState(() => _loadMoreFailed = true);
    } finally {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  void _retryLoadMore() {
    setState(() => _loadMoreFailed = false);
    _loadMore();
  }

  Future<void> _refresh() async {
    setState(() => _loadMoreFailed = false);
    await widget.onRefresh!();
  }

  @override
  Widget build(BuildContext context) {
    // Refresh needs the list to scroll even when it is short or empty.
    final ScrollPhysics? physics = widget.isRefreshable
        ? const AlwaysScrollableScrollPhysics()
        : null;

    final Widget list = widget.items.isEmpty
        ? LayoutBuilder(
            builder: (context, constraints) => ListView(
              controller: _controller,
              physics: physics,
              children: [
                SizedBox(
                  height: constraints.maxHeight,
                  child: AppStateView(type: widget.emptyState),
                ),
              ],
            ),
          )
        : ListView.separated(
            controller: _controller,
            physics: physics,
            padding: widget.padding,
            itemCount: widget.items.length + (_showFooter ? 1 : 0),
            separatorBuilder: (context, index) =>
                widget.separatorBuilder == null ||
                    index >= widget.items.length - 1
                ? const SizedBox.shrink()
                : widget.separatorBuilder!(context, index),
            itemBuilder: (context, index) => index < widget.items.length
                ? widget.itemBuilder(context, widget.items[index], index)
                : _footer(context),
          );

    if (!widget.isRefreshable) return list;

    final AppThemeColors colors = context.appColors;
    return RefreshIndicator(
      onRefresh: _refresh,
      color: colors.progressColor,
      backgroundColor: colors.cardColor,
      child: list,
    );
  }

  bool get _showFooter =>
      widget.isPaginatedList && (_loadingMore || _loadMoreFailed);

  Widget _footer(BuildContext context) {
    if (_loadMoreFailed) {
      return Padding(
        padding: padding(vertical: AppSpacing.sm),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                context.tr.loadMoreFailed,
                style: AppTextStyles.bodySmall(
                  color: context.appColors.textSecondary,
                ),
              ),
            ),
            TextButton(
              onPressed: _retryLoadMore,
              child: Text(context.tr.retry),
            ),
          ],
        ),
      );
    }
    return Padding(
      padding: padding(vertical: AppSpacing.md),
      child: Center(
        child: SizedBox.square(
          dimension: AppSizes.iconMd,
          child: CircularProgressIndicator(
            strokeWidth: 2.5,
            color: context.appColors.progressColor,
          ),
        ),
      ),
    );
  }
}
