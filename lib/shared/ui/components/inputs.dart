import 'package:flutter/material.dart';

import '../../../core/extensions/extensions.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/app_text_field.dart';
import '../tokens/app_tone.dart';

/// One choice of [ChoicePills] or [FilterTabs]. [T] is what the screen
/// gets back: an enum, an id, a bool...
@immutable
class AppOption<T> {
  const AppOption(this.value, this.label, {this.count});

  final T value;
  final String label;

  /// A number after the label ("في الانتظار 6").
  final int? count;
}

/// The rounded pill used by the choice and filter widgets.
class _SelectablePill extends StatelessWidget {
  const _SelectablePill({
    required this.label,
    required this.selected,
    required this.onTap,
    this.count,
  });

  final String label;
  final int? count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppThemeColors colors = context.appColors;
    final ToneColors brand = AppTone.brand.colors(context);
    final Color text = selected ? brand.foreground : colors.textOnCard;

    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? brand.background : colors.cardColor,
        shape: StadiumBorder(
          side: BorderSide(
            color: selected ? brand.foreground : colors.dividerColor,
            width: selected ? AppSizes.borderThick : AppSizes.borderThin,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: padding(horizontal: AppSpacing.md, vertical: 10),
            child: Text(
              count == null ? label : '$label $count',
              style: AppTextStyles.bodyMedium(
                color: text,
                weight: selected
                    ? AppFontWeights.bold
                    : AppFontWeights.regular,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Pick one of a few answers: نعم / لا, مياه / صرف / صرف صناعي,
/// نقدي / InstaPay. Wraps onto a second line when they don't fit.
///
/// ```dart
/// ChoicePills<bool>(
///   options: const [AppOption(true, 'نعم'), AppOption(false, 'لا')],
///   selected: isInstallment,
///   onChanged: (value) => ...,
/// )
/// ```
class ChoicePills<T> extends StatelessWidget {
  const ChoicePills({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
  });

  final List<AppOption<T>> options;

  /// Null: nothing chosen yet.
  final T? selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (final AppOption<T> option in options)
          _SelectablePill(
            label: option.label,
            count: option.count,
            selected: option.value == selected,
            onTap: () => onChanged(option.value),
          ),
      ],
    );
  }
}

/// The filter row above a list (الكل · تعدي · مخالفات · مسودات ...). Scrolls
/// sideways when there are many.
class FilterTabs<T> extends StatelessWidget {
  const FilterTabs({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
  });

  final List<AppOption<T>> options;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 46,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: options.length,
        separatorBuilder: (_, _) => AppGaps.horizontalSm,
        itemBuilder: (_, index) {
          final AppOption<T> option = options[index];
          return Center(
            child: _SelectablePill(
              label: option.label,
              count: option.count,
              selected: option.value == selected,
              onTap: () => onChanged(option.value),
            ),
          );
        },
      ),
    );
  }
}

/// The search field of the lists, with the red search button at the end.
/// Built on the template's AppTextField (debounce included).
///
/// ```dart
/// AppSearchBar(
///   hint: 'ابحث في مخالفاتك برقم المخالفة أو اسم المخالف',
///   onChanged: cubit.search,        // after the user stops typing
/// )
/// ```
class AppSearchBar extends StatelessWidget {
  const AppSearchBar({
    super.key,
    required this.hint,
    this.controller,
    this.onChanged,
    this.onSearch,
    this.showButton = true,
    this.onTap,
    this.keyboardType,
  });

  final String hint;
  final TextEditingController? controller;

  /// Called once the user stops typing.
  final ValueChanged<String>? onChanged;

  /// The red button / the keyboard's search key.
  final ValueChanged<String>? onSearch;
  final bool showButton;

