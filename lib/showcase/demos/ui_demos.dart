import 'package:flutter/material.dart';
import 'package:standerd_flutter_application_model/core/extensions/extensions.dart';
import 'package:standerd_flutter_application_model/core/theme/theme.dart';
import 'package:standerd_flutter_application_model/core/widgets/widgets.dart';
import 'package:standerd_flutter_application_model/core/widgets/app_segmented_tile_btn.dart';
import 'package:standerd_flutter_application_model/core/widgets/app_switch.dart';

import '../demo_kit.dart';

// ── 13. Theme and design tokens ──

class ThemeTokensDemo extends StatelessWidget {
  const ThemeTokensDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final Map<String, Color> colors = {
      'background': c.background,
      'cardColor': c.cardColor,
      'buttonColor': c.buttonColor,
      'textOnBackground': c.textOnBackground,
      'textSecondary': c.textSecondary,
      'borderColor': c.borderColor,
      'dividerColor': c.dividerColor,
      'chipColor': c.chipColor,
      'success': c.success,
      'warning': c.warning,
      'info': c.info,
      'error': c.error,
    };
    const Map<String, double> spacing = {
      'xs': AppSpacing.xs,
      'sm': AppSpacing.sm,
      'md': AppSpacing.md,
      'lg': AppSpacing.lg,
      'xl': AppSpacing.xl,
      'xxl': AppSpacing.xxl,
    };
    final List<(String, TextStyle)> styles = [
      ('headlineLarge', AppTextStyles.headlineLarge(color: c.textOnCard)),
      ('headlineMedium', AppTextStyles.headlineMedium(color: c.textOnCard)),
      ('headlineSmall', AppTextStyles.headlineSmall(color: c.textOnCard)),
      ('bodyLarge', AppTextStyles.bodyLarge(color: c.textOnCard)),
      ('bodyMedium', AppTextStyles.bodyMedium(color: c.textOnCard)),
      ('bodySmall', AppTextStyles.bodySmall(color: c.textOnCard)),
    ];
    return Column(
      children: [
        DemoSection(
          title: 'Colors (AppThemeColors)',
          note: 'Switch to dark mode in module 12: every color changes.',
          child: Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final MapEntry<String, Color> e in colors.entries)
                SizedBox(
                  width: 96,
                  child: Column(
                    children: [
                      Container(
                        height: 40,
                        decoration: BoxDecoration(
                          color: e.value,
                          borderRadius: AppRadius.control,
                          border: Border.all(color: c.dividerColor),
                        ),
                      ),
                      AppGaps.verticalXs,
                      Text(
                        e.key,
                        style: AppTextStyles.bodySmall(color: c.textSecondary),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        DemoSection(
          title: 'Spacing (AppSpacing)',
          child: Column(
            children: [
              for (final MapEntry<String, double> e in spacing.entries)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 72,
                        child: Text('${e.key} ${e.value.toInt()}'),
                      ),
                      Container(
                        width: e.value * 3,
                        height: 12,
                        color: c.buttonColor,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        DemoSection(
          title: 'Radii (AppRadius)',
          child: Wrap(
            spacing: AppSpacing.md,
            children: [
              for (final (String name, double r) in [
                ('sm', AppRadius.sm),
                ('md', AppRadius.md),
                ('lg', AppRadius.lg),
                ('xl', AppRadius.xl),
              ])
                Column(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: c.chipColor,
                        border: Border.all(color: c.buttonColor),
                        borderRadius: BorderRadius.circular(r),
                      ),
                    ),
                    Text('$name ${r.toInt()}'),
                  ],
                ),
            ],
          ),
        ),
        DemoSection(
          title: 'Text styles (AppTextStyles)',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (String name, TextStyle style) in styles)
                Text(name, style: style),
            ],
          ),
        ),
      ],
    );
  }
}

// ── 18. Form and input widgets ──

class FormWidgetsDemo extends StatefulWidget {
  const FormWidgetsDemo({super.key});

  @override
  State<FormWidgetsDemo> createState() => _FormWidgetsDemoState();
}

