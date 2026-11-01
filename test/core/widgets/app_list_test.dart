import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:standerd_flutter_application_model/core/widgets/widgets.dart';

import 'helpers.dart';

/// Holds the items like a cubit would and serves pages of [pageSize].
class ListHost extends StatefulWidget {
  const ListHost({
    super.key,
    this.isPaginatedList = false,
    this.isRefreshable = false,
    this.total = 60,
    this.pageSize = 20,
    this.failNextLoad = false,
  });

  final bool isPaginatedList;
  final bool isRefreshable;
  final int total;
  final int pageSize;
  final bool failNextLoad;

  @override
  State<ListHost> createState() => ListHostState();
}

class ListHostState extends State<ListHost> {
  late List<int> items = List.generate(
    widget.pageSize.clamp(0, widget.total),
    (i) => i,
  );
  late bool failNext = widget.failNextLoad;
  int loadCalls = 0;
  int refreshCalls = 0;

  Future<void> loadMore() async {
    loadCalls++;
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (failNext) {
      failNext = false;
      throw Exception('network');
    }
    final int start = items.length;
    setState(() {
      items = [
        ...items,
        for (
          int i = start;
          i < start + widget.pageSize && i < widget.total;
          i++
        )
          i,
      ];
    });
  }

  Future<void> refresh() async {
    refreshCalls++;
    await Future<void>.delayed(const Duration(milliseconds: 300));
    setState(() => items = List.generate(widget.pageSize, (i) => i));
  }

  @override
  Widget build(BuildContext context) => AppList<int>(
    items: items,
    itemBuilder: (context, item, index) =>
        SizedBox(height: 50, child: Text('item $item')),
    isPaginatedList: widget.isPaginatedList,
    hasMore: items.length < widget.total,
    onLoadMore: loadMore,
    isRefreshable: widget.isRefreshable,
    onRefresh: refresh,
  );
}

ListHostState host(WidgetTester tester) => tester.state(find.byType(ListHost));

Future<void> scrollToBottom(WidgetTester tester) async {
  await tester.drag(find.byType(ListView), const Offset(0, -3000));
  await tester.pump();
}

void main() {
  testWidgets('Both features are off by default', (tester) async {
    await pumpApp(tester, const ListHost());
    expect(find.byType(RefreshIndicator), findsNothing);

    await scrollToBottom(tester);
    await tester.pumpAndSettle();
    expect(host(tester).loadCalls, 0);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('Paginated: reaching the bottom loads the next page', (
    tester,
  ) async {
    await pumpApp(tester, const ListHost(isPaginatedList: true));
    expect(host(tester).items.length, 20);

    await scrollToBottom(tester);
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(host(tester).loadCalls, 1);

    await tester.pumpAndSettle();
    expect(host(tester).items.length, 40);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('Paginated: one request at a time while scrolling', (
    tester,
  ) async {
    await pumpApp(tester, const ListHost(isPaginatedList: true));
    await scrollToBottom(tester);
    await tester.drag(find.byType(ListView), const Offset(0, -200));
    await tester.drag(find.byType(ListView), const Offset(0, -200));
    expect(host(tester).loadCalls, 1);
    await tester.pumpAndSettle();
  });

  testWidgets('Paginated: stops after the last page', (tester) async {
    await pumpApp(tester, const ListHost(isPaginatedList: true, total: 40));
    await scrollToBottom(tester);
    await tester.pumpAndSettle();
    expect(host(tester).items.length, 40);

    await scrollToBottom(tester);
    await tester.pumpAndSettle();
    expect(host(tester).loadCalls, 1);
    expect(find.text('item 39'), findsOneWidget);
  });

  testWidgets(
    'Paginated: a short first page keeps loading to fill the screen',
    (tester) async {
      // 5 items of 50px do not fill the 600px test screen.
      await pumpApp(tester, const ListHost(isPaginatedList: true, pageSize: 5));
      await tester.pumpAndSettle();
      expect(host(tester).items.length, greaterThan(5));
    },
  );

  testWidgets('Paginated: a failed page shows Retry, which loads it again', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const ListHost(isPaginatedList: true, failNextLoad: true),
    );
    await scrollToBottom(tester);
    await tester.pumpAndSettle();
    expect(find.text('Could not load more.'), findsOneWidget);
    expect(host(tester).items.length, 20);

    // Scrolling again does not retry on its own.
    await tester.drag(find.byType(ListView), const Offset(0, -100));
    await tester.pumpAndSettle();
    expect(host(tester).loadCalls, 1);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(host(tester).loadCalls, 2);
    expect(host(tester).items.length, 40);
    expect(find.text('Could not load more.'), findsNothing);
  });

  testWidgets('Refreshable: pulling down from the top refreshes', (
    tester,
  ) async {
    await pumpApp(tester, const ListHost(isRefreshable: true));
    expect(find.byType(RefreshIndicator), findsOneWidget);

    await tester.fling(find.text('item 0'), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();
    expect(host(tester).refreshCalls, 1);
  });

  testWidgets('Empty list shows the empty state and can still refresh', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const ListHost(isRefreshable: true, total: 0, pageSize: 0),
    );
    expect(find.text('Nothing here yet'), findsOneWidget);

    await tester.fling(
      find.text('Nothing here yet'),
      const Offset(0, 400),
      1000,
    );
    await tester.pumpAndSettle();
    expect(host(tester).refreshCalls, 1);
  });
}
