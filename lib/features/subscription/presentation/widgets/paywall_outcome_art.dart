import 'dart:math' as math;

import 'package:careermatebd/core/theme/app_colors.dart';
import 'package:careermatebd/core/theme/app_shadows.dart';
import 'package:material_ui/material_ui.dart';

/// The outcome Pro sells, drawn: a CV and its matching cover letter, ready.
/// Decorative only (no semantics); the title says it in words.
class PaywallOutcomeArt extends StatelessWidget {
  const PaywallOutcomeArt({super.key});

  static const double _docWidth = 62;
  static const double _docHeight = 80;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        width: 136,
        height: 96,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // The cover letter, behind.
            Positioned(
              left: 60,
              top: 6,
              child: Transform.rotate(
                angle: 7 * math.pi / 180,
                child: const _Doc(accent: AppColors.accent, letter: true),
              ),
            ),
            // The CV, in front.
            Positioned(
              left: 14,
              top: 4,
              child: Transform.rotate(
                angle: -6 * math.pi / 180,
                child: const _Doc(accent: AppColors.primary, letter: false),
              ),
            ),
            const Positioned(right: 18, bottom: 0, child: _Done()),
          ],
        ),
      ),
    );
  }
}

class _Doc extends StatelessWidget {
  const _Doc({required this.accent, required this.letter});

  final Color accent;

  /// A letter has text lines only; a CV has a photo and a name.
  final bool letter;

  @override
  Widget build(BuildContext context) {
    Widget line(double width, {Color color = AppColors.lineStrong}) =>
        Container(
          width: width,
          height: 4,
          margin: const EdgeInsets.only(top: 5),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        );
    return Container(
      width: PaywallOutcomeArt._docWidth,
      height: PaywallOutcomeArt._docHeight,
      padding: const EdgeInsets.fromLTRB(9, 10, 9, 0),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.line),
        boxShadow: AppShadows.soft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (letter)
            line(22, color: accent)
          else
            Row(
              children: [
                Container(
                  width: 14,
                  height: 14,
                  decoration: const BoxDecoration(
                    color: AppColors.primarySoft,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 5),
                Container(
                  width: 22,
                  height: 5,
                  decoration: BoxDecoration(
                    color: accent,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ],
            ),
          const SizedBox(height: 3),
          line(44),
          line(38),
          line(44),
          line(30),
          if (letter) line(40),
        ],
      ),
    );
  }
}

class _Done extends StatelessWidget {
  const _Done();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        color: AppColors.success,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.surface, width: 3),
      ),
      child: const Icon(
        Icons.check_rounded,
        size: 16,
        color: AppColors.onPrimary,
      ),
    );
  }
}
