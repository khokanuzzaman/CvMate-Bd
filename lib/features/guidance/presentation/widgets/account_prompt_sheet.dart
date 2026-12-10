import 'package:careermatebd/app/constants/app_constants.dart';
import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/core/theme/app_colors.dart';
import 'package:careermatebd/core/theme/app_radii.dart';
import 'package:careermatebd/core/theme/app_spacing.dart';
import 'package:careermatebd/core/theme/app_text_styles.dart';
import 'package:careermatebd/core/widgets/app_buttons.dart';
import 'package:careermatebd/shared/services/entitlement/entitlement_service.dart';
import 'package:flutter/material.dart';

/// The soft guest sheet: back up the CV and use AI with a free account.
/// Returns true for "Create account", false for "Later" or a swipe away.
Future<bool> showAccountPromptSheet(BuildContext context) async {
  final accepted = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.card)),
    ),
    builder: (context) => const _AccountPromptSheet(),
  );
  return accepted ?? false;
}

class _AccountPromptSheet extends StatelessWidget {
  const _AccountPromptSheet();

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
                backgroundColor: AppColors.primarySoft,
                child: Icon(
                  Icons.cloud_done_outlined,
                  color: AppColors.primary,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.s14),
            Semantics(
              header: true,
              child: Text(
                AppStrings.accountPromptTitle,
                style: AppTextStyles.h2,
              ),
            ),
            const SizedBox(height: AppSpacing.s10),
            Text(
              AppStrings.accountPromptBody,
              style: AppTextStyles.body.copyWith(color: AppColors.muted),
            ),
            const SizedBox(height: AppSpacing.s12),
            Container(
              padding: const EdgeInsets.all(AppSpacing.s12),
              decoration: const BoxDecoration(
                color: AppColors.successSoft,
                borderRadius: AppRadii.inputRadius,
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle_rounded,
                    color: AppColors.successText,
                    size: 20,
                  ),
                  const SizedBox(width: AppSpacing.s10),
                  Expanded(
                    child: Text(
                      AppStrings.accountPromptFree(
                        AppConstants.freeAiActionsDisplay,
                        kFreeExportLimit,
                      ),
                      style: AppTextStyles.bodySm.copyWith(
                        color: AppColors.successText,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.s20),
            PrimaryButton(
              label: AppStrings.accountPromptCreate,
              onPressed: () => Navigator.of(context).pop(true),
            ),
            const SizedBox(height: AppSpacing.s10),
            SecondaryButton(
              label: AppStrings.accountPromptLater,
              outlineColor: AppColors.lineStrong,
              onPressed: () => Navigator.of(context).pop(false),
            ),
          ],
        ),
      ),
    );
  }
}
