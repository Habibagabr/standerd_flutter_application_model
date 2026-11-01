import 'package:flutter/material.dart';

import '../../../../core/extensions/localization_extension.dart';
import '../../../../core/extensions/app_themes_extension.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';

/// Try-out of the core widgets: a searchable dropdown and two bottom sheets,
/// one short and one taller than the screen.
class CoreWidgetsDemo extends StatefulWidget {
  const CoreWidgetsDemo({super.key});

  @override
  State<CoreWidgetsDemo> createState() => _CoreWidgetsDemoState();
}

class _CoreWidgetsDemoState extends State<CoreWidgetsDemo> {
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
  AppViewStatus _status = AppViewStatus.empty;

  Future<void> _openDialog() async {
    final bool saved = await showAppDialog(
      context: context,
      icon: Icons.save_outlined,
      title: context.tr.dialogTitle,
      body: Text(context.tr.dialogBody),
      // Stands in for an API call: the OK button spins for a second.
      onOk: () => Future<void>.delayed(const Duration(seconds: 1)),
    );
    if (!mounted) return;
    saved
        ? context.showSuccessSnackBar(context.tr.demoSuccessMessage)
        : context.showErrorSnackBar(context.tr.demoErrorMessage);
  }

  void _openShortSheet() => showAppBottomSheet<void>(
    context: context,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(context.tr.shortSheetBody, style: context.textStyles.bodyLarge),
        AppGaps.verticalLg,
        ElevatedButton(
          onPressed: () => Navigator.pop(context),
          child: Text(context.tr.close),
        ),
      ],
    ),
  );

  void _openLongSheet() => showAppBottomSheet<void>(
    context: context,
    child: Column(
      children: [
        for (int i = 1; i <= 40; i++)
          ListTile(title: Text(context.tr.itemNumber(i))),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppDropdown<String>(
          label: context.tr.country,
          hint: context.tr.typeToSearch,
          prefixIcon: Icons.public_rounded,
          items: _countries,
          value: _country,
          onChanged: (value) => setState(() => _country = value),
        ),
        AppGaps.verticalMd,
        OutlinedButton(
          onPressed: _openShortSheet,
          child: Text(context.tr.openShortSheet),
        ),
        AppGaps.verticalSm,
        OutlinedButton(
          onPressed: _openLongSheet,
          child: Text(context.tr.openLongSheet),
        ),
        AppGaps.verticalLg,
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () =>
                    context.showSuccessSnackBar(context.tr.demoSuccessMessage),
                child: Text(context.tr.showSuccess),
              ),
            ),
            AppGaps.horizontalSm,
            Expanded(
              child: OutlinedButton(
                onPressed: () =>
                    context.showErrorSnackBar(context.tr.demoErrorMessage),
                child: Text(context.tr.showError),
              ),
            ),
          ],
        ),
        AppGaps.verticalSm,
        OutlinedButton(
          onPressed: _openDialog,
          child: Text(context.tr.openDialog),
        ),
        AppGaps.verticalLg,
        AppDropdown<AppViewStatus>(
          label: context.tr.screenStates,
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
          height: 360,
          decoration: BoxDecoration(
            border: Border.all(color: context.appColors.dividerColor),
            borderRadius: AppRadius.card,
          ),
          child: AppStateBuilder(
            status: _status,
            loadingMessage: context.tr.loading,
            onRetry: () => setState(() => _status = AppViewStatus.loading),
            onLogin: () {},
            onSuccess: (context) =>
                Center(child: Text(context.tr.demoSuccessMessage)),
          ),
        ),
      ],
    );
  }
}
