import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/core/theme/app_colors.dart';
import 'package:careermatebd/core/theme/app_radii.dart';
import 'package:careermatebd/core/theme/app_spacing.dart';
import 'package:careermatebd/core/theme/app_text_styles.dart';
import 'package:careermatebd/core/widgets/app_buttons.dart';
import 'package:careermatebd/core/widgets/job_match_change.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/tailor_match.dart';
import 'package:material_ui/material_ui.dart';

/// What the user picked on the first-export sheet.
enum FirstExportChoice { share, tailor }

/// "Your CV is ready", once, after the first successful export: Share, or
/// "Tailor it to a job post next". Null when closed. For a tailored CV,
/// [tailorMatch] adds its job match before and after.
Future<FirstExportChoice?> showFirstExportSheet(
  BuildContext context, {
  TailorMatch? tailorMatch,
}) {
  return showModalBottomSheet<FirstExportChoice>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.card)),
    ),
    builder: (context) => _FirstExportSheet(tailorMatch: tailorMatch),
  );
}

class _FirstExportSheet extends StatelessWidget {
  const _FirstExportSheet({this.tailorMatch});

  final TailorMatch? tailorMatch;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.s22,
          AppSpacing.s22,
          AppSpacing.s22,
          AppSpacing.s16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Align(
              alignment: Alignment.centerLeft,
              child: CircleAvatar(
                radius: 24,
                backgroundColor: AppColors.successSoft,
                child: Icon(Icons.check_rounded, color: AppColors.successText),
              ),
            ),
            const SizedBox(height: AppSpacing.s14),
            Semantics(
              header: true,
              child: Text(AppStrings.firstExportTitle, style: AppTextStyles.h2),
            ),
            const SizedBox(height: AppSpacing.s10),
            Text(
              AppStrings.firstExportBody,
              style: AppTextStyles.body.copyWith(color: AppColors.muted),
            ),
            if (tailorMatch case final match?) ...[
              const SizedBox(height: AppSpacing.s14),
              JobMatchChange(
                before: match.before,
                after: match.after,
                animate: true,
              ),
            ],
            const SizedBox(height: AppSpacing.s20),
            PrimaryButton(
              label: AppStrings.firstExportShare,
              leadingIcon: Icons.ios_share_rounded,
              onPressed: () =>
                  Navigator.of(context).pop(FirstExportChoice.share),
            ),
            const SizedBox(height: AppSpacing.s6),
            TextButton(
              onPressed: () =>
                  Navigator.of(context).pop(FirstExportChoice.tailor),
              style: TextButton.styleFrom(
                minimumSize: const Size.fromHeight(AppSpacing.minTouchTarget),
              ),
              child: Text(
                AppStrings.firstExportTailor,
                style: AppTextStyles.body.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