class _FormWidgetsDemoState extends State<FormWidgetsDemo> {
  static const List<AppDropdownItem<String>> _countries = [
    AppDropdownItem(value: 'eg', label: 'Egypt'),
    AppDropdownItem(value: 'sa', label: 'Saudi Arabia'),
    AppDropdownItem(value: 'ae', label: 'United Arab Emirates'),
    AppDropdownItem(value: 'kw', label: 'Kuwait'),
    AppDropdownItem(value: 'qa', label: 'Qatar'),
    AppDropdownItem(value: 'jo', label: 'Jordan'),
    AppDropdownItem(value: 'ma', label: 'Morocco'),
    AppDropdownItem(value: 'us', label: 'United States'),
    AppDropdownItem(value: 'gb', label: 'United Kingdom'),
  ];

  String? _country;
  bool _notifications = true;
  String _size = 'm';

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        DemoSection(
          title: 'Text fields (AppTextField)',
          child: Column(
            children: [
              const AppTextField(
                label: 'Name',
                prefixIcon: Icons.person_outline,
              ),
              AppGaps.verticalSm,
              const AppTextField(
                label: 'Password',
                prefixIcon: Icons.lock_outline,
                isPassword: true,
              ),
              AppGaps.verticalSm,
              const AppTextField(
                label: 'Notes',
                prefixIcon: Icons.notes_rounded,
                maxLines: 3,
                maxLength: 200,
              ),
            ],
          ),
        ),
        DemoSection(
          title: 'Searchable dropdown (AppDropdown)',
          child: AppDropdown<String>(
            label: 'Country',
            hint: 'Type to search',
            prefixIcon: Icons.public_rounded,
            items: _countries,
            value: _country,
            onChanged: (value) => setState(() => _country = value),
          ),
        ),
        DemoSection(
          title: 'Switch and segmented buttons',
          child: Column(
            children: [
              AppSwitch(
                title: 'Notifications',
                value: _notifications,
                onChanged: (v) => setState(() => _notifications = v),
              ),
              AppSegmentedTileBtn(
                title: const Text('Size'),
                value: const [
                  ButtonSegment(value: 's', label: Text('S')),
                  ButtonSegment(value: 'm', label: Text('M')),
                  ButtonSegment(value: 'l', label: Text('L')),
                ],
                onChanged: (v) => setState(() => _size = v),
                selected: _size,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ── 19. Feedback widgets ──

class FeedbackDemo extends StatefulWidget {
  const FeedbackDemo({super.key});

  @override
  State<FeedbackDemo> createState() => _FeedbackDemoState();
}

class _FeedbackDemoState extends State<FeedbackDemo> {
  bool _overlay = false;

  Future<void> _saveDialog() async {
    final bool saved = await showAppDialog(
      context: context,
      icon: Icons.save_outlined,
      title: 'Save changes?',
      body: const Text('OK spins for a second, like an API call.'),
      onOk: () => Future<void>.delayed(const Duration(seconds: 1)),
    );
    if (!mounted) return;
    saved
        ? context.showSuccessSnackBar('Saved.')
        : context.showErrorSnackBar('Cancelled.');
  }

  Future<void> _deleteDialog() async {
    final bool ok = await showAppDialog(
      context: context,
      icon: Icons.delete_outline_rounded,
      title: 'Delete item?',
      body: const Text('This cannot be undone.'),
      isDestructive: true,
    );
    if (mounted && ok) context.showWarningSnackBar('Deleted (demo).');
  }

  void _shortSheet() => showAppBottomSheet<void>(
    context: context,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('A short bottom sheet.'),
        AppGaps.verticalLg,
        ElevatedButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Close'),
        ),
      ],
    ),
  );

  void _longSheet() => showAppBottomSheet<void>(
    context: context,
    child: Column(
      children: [
        for (int i = 1; i <= 40; i++) ListTile(title: Text('Item $i')),
      ],
    ),
  );

  Future<void> _showOverlay() async {
    setState(() => _overlay = true);
    await Future<void>.delayed(const Duration(seconds: 2));
    if (mounted) setState(() => _overlay = false);
  }

  @override
  Widget build(BuildContext context) {
    return AppLoadingOverlay(
      isLoading: _overlay,
      message: 'Working…',
      child: Column(
        children: [
          DemoSection(
            title: 'Dialogs',
            child: DemoButtons(
              children: [
                OutlinedButton(
                  onPressed: _saveDialog,
                  child: const Text('Save dialog'),
                ),
                OutlinedButton(
                  onPressed: _deleteDialog,
                  child: const Text('Delete dialog'),
                ),
              ],
            ),
          ),
          DemoSection(
            title: 'Bottom sheets',
            child: DemoButtons(
              children: [
                OutlinedButton(
                  onPressed: _shortSheet,
                  child: const Text('Short sheet'),
                ),
                OutlinedButton(
                  onPressed: _longSheet,
                  child: const Text('Long sheet'),
                ),
              ],
            ),
          ),
          DemoSection(
            title: 'Toast messages',
            child: DemoButtons(
              children: [
                OutlinedButton(
                  onPressed: () => context.showSuccessSnackBar('It worked.'),
                  child: const Text('Success'),
                ),
                OutlinedButton(
                  onPressed: () =>
                      context.showErrorSnackBar('Something went wrong.'),
                  child: const Text('Error'),
                ),
                OutlinedButton(
                  onPressed: () =>
                      context.showWarningSnackBar('Check this first.'),
                  child: const Text('Warning'),
                ),
                OutlinedButton(
                  onPressed: () => context.showInfoSnackBar('Good to know.'),
                  child: const Text('Info'),
                ),
              ],
            ),
          ),
          DemoSection(
            title: 'Loading overlay',
            child: OutlinedButton(
              onPressed: _showOverlay,
              child: const Text('Block the screen for 2 s'),
            ),
          ),
        ],
      ),
    );
  }
}

// ── 20. Screen states and lists ──

class StatesAndListsDemo extends StatefulWidget {
  const StatesAndListsDemo({super.key});

  @override
  State<StatesAndListsDemo> createState() => _StatesAndListsDemoState();
}

class _StatesAndListsDemoState extends State<StatesAndListsDemo> {
  static const int _pageSize = 15;
  static const int _total = 60;

  AppViewStatus _status = AppViewStatus.empty;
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

  BoxDecoration _frame(BuildContext context) => BoxDecoration(
    border: Border.all(color: context.appColors.dividerColor),
    borderRadius: AppRadius.card,
  );

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        DemoSection(
          title: 'Screen states (AppStateBuilder)',
          note: 'Pick a state: the same views are used on every screen.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppDropdown<AppViewStatus>(
                label: 'State',
                searchable: false,
                value: _status,
                items: [
                  for (final status in AppViewStatus.values)
                    AppDropdownItem(value: status, label: status.name),
                ],
                onChanged: (value) =>
                    setState(() => _status = value ?? AppViewStatus.loading),
              ),
              AppGaps.verticalSm,
              Container(
                height: 320,
                decoration: _frame(context),
                child: AppStateBuilder(
                  status: _status,
                  loadingMessage: 'Loading…',
                  onRetry: () =>
                      setState(() => _status = AppViewStatus.loading),
                  onLogin: () {},
                  onSuccess: (context) =>
                      const Center(child: Text('The content of the screen.')),
                ),
              ),
            ],
          ),
        ),
        DemoSection(
          title: 'Paginated list (AppList)',
          note:
              '60 items, 15 per page: scroll down to load more, pull down '
              'to refresh.',
          child: Container(
            height: 360,
            clipBehavior: Clip.antiAlias,
            decoration: _frame(context),
            child: AppList<int>(
              items: _items,
              itemBuilder: (context, item, index) =>
                  ListTile(title: Text('Item $item')),
              separatorBuilder: (_, _) => const AppDivider(space: 1),
              isPaginatedList: true,
              hasMore: _hasMore,
              onLoadMore: _loadMore,
              isRefreshable: true,
              onRefresh: _refresh,
            ),
          ),
        ),
      ],
    );
  }
}

