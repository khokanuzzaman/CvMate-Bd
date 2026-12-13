import 'package:careermatebd/core/theme/app_colors.dart';
import 'package:careermatebd/core/theme/app_radii.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/cv_template.dart';
import 'package:material_ui/material_ui.dart';

/// The top of page 1 of a template's real PDF, shown in the template picker.
///
/// The images in assets/templates/ are rendered from `generateCvPdf` (the
/// same builder Export uses) by
/// `UPDATE_TEMPLATE_THUMBNAILS=1 flutter test test/qa/template_thumbnails_test.dart`,
/// so the picker shows each template exactly as it prints. Regenerate them
/// after changing a template's layout; template_thumbnail_test.dart fails
/// when they no longer match the builder.
class TemplateThumbnail extends StatelessWidget {
  const TemplateThumbnail({super.key, required this.template});

  final CvTemplate template;

  static const double height = 140;

  static String assetFor(CvTemplate template) =>
      'assets/templates/${template.name}.png';

  @override
  Widget build(BuildContext context) {
    // Decode at the size shown, not the asset's full 1240 px width.
    final pixelRatio = MediaQuery.devicePixelRatioOf(context);
    return ExcludeSemantics(
      child: Container(
        height: height,
        width: double.infinity,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border.all(color: AppColors.line),
          borderRadius: BorderRadius.circular(AppRadii.iconTile + 2),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final cacheWidth = constraints.maxWidth.isFinite
                ? (constraints.maxWidth * pixelRatio).ceil()
                : null;
            // One resolution per thumbnail, so load it directly instead of
            // looking up variants in the asset manifest.
            return Image(
              image: ResizeImage.resizeIfNeeded(
                cacheWidth,
                null,
                ExactAssetImage(assetFor(template)),
              ),
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              filterQuality: FilterQuality.medium,
              // Loading: the blank paper (the container) until the first
              // frame, then fade the page in.
              frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
                if (wasSynchronouslyLoaded) {
                  return child;
                }
                return AnimatedOpacity(
                  opacity: frame == null ? 0 : 1,
                  duration: const Duration(milliseconds: 150),
                  child: child,
                );
              },
              errorBuilder: (context, error, stackTrace) =>
                  const _ThumbnailUnavailable(),
            );
          },
        ),
      ),
    );
  }
}

/// Shown if a thumbnail cannot be loaded: a neutral page, so the card (and
/// its label) still works.
class _ThumbnailUnavailable extends StatelessWidget {
  const _ThumbnailUnavailable();

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: AppColors.surfaceAlt,
      child: Center(
        child: Icon(
          Icons.description_outlined,
          size: 32,
          color: AppColors.muted2,
        ),
      ),
    );
  }
}
