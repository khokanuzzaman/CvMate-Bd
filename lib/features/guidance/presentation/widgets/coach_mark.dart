import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/core/theme/app_colors.dart';
import 'package:careermatebd/core/theme/app_radii.dart';
import 'package:careermatebd/core/theme/app_spacing.dart';
import 'package:careermatebd/core/theme/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

/// Where a [CoachMark]'s arrow points from its bubble.
enum CoachArrow { upLeft, upRight, downRight }

/// A one-time tip bubble, laid out inline next to what it explains (never
/// floating over the pinned buttons). "Got it" dismisses it. Announced to
/// screen readers when it appears.
class CoachMark extends StatefulWidget {
  const CoachMark({
    super.key,
    required this.text,
    required this.arrow,
    required this.onDismiss,
    this.onShown,
  });

  final String text;
  final CoachArrow arrow;
  final VoidCallback onDismiss;

  /// Once, the first time this tip is built.
  final VoidCallback? onShown;

  @override
  State<CoachMark> createState() => _CoachMarkState();
}

class _CoachMarkState extends State<CoachMark> {
  @override
  void initState() {
    super.initState();
    widget.onShown?.call();
  }

  @override
  Widget build(BuildContext context) {
    final arrow = Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s22),
      child: Align(
        alignment: widget.arrow == CoachArrow.upLeft
            ? Alignment.centerLeft
            : Alignment.centerRight,
        child: CustomPaint(
          size: const Size(16, 8),
          painter: _ArrowPainter(up: widget.arrow != CoachArrow.downRight),
        ),
      ),
    );

    final bubble = Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s14,
        AppSpacing.s10,
        AppSpacing.s4,
        AppSpacing.s10,
      ),
      decoration: const BoxDecoration(
        color: AppColors.primaryDeep,
        borderRadius: AppRadii.inputRadius,
      ),
      child: Row(
        children: [
          const Icon(
            Icons.lightbulb_outline_rounded,
            size: 20,
            color: AppColors.accent,
          ),
          const SizedBox(width: AppSpacing.s10),
          Expanded(
            child: Text(
              widget.text,
              style: AppTextStyles.bodySm.copyWith(
                color: AppColors.onPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          TextButton(
            onPressed: widget.onDismiss,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.onPrimary,
              minimumSize: const Size(
                AppSpacing.minTouchTarget,
                AppSpacing.minTouchTarget,
              ),
            ),
            child: Semantics(
              label: AppStrings.tipDismiss,
              excludeSemantics: true,
              child: Text(
                AppStrings.tipGotIt,
                style: AppTextStyles.bodySm.copyWith(
                  color: AppColors.accent,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
    );

    final up = widget.arrow != CoachArrow.downRight;
    return Semantics(
      container: true,
      liveRegion: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: up ? [arrow, bubble] : [bubble, arrow],
      ),
    );
  }
}

class _ArrowPainter extends CustomPainter {
  const _ArrowPainter({required this.up});

  final bool up;

  @override
  void paint(Canvas canvas, Size size) {
    final path = up
        ? (Path()
            ..moveTo(0, size.height)
            ..lineTo(size.width / 2, 0)
            ..lineTo(size.width, size.height))
        : (Path()
            ..moveTo(0, 0)
            ..lineTo(size.width / 2, size.height)
            ..lineTo(size.width, 0));
    canvas.drawPath(path..close(), Paint()..color = AppColors.primaryDeep);
  }

  @override
  bool shouldRepaint(_ArrowPainter oldDelegate) => oldDelegate.up != up;
}
