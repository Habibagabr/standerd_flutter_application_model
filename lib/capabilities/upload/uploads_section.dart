import 'package:app_upload/app_upload.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/di/injection.dart';
import '../../core/extensions/app_themes_extension.dart';
import '../../core/extensions/localization_extension.dart';
import '../../core/theme/theme.dart';
import 'upload_task_tile.dart';

/// An "Upload files" button (several at once, plus [actions]) and the list
/// of uploads with
/// their progress.
class UploadsSection extends StatelessWidget {
  const UploadsSection({super.key, this.actions = const []});

  /// More buttons next to "Upload files", e.g. one that takes a photo
  /// and passes it to `UploadController.upload`.
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final UploadController uploads = getIt<UploadController>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          context.tr.uploads,
          style: AppTextStyles.headlineSmall(
            color: context.appColors.textOnBackground,
          ),
        ),
        AppGaps.verticalSm,
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            FilledButton.icon(
              onPressed: uploads.pickAndUpload,
              icon: const Icon(Icons.upload_file_rounded),
              label: Text(context.tr.uploadFile),
            ),
            ...actions,
          ],
        ),
        AppGaps.verticalSm,
        BlocBuilder<UploadController, List<UploadTask>>(
          bloc: uploads,
          builder: (context, tasks) => tasks.isEmpty
              ? Text(
                  context.tr.noUploads,
                  style: AppTextStyles.bodySmall(
                    color: context.appColors.textSecondary,
                  ),
                )
              : Column(
                  children: [
                    for (final task in tasks)
                      UploadTaskTile(key: ValueKey(task.id), task: task),
                  ],
                ),
        ),
      ],
    );
  }
}
