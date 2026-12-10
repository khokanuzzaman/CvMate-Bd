import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/features/onboarding/domain/entities/onboarding_answers.dart';
import 'package:flutter/material.dart';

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
  OnboardingMarket.international => AppStrings.onboardingMarketInternational,
};

IconData marketIcon(OnboardingMarket market) => switch (market) {
  OnboardingMarket.bangladesh => Icons.description_outlined,
  OnboardingMarket.gulf => Icons.home_work_outlined,
  OnboardingMarket.international => Icons.public_rounded,
};

/// The CV style a market starts with: "Bangladeshi", "Gulf", "International".
String marketStyleLabel(OnboardingMarket market) => switch (market) {
  OnboardingMarket.bangladesh => AppStrings.onboardingStyleBangladeshi,
  OnboardingMarket.gulf => AppStrings.onboardingStyleGulf,
  OnboardingMarket.international => AppStrings.onboardingStyleInternational,
};
