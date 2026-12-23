import 'package:flutter/material.dart';

import '../../../core/extensions/extensions.dart';
import '../../../core/theme/theme.dart';
import '../tokens/app_tone.dart';
import 'buttons.dart';
import 'pills.dart';

const double _tileSize = 88;

/// A photo square with its caption at the bottom ("صورة 1", "المحضر").
/// Without [image] it is the grey placeholder.
class PhotoTile extends StatelessWidget {
  const PhotoTile({super.key, required this.caption, this.image, this.onTap});

  final String caption;

  /// Any image: FileImage for a photo just taken, a network one later.
  final ImageProvider? image;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final AppThemeColors colors = context.appColors;
    return SizedBox.square(
      dimension: _tileSize,
      child: Material(
        color: colors.buttonDisabledColor,
        borderRadius: AppRadius.card,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (image != null) Image(image: image!, fit: BoxFit.cover),
              PositionedDirectional(
                start: AppSpacing.sm,
                bottom: AppSpacing.xs,
                end: AppSpacing.sm,
                child: Text(
                  caption,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodySmall(
                    color: image == null
                        ? colors.textSecondary
                        : AppPalette.white,
                  ).copyWith(fontSize: 11),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The dashed red "التقاط" square that opens the camera.
class CaptureTile extends StatelessWidget {
  const CaptureTile({super.key, required this.onTap, this.label});

  final VoidCallback onTap;

  /// Defaults to "التقاط".
  final String? label;

  @override
  Widget build(BuildContext context) {
    final Color red = AppTone.brand.solid(context);
    return SizedBox.square(
      dimension: _tileSize,
      child: CustomPaint(
        foregroundPainter: DashedBorderPainter(color: red, radius: AppRadius.lg),
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.card,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.photo_camera_outlined, color: red),
              AppGaps.verticalXs,
              Text(
                label ?? context.tr.capturePhoto,
                style: AppTextStyles.bodySmall(color: red),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Photos in a row (wrapping) followed by the capture tile, with an
/// optional note under them ("من الكاميرا مباشرة، وعليها ختم التاريخ...").
class PhotoStrip extends StatelessWidget {
  const PhotoStrip({
    super.key,
    required this.photos,
    this.onCapture,
    this.note,
  });

  final List<PhotoTile> photos;

  /// Hides the capture tile when null (view-only).
  final VoidCallback? onCapture;
  final String? note;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            ...photos,
            if (onCapture != null) CaptureTile(onTap: onCapture!),
          ],
        ),
        if (note != null) ...[
          AppGaps.verticalXs,
          Text(
            note!,
            style: AppTextStyles.bodySmall(
              color: context.appColors.textSecondary,
            ),
          ),
        ],
      ],
    );
  }
}

/// A required document: its name, then a camera button, or a "تم" pill
/// once captured.
class DocumentRequirementRow extends StatelessWidget {
  const DocumentRequirementRow({
    super.key,
    required this.label,
    required this.isDone,
    this.isRequired = true,
    this.onCapture,
  });

  final String label;
  final bool isDone;
  final bool isRequired;
  final VoidCallback? onCapture;

  @override
  Widget build(BuildContext context) {
    final AppThemeColors colors = context.appColors;
    return Container(
      padding: padding(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      decoration: BoxDecoration(
        borderRadius: AppRadius.control,
        border: Border.all(color: colors.dividerColor),
      ),
      child: Row(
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
              style: AppTextStyles.bodyMedium(color: colors.textOnCard),
            ),
          ),
          if (isDone)
            TonePill(label: context.tr.done, tone: AppTone.success)
          else
            IconButton.outlined(
              onPressed: onCapture,
              icon: Icon(
                Icons.photo_camera_outlined,
                color: AppTone.brand.solid(context),
              ),
              tooltip: context.tr.capturePhoto,
            ),
        ],
      ),
    );
  }
}

/// The dashed "وقّع هنا" box with "مسح" and "رفض التوقيع" under it.
///
/// UI only: put the drawing pad (e.g. the `signature` package) in [pad]
/// when the signing task is built; until then the placeholder text shows.
class SignatureBox extends StatelessWidget {
  const SignatureBox({
    super.key,
    this.pad,
    this.onClear,
    this.onRefuse,
    this.height = 140,
  });

  final Widget? pad;
  final VoidCallback? onClear;
  final VoidCallback? onRefuse;
  final double height;

  @override
  Widget build(BuildContext context) {
    final AppThemeColors colors = context.appColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: height,
          child: CustomPaint(
            foregroundPainter: DashedBorderPainter(
              color: colors.borderColor,
              radius: AppRadius.lg,
            ),
            child:
                pad ??
                Center(
                  child: Text(
                    context.tr.signHere,
                    style: AppTextStyles.bodyMedium(color: colors.hintText),
                  ),
                ),
          ),
        ),
        AppGaps.verticalSm,
        Wrap(
          spacing: AppSpacing.sm,
          children: [
            AppButton(
              label: context.tr.clearSignature,
              variant: AppButtonVariant.subtle,
              onPressed: onClear,
            ),
            AppButton(
              label: context.tr.refuseSignature,
              variant: AppButtonVariant.subtle,
              onPressed: onRefuse,
            ),
          ],
        ),
      ],
    );
  }
}

/// "الموقع الجغرافي": the point and its accuracy, with "تحديث".
class GeoLocationCard extends StatelessWidget {
  const GeoLocationCard({
    super.key,
    this.latitude,
    this.longitude,
    this.accuracyMeters,
    this.onRefresh,
  });

  final double? latitude;
  final double? longitude;
  final double? accuracyMeters;
  final VoidCallback? onRefresh;

  @override
  Widget build(BuildContext context) {
    final AppThemeColors colors = context.appColors;
    final bool hasPoint = latitude != null && longitude != null;
    final String text = !hasPoint
        ? '—'
        : [
            '${latitude!.toStringAsFixed(4)}, ${longitude!.toStringAsFixed(4)}',
            if (accuracyMeters != null)
              context.tr.geoAccuracy(accuracyMeters!.round()),
          ].join(' · ');

    return Container(
      padding: padding(all: AppSpacing.md),
      decoration: BoxDecoration(
        color: colors.cardColor,
        borderRadius: AppRadius.card,
        border: Border.all(color: colors.dividerColor),
      ),
      child: Row(
        children: [
          Icon(Icons.location_on_outlined, color: AppTone.brand.solid(context)),
          AppGaps.horizontalSm,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.tr.geoLocation,
                  style: AppTextStyles.bodyMedium(
                    color: colors.textOnCard,
                    weight: AppFontWeights.bold,
                  ),
                ),
                // Coordinates read left-to-right even in Arabic.
                Text(
                  text,
                  textDirection: TextDirection.ltr,
                  style: AppTextStyles.bodySmall(color: colors.textSecondary),
                ),
              ],
            ),
          ),
          AppButton(
            label: context.tr.refresh,
            variant: AppButtonVariant.subtle,
            onPressed: onRefresh,
          ),
        ],
      ),
    );
  }
}