  /// Makes the field read-only and calls this on tap: for the home search
  /// that opens the search screen.
  final VoidCallback? onTap;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    final Widget field = AppTextField(
      controller: controller,
      hint: hint,
      readOnly: onTap != null,
      onTap: onTap,
      keyboardType: keyboardType,
      textInputAction: TextInputAction.search,
      onDebouncedChanged: onChanged,
      onSubmitted: onSearch,
      suffixIcon: showButton ? null : const Icon(Icons.search_rounded),
    );
    if (!showButton) return field;

    return Row(
      children: [
        Expanded(child: field),
        AppGaps.horizontalSm,
        SizedBox.square(
          dimension: 52,
          child: FilledButton(
            onPressed: onSearch == null
                ? null
                : () => onSearch!(controller?.text ?? ''),
            style: FilledButton.styleFrom(
              padding: EdgeInsets.zero,
              shape: RoundedRectangleBorder(borderRadius: AppRadius.control),
            ),
            child: Icon(
              Icons.search_rounded,
              semanticLabel: MaterialLocalizations.of(context).searchFieldLabel,
            ),
          ),
        ),
      ],
    );
  }
}

/// A form field with its label above ("الفرع *"), an optional tag on the
/// other side ("إجباري للنوع 1") and a helper line under it.
///
/// ```dart
/// LabeledField(
///   label: 'رقم الاشتراك',
///   isRequired: true,
///   tag: const TonePill(label: 'إجباري للأنواع 2، 3، 4', tone: AppTone.danger, size: PillSize.small),
///   helper: 'مرتبط بالقطاع',
///   child: AppTextField(...),       // or AppDropdown, ChoicePills...
/// )
/// ```
class LabeledField extends StatelessWidget {
  const LabeledField({
    super.key,
    required this.label,
    required this.child,
    this.isRequired = false,
    this.tag,
    this.helper,
    this.errorText,
  });

  final String label;
  final Widget child;
  final bool isRequired;
  final Widget? tag;
  final String? helper;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final AppThemeColors colors = context.appColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text.rich(
                TextSpan(
                  text: label,
                  children: [
                    if (isRequired)
                      TextSpan(
                        text: ' *',
                        style: TextStyle(color: colors.error),
                      ),
                  ],
                ),
                style: AppTextStyles.bodyMedium(
                  color: colors.textOnBackground,
                  weight: AppFontWeights.semiBold,
                ),
              ),
            ),
            ?tag,
          ],
        ),
        AppGaps.verticalSm,
        child,
        if (errorText ?? helper case final String note) ...[
          AppGaps.verticalXs,
          Text(
            note,
            style: AppTextStyles.bodySmall(
              color: errorText == null ? colors.textSecondary : colors.error,
            ),
          ),
        ],
      ],
    );
  }
}

/// A bordered tile that opens to show its content: "استكمال الناقص" on a
/// returned violation (1. النوع, 2. الموقع, ...).
class ExpandableStepTile extends StatelessWidget {
  const ExpandableStepTile({
    super.key,
    required this.title,
    required this.children,
    this.initiallyExpanded = false,
  });

  final String title;
  final List<Widget> children;
  final bool initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    final AppThemeColors colors = context.appColors;
    final ShapeBorder shape = RoundedRectangleBorder(
      borderRadius: AppRadius.control,
      side: BorderSide(color: colors.dividerColor),
    );
    return ExpansionTile(
      initiallyExpanded: initiallyExpanded,
      shape: shape,
      collapsedShape: shape,
      backgroundColor: colors.cardColor,
      collapsedBackgroundColor: colors.cardColor,
      iconColor: colors.textOnCard,
      collapsedIconColor: colors.textOnCard,
      childrenPadding: padding(
        left: AppSpacing.md,
        right: AppSpacing.md,
        bottom: AppSpacing.md,
      ),
      title: Text(
        title,
        style: AppTextStyles.bodyMedium(
          color: colors.textOnCard,
          weight: AppFontWeights.semiBold,
        ),
      ),
      children: children,
    );
  }
}
