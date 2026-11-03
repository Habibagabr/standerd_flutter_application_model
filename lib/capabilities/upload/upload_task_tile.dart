import 'package:app_upload/app_upload.dart';
import 'package:flutter/material.dart';

import '../../core/di/injection.dart';
import '../../core/error/error.dart';
import '../../core/extensions/app_themes_extension.dart';
import '../../core/extensions/localization_extension.dart';
import '../../core/theme/theme.dart';
import 'format_bytes.dart';

/// One upload: name, a progress bar with percent and size while uploading,
/// and what happened afterwards, with Retry / Dismiss where they apply.
class UploadTaskTile extends StatelessWidget {
  const UploadTaskTile({super.key, required this.task});

  final UploadTask task;

  @override
  Widget build(BuildContext context) {
    final AppThemeColors colors = context.appColors;
    final UploadController controller = getIt<UploadController>();
    final (IconData icon, Color color) = switch (task.status) {
      UploadStatus.uploading => (Icons.cloud_upload_rounded, colors.info),
      UploadStatus.completed => (Icons.cloud_done_rounded, colors.success),
      UploadStatus.failed => (Icons.error_rounded, colors.error),
      UploadStatus.cancelled => (Icons.cancel_rounded, colors.textSecondary),
      UploadStatus.interrupted => (Icons.warning_rounded, colors.warning),
    };

    return Card(
      child: Padding(
        padding: padding(all: AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(icon, color: color),
                AppGaps.horizontalSm,
                Expanded(
                  child: Text(
                    task.fileName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodyLarge(
                      color: colors.textOnCard,
                      weight: AppFontWeights.semiBold,
                    ),
                  ),
                ),
                if (task.status.isActive)
                  IconButton(
                    tooltip: context.tr.cancelUpload,
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => controller.cancel(task.id),
                  ),
              ],
            ),
            AppGaps.verticalSm,
            if (task.status.isActive) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.pill),
                child: LinearProgressIndicator(
                  value: task.progress,
                  minHeight: 8,
                  color: colors.progressColor,
                  backgroundColor: colors.progressColor.withValues(alpha: 0.15),
                ),
              ),
              AppGaps.verticalXs,
              Text(
                context.tr.uploadProgress(
                  task.percent,
                  formatBytes(task.sentBytes),
                  formatBytes(task.totalBytes),
                ),
                style: AppTextStyles.bodySmall(color: colors.textSecondary),
              ),
            ] else ...[
              Text(
                _message(context),
                style: AppTextStyles.bodySmall(color: color),
              ),
              _Actions(task: task, controller: controller),
            ],
          ],
        ),
      ),
    );
  }

  String _message(BuildContext context) => switch (task.status) {
    UploadStatus.completed =>
      '${context.tr.uploadCompleted} · ${formatBytes(task.totalBytes)}',
    UploadStatus.cancelled => context.tr.uploadCancelled,
    UploadStatus.interrupted =>
      task.canRetry
          ? context.tr.uploadInterrupted
          : '${context.tr.uploadInterrupted} ${context.tr.uploadPickAgain}',
    UploadStatus.failed => switch (task.error) {
      UploadStalledException() => context.tr.uploadStalled,
      final Object error => ErrorHandler.handle(error).message,
      null => context.tr.uploadFailed,
    },
    UploadStatus.uploading => '',
  };
}

class _Actions extends StatelessWidget {
  const _Actions({required this.task, required this.controller});

  final UploadTask task;
  final UploadController controller;

  @override
  Widget build(BuildContext context) {
    final bool canRetry =
        task.canRetry &&
        (task.status == UploadStatus.failed ||
            task.status == UploadStatus.interrupted ||
            task.status == UploadStatus.cancelled);
    return Align(
      alignment: AlignmentDirectional.centerEnd,
      child: Wrap(
        spacing: AppSpacing.sm,
        children: [
          TextButton(
            onPressed: () => controller.dismiss(task.id),
            child: Text(context.tr.dismiss),
          ),
          if (canRetry)
            FilledButton.tonalIcon(
              onPressed: () => controller.retry(task.id),
              icon: const Icon(Icons.refresh_rounded),
              label: Text(context.tr.retry),
            ),
        ],
      ),
    );
  }
}
