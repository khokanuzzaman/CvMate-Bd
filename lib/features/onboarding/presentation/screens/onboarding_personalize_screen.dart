import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/app/router/route_names.dart';
import 'package:careermatebd/core/theme/app_colors.dart';
import 'package:careermatebd/core/theme/app_radii.dart';
import 'package:careermatebd/core/theme/app_spacing.dart';
import 'package:careermatebd/core/theme/app_text_styles.dart';
import 'package:careermatebd/core/widgets/app_buttons.dart';
import 'package:careermatebd/core/widgets/section_label.dart';
import 'package:careermatebd/core/widgets/text_scale_clamp.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/cv_template.dart';
import 'package:careermatebd/features/onboarding/domain/entities/onboarding_answers.dart';
import 'package:careermatebd/features/onboarding/presentation/controllers/onboarding_controller.dart';
import 'package:careermatebd/features/onboarding/presentation/utils/onboarding_labels.dart';
import 'package:careermatebd/features/onboarding/presentation/widgets/onboarding_choice_tile.dart';
import 'package:careermatebd/features/onboarding/presentation/widgets/onboarding_scaffold.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Personalize: goal and market, both optional. The market preselects the
/// first CV's style and template. Skip and Continue both go to Start.
class OnboardingPersonalizeScreen extends ConsumerWidget {
  const OnboardingPersonalizeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final answers = ref.watch(onboardingControllerProvider);
    final controller = ref.read(onboardingControllerProvider.notifier);
    final market = answers.market;

    return OnboardingScaffold(
      showBack: true,
      onSkip: () => _next(context, ref),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.s22,
          AppSpacing.s16,
          AppSpacing.s22,
          AppSpacing.s16,
        ),
        children: [
          Semantics(
            header: true,
            child: Text(
              AppStrings.onboardingPersonalizeTitle,
              style: AppTextStyles.h1,
            ),
          ),
          const SizedBox(height: AppSpacing.s8),
          Text(
            AppStrings.onboardingPersonalizeBody,
            style: AppTextStyles.body.copyWith(color: AppColors.muted),
          ),
          const SizedBox(height: AppSpacing.s22),
          const SectionLabel(AppStrings.onboardingGoalQuestion),
          const SizedBox(height: AppSpacing.s10),
          _TwoColumn(
            children: [
              for (final goal in OnboardingGoal.values)
                OnboardingChoiceTile(
                  icon: goalIcon(goal),
                  label: goalLabel(goal),
                  selected: answers.goal == goal,
                  onTap: () => controller.selectGoal(goal),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.s22),
          const SectionLabel(AppStrings.onboardingMarketQuestion),
          const SizedBox(height: AppSpacing.s10),
          for (final option in OnboardingMarket.values) ...[
            OnboardingChoiceTile(
              icon: marketIcon(option),
              label: marketLabel(option),
              selected: market == option,
              onTap: () => controller.selectMarket(option),
            ),
            const SizedBox(height: AppSpacing.s10),
          ],
          if (market != null) _StyleHint(market: market),
        ],
      ),
      footer: PrimaryButton(
        label: AppStrings.onboardingContinue,
        trailingIcon: Icons.arrow_forward_rounded,
        onPressed: () => _next(context, ref),
      ),
    );
  }
}

/// Skip and Continue both log the answers given so far, then go to Start.
void _next(BuildContext context, WidgetRef ref) {
  ref.read(onboardingControllerProvider.notifier).logAnswers();
  context.push(RouteNames.onboardingStartPath);
}

/// Two tiles per row; one per row at large text sizes.
class _TwoColumn extends StatelessWidget {
  const _TwoColumn({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    const spacing = AppSpacing.s10;
    final columns = isLargeText(context) ? 1 : 2;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final child in children) SizedBox(width: width, child: child),
          ],
        );
      },
    );
  }
}

class _StyleHint extends StatelessWidget {
  const _StyleHint({required this.market});

  final OnboardingMarket market;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s14),
      decoration: const BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: AppRadii.inputRadius,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline_rounded, color: AppColors.primary),
          const SizedBox(width: AppSpacing.s10),
          Expanded(
            child: Text(
              AppStrings.onboardingMarketHint(
                marketStyleLabel(market),
                market.suggestedTemplate.label,
              ),
              style: AppTextStyles.bodySm.copyWith(
                color: AppColors.primaryDeep,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
