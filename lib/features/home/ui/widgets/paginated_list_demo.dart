import 'package:flutter/material.dart';

import '../../../../core/extensions/app_themes_extension.dart';
import '../../../../core/extensions/localization_extension.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';

/// Try-out of [AppList]: 60 fake items served 15 per page with a short
/// delay, paginated and pull-to-refresh.
class PaginatedListDemo extends StatefulWidget {
  const PaginatedListDemo({super.key});

  @override
  State<PaginatedListDemo> createState() => _PaginatedListDemoState();
}

class _PaginatedListDemoState extends State<PaginatedListDemo> {
  static const int _pageSize = 15;
  static const int _total = 60;

  List<int> _items = List.generate(_pageSize, (i) => i + 1);

  bool get _hasMore => _items.length < _total;

  /// Stands in for an API call that returns the next page.
  Future<void> _loadMore() async {
    await Future<void>.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    final int start = _items.length;
    setState(() {
      _items = [
        ..._items,
        for (int i = start; i < start + _pageSize && i < _total; i++) i + 1,
      ];
    });
  }

  Future<void> _refresh() async {
    await Future<void>.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    setState(() => _items = List.generate(_pageSize, (i) => i + 1));
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(context.tr.paginatedList, style: context.textStyles.bodyLarge),
        AppGaps.verticalSm,
        Container(
          height: 360,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            border: Border.all(color: context.appColors.dividerColor),
            borderRadius: AppRadius.card,
          ),
          child: AppList<int>(
            items: _items,
            itemBuilder: (context, item, index) =>
                ListTile(title: Text(context.tr.itemNumber(item))),
            separatorBuilder: (_, _) => const Divider(height: 1),
            isPaginatedList: true,
            hasMore: _hasMore,
            onLoadMore: _loadMore,
            isRefreshable: true,
            onRefresh: _refresh,
          ),
        ),
      ],
    );
  }
}