// ── 21. Layout widgets ──

class LayoutWidgetsDemo extends StatefulWidget {
  const LayoutWidgetsDemo({super.key});

  @override
  State<LayoutWidgetsDemo> createState() => _LayoutWidgetsDemoState();
}

class _LayoutWidgetsDemoState extends State<LayoutWidgetsDemo> {
  final Set<String> _filters = {'Open'};
  final List<String> _tags = ['Red', 'Cotton', 'Size M'];

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    Widget box(String text) => Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      color: c.chipColor,
      child: Text(text),
    );
    return Column(
      children: [
        DemoSection(
          title: 'AppGap',
          note: 'The same widget is a height in a column and a width in a row.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              box('Column item'),
              const AppGap.md(),
              box('16 px below'),
              const AppGap.md(),
              Row(
                children: [box('Row'), const AppGap.lg(), box('24 px right')],
              ),
            ],
          ),
        ),
        DemoSection(
          title: 'AppBadge',
          child: Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const AppBadge('New'),
              const AppBadge('Paid', tone: AppBadgeTone.success),
              const AppBadge('Pending', tone: AppBadgeTone.warning),
              const AppBadge(
                'Sale',
                tone: AppBadgeTone.error,
                icon: Icons.local_offer,
              ),
              const AppBadge('Draft', tone: AppBadgeTone.neutral),
              const AppBadge('Outlined', outlined: true),
              const AppBadge.dot(),
              AppBadge.on(
                child: const Icon(Icons.notifications_outlined, size: 28),
                badge: const AppBadge.count(3),
              ),
              AppBadge.on(
                child: const Icon(Icons.mail_outline, size: 28),
                badge: const AppBadge.count(250),
              ),
            ],
          ),
        ),
        DemoSection(
          title: 'AppChip',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Filters'),
              AppGaps.verticalXs,
              Wrap(
                spacing: AppSpacing.sm,
                children: [
                  for (final String f in ['Open', 'Shipped', 'Delivered'])
                    AppChip(
                      label: f,
                      selected: _filters.contains(f),
                      onSelected: (on) => setState(
                        () => on ? _filters.add(f) : _filters.remove(f),
                      ),
                    ),
                ],
              ),
              AppGaps.verticalSm,
              const Text('Removable tags'),
              AppGaps.verticalXs,
              Wrap(
                spacing: AppSpacing.sm,
                children: [
                  for (final String t in _tags)
                    AppChip(
                      label: t,
                      onDeleted: () => setState(() => _tags.remove(t)),
                    ),
                  AppChip(
                    label: 'Reset',
                    icon: Icons.refresh_rounded,
                    onTap: () => setState(() {
                      _tags
                        ..clear()
                        ..addAll(['Red', 'Cotton', 'Size M']);
                    }),
                  ),
                ],
              ),
            ],
          ),
        ),
        DemoSection(
          title: 'AppDivider',
          child: Column(
            children: [
              const Text('Above'),
              const AppDivider(),
              const Text('Below'),
              const AppDivider(label: 'or'),
              SizedBox(
                height: 32,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Left'),
                    const AppDivider.vertical(),
                    const Text('Right'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ── 22. Images and avatars ──

class ImagesDemo extends StatelessWidget {
  const ImagesDemo({super.key});

  static const List<String> _products = [
    'https://picsum.photos/id/21/600/600',
    'https://picsum.photos/id/26/600/600',
    'https://picsum.photos/id/30/600/600',
    'https://picsum.photos/id/96/600/600',
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        DemoSection(
          title: 'Product images (AppNetworkImage)',
          note:
              'Needs internet. Pulsing box while loading, then cached on '
              'disk. Tap an image to open the viewer (zoom, rotate).',
          child: GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: AppSpacing.sm,
            crossAxisSpacing: AppSpacing.sm,
            children: [
              for (final String url in _products)
                AppNetworkImage(
                  url,
                  borderRadius: AppRadius.card,
                  viewable: true,
                ),
            ],
          ),
        ),
        DemoSection(
          title: 'Fallbacks',
          note: 'A broken URL and an empty one show the same box, never an error.',
          child: Row(
            children: [
              Expanded(
                child: AppNetworkImage(
                  'https://picsum.photos/this-does-not-exist',
                  height: 100,
                  borderRadius: AppRadius.card,
                ),
              ),
              const AppGap.sm(),
              Expanded(
                child: AppNetworkImage(
                  null,
                  height: 100,
                  borderRadius: AppRadius.card,
                ),
              ),
            ],
          ),
        ),
        DemoSection(
          title: 'Avatars (AppAvatar)',
          note:
              'Photo; initials on a color from the name (also Arabic); an '
              'icon without a name; a badge on top.',
          child: Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.md,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const AppAvatar(
                name: 'Sara Ali',
                imageUrl: 'https://picsum.photos/id/64/200/200',
                size: 72,
              ),
              const AppAvatar(name: 'Sara Ali', size: 56),
              const AppAvatar(name: 'Omar Khaled', size: 56),
              const AppAvatar(name: 'محمد أحمد', size: 56),
              const AppAvatar(size: 56),
              AppBadge.on(
                child: const AppAvatar(name: 'Lina', size: 56),
                badge: const AppBadge.dot(tone: AppBadgeTone.success),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
