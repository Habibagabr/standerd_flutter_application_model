import 'package:flutter/material.dart';

import '../core/config/env_config.dart';
import '../core/di/injection.dart';
import '../core/extensions/app_themes_extension.dart';
import '../core/theme/theme.dart';
import '../core/widgets/widgets.dart';
import 'showcase_modules.dart';

/// The showcase home: one bar per module of the project. Tapping a bar
/// opens it in place with every feature of that module, working for real.
class ShowcaseHome extends StatefulWidget {
  const ShowcaseHome({super.key});

  @override
  State<ShowcaseHome> createState() => _ShowcaseHomeState();
}

class _ShowcaseHomeState extends State<ShowcaseHome> {
  String _query = '';

  List<ShowcaseModule> get _visible {
    final String q = _query.trim().toLowerCase();
    if (q.isEmpty) return showcaseModules;
    return showcaseModules
        .where(
          (m) =>
              m.name.toLowerCase().contains(q) ||
              m.summary.toLowerCase().contains(q) ||
              '${m.number}' == q,
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final List<ShowcaseModule> modules = _visible;
    return Scaffold(
      appBar: AppBar(title: const Text('Project modules')),
      body: ListView(
        padding: screenPadding(),
        children: [
          const _Summary(),
          AppGaps.verticalMd,
          AppTextField(
            hint: 'Search modules',
            prefixIcon: Icons.search_rounded,
            onChanged: (value) => setState(() => _query = value),
          ),
          AppGaps.verticalMd,
          for (final ShowcaseGroup group in ShowcaseGroup.values)
            if (modules.any((m) => m.group == group)) ...[
              _GroupHeader(group),
              for (final ShowcaseModule m in modules.where(
                (m) => m.group == group,
              ))
                ModuleBar(m, key: ValueKey(m.number)),
              AppGaps.verticalMd,
            ],
          if (modules.isEmpty) const AppStateView(type: NoResultsState()),
        ],
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary();

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final EnvConfig env = getIt<EnvConfig>();
    return Card(
      color: colors.buttonColor,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${showcaseModules.length} modules done',
              style: AppTextStyles.headlineSmall(color: colors.textOnButton),
            ),
            AppGaps.verticalXs,
            Text(
              'Tap a module to open all its features and try them. '
              'Environment: ${env.environment.name}.',
              style: AppTextStyles.bodyMedium(color: colors.textOnButton),
            ),
          ],
        ),
      ),
    );
  }
}

class _GroupHeader extends StatelessWidget {
  const _GroupHeader(this.group);

  final ShowcaseGroup group;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          Icon(group.icon, size: 20, color: colors.buttonColor),
          AppGaps.horizontalSm,
          Text(
            group.title,
            style: AppTextStyles.bodyLarge(
              color: colors.textOnBackground,
              weight: AppFontWeights.bold,
            ),
          ),
        ],
      ),
    );
  }
}

/// One module: a bar that opens to show all its features. The features
/// are built only while the bar is open.
class ModuleBar extends StatelessWidget {
  const ModuleBar(this.module, {super.key});

  final ShowcaseModule module;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        shape: const Border(),
        collapsedShape: const Border(),
        leading: CircleAvatar(
          backgroundColor: colors.buttonColor.withValues(alpha: 0.12),
          child: Icon(module.icon, color: colors.buttonColor),
        ),
        title: Text('${module.number}. ${module.name}'),
        subtitle: Text(module.summary),
        childrenPadding: const EdgeInsets.fromLTRB(
          AppSpacing.sm,
          0,
          AppSpacing.sm,
          AppSpacing.sm,
        ),
        expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
        children: [Builder(builder: module.demo)],
      ),
    );
  }
}
