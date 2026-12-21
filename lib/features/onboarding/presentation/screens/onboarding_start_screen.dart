import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/app/router/route_names.dart';
import 'package:careermatebd/core/theme/app_colors.dart';
import 'package:careermatebd/core/theme/app_radii.dart';
import 'package:careermatebd/core/theme/app_spacing.dart';
import 'package:careermatebd/core/theme/app_text_styles.dart';
import 'package:careermatebd/core/widgets/app_buttons.dart';
import 'package:careermatebd/features/auth/presentation/widgets/auth_switch_link.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/cv_template.dart';
import 'package:careermatebd/features/cv_import/presentation/screens/cv_import_screen.dart';
import 'package:careermatebd/features/onboarding/presentation/controllers/onboarding_controller.dart';
import 'package:careermatebd/features/onboarding/presentation/utils/onboarding_labels.dart';
import 'package:careermatebd/features/onboarding/presentation/widgets/onboarding_cv_illustration.dart';
import 'package:careermatebd/features/onboarding/presentation/widgets/onboarding_scaffold.dart';
import 'package:careermatebd/shared/services/analytics/analytics_params.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Last onboarding screen: "Create my first CV" (a new CV in the chosen
/// style, opened in the builder at Personal), "I already have a CV" (the
/// import flow) or "Look around first" (Home as a guest). Existing account holders can still log in from here.
class OnboardingStartScreen extends ConsumerStatefulWidget {
  const OnboardingStartScreen({super.key});

  @override
  ConsumerState<OnboardingStartScreen> createState() =>
      _OnboardingStartScreenState();
}

class _OnboardingStartScreenState extends ConsumerState<OnboardingStartScreen> {
  bool _busy = false;

  Future<void> _createFirstCv() async {
    setState(() => _busy = true);
    final error = await ref
        .read(onboardingControllerProvider.notifier)
        .createFirstCv();
    if (!mounted) {
      return;
    }
    setState(() => _busy = false);
    if (error != null) {
      // Onboarding is done either way; Home offers "Create CV" again.
      context.go(RouteNames.homePath);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    // Home underneath, so Back from the builder lands there.
    context.go(RouteNames.homePath);
    context.push(RouteNames.cvBuilderPath);
  }

  Future<void> _lookAround() async {
    setState(() => _busy = true);
    await ref
        .read(onboardingControllerProvider.notifier)
        .complete(OnboardingExit.explore);
    if (!mounted) {
      return;
    }
    context.go(RouteNames.homePath);
  }

  /// "I already have a CV": Home underneath, then the import flow (which
  /// asks a guest to sign in first).
  Future<void> _importCv() async {
    setState(() => _busy = true);
    await ref
        .read(onboardingControllerProvider.notifier)
        .complete(OnboardingExit.importCv);
    if (!mounted) {
      return;
    }
    context.go(RouteNames.homePath);
    openCvImport(context, CvImportEntry.onboarding);
  }

  Future<void> _logIn() async {
    await ref
        .read(onboardingControllerProvider.notifier)
        .complete(OnboardingExit.logIn);
    if (!mounted) {
      return;
    }
    context.push(RouteNames.loginPath);
  }

  @override
  Widget build(BuildContext context) {
    final market = ref.watch(onboardingControllerProvider).market;

    return OnboardingScaffold(
      showBack: true,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final visualHeight = (constraints.maxHeight * 0.45).clamp(
            160.0,
            320.0,
          );
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.s22,
              AppSpacing.s16,
              AppSpacing.s22,
              AppSpacing.s8,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                OnboardingCvIllustration(height: visualHeight),
                const SizedBox(height: AppSpacing.s22),
                Semantics(
                  header: true,
                  child: Text(
                    AppStrings.onboardingStartTitle,
                    style: AppTextStyles.h1,
                  ),
                ),
                const SizedBox(height: AppSpacing.s12),
                Text(
                  AppStrings.onboardingStartBody,
                  style: AppTextStyles.body.copyWith(color: AppColors.muted),
                ),
                if (market != null) ...[
                  const SizedBox(height: AppSpacing.s14),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: _StylePill(
                      label: AppStrings.onboardingStartStyle(
                        marketStyleLabel(market),
                        market.suggestedTemplate.label,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.s16),
                Text(
                  AppStrings.onboardingDeveloperNote,
                  style: AppTextStyles.bodySm.copyWith(color: AppColors.muted2),
                ),
              ],
            ),
          );
        },
      ),
      footer: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PrimaryButton(
            label: AppStrings.onboardingCreateFirstCv,
            trailingIcon: Icons.arrow_forward_rounded,
            onPressed: _busy ? null : _createFirstCv,
          ),
          const SizedBox(height: AppSpacing.s10),
          SecondaryButton(
            label: AppStrings.onboardingHaveCv,
            leadingIcon: Icons.upload_file_rounded,
            onPressed: _busy ? null : _importCv,
          ),
          TextButton(
            onPressed: _busy ? null : _lookAround,
            child: const Text(AppStrings.onboardingLookAround),
          ),
          AuthSwitchLink(
            prompt: AppStrings.authHaveAccount,
            actionLabel: AppStrings.authLogIn,
            onTap: _busy ? () {} : _logIn,
          ),
        ],
      ),
    );
  }
}

class _StylePill extends StatelessWidget {
  const _StylePill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s12,
        vertical: AppSpacing.s6,
      ),
      decoration: const BoxDecoration(
        color: AppColors.successSoft,
        borderRadius: AppRadii.pillRadius,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.check_rounded,
            size: 16,
            color: AppColors.successText,
          ),
          const SizedBox(width: AppSpacing.s6),
          Flexible(
            child: Text(
              label,
              style: AppTextStyles.bodySm.copyWith(
                color: AppColors.successText,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
