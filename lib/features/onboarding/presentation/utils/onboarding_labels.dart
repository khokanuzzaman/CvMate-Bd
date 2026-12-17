import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/features/cv_builder/presentation/utils/style_labels.dart';
import 'package:careermatebd/features/onboarding/domain/entities/onboarding_answers.dart';
import 'package:material_ui/material_ui.dart';

String goalLabel(OnboardingGoal goal) => switch (goal) {
  OnboardingGoal.firstJob => AppStrings.onboardingGoalFirstJob,
  OnboardingGoal.betterJob => AppStrings.onboardingGoalBetterJob,
  OnboardingGoal.jobAbroad => AppStrings.onboardingGoalAbroad,
  OnboardingGoal.exploring => AppStrings.onboardingGoalExploring,
};

IconData goalIcon(OnboardingGoal goal) => switch (goal) {
  OnboardingGoal.firstJob => Icons.school_outlined,
  OnboardingGoal.betterJob => Icons.trending_up_rounded,
  OnboardingGoal.jobAbroad => Icons.flight_takeoff_rounded,
  OnboardingGoal.exploring => Icons.explore_outlined,
};

String marketLabel(OnboardingMarket market) => switch (market) {
  OnboardingMarket.bangladesh => AppStrings.onboardingMarketBangladesh,
  OnboardingMarket.gulf => AppStrings.onboardingMarketGulf,
  OnboardingMarket.europe => AppStrings.onboardingMarketEurope,
  OnboardingMarket.other => AppStrings.onboardingMarketOther,
};

IconData marketIcon(OnboardingMarket market) => switch (market) {
  OnboardingMarket.bangladesh => Icons.description_outlined,
  OnboardingMarket.gulf => Icons.home_work_outlined,
  OnboardingMarket.europe => Icons.euro_rounded,
  OnboardingMarket.other => Icons.public_rounded,
};

/// The CV style a market starts with, named as the builder names it
/// ("South Asia", "Gulf", "International").
String marketStyleLabel(OnboardingMarket market) =>
    styleShortName(market.cvStyle);
