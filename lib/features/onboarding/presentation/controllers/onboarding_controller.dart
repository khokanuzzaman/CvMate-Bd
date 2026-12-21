import 'dart:async';

import 'package:careermatebd/features/cv_builder/domain/entities/cv_style.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/cv_template.dart';
import 'package:careermatebd/features/cv_builder/presentation/controllers/cv_builder_controller.dart';
import 'package:careermatebd/features/onboarding/data/repositories/onboarding_repository_impl.dart';
import 'package:careermatebd/features/onboarding/domain/entities/onboarding_answers.dart';
import 'package:careermatebd/features/onboarding/presentation/controllers/first_session_provider.dart';
import 'package:careermatebd/features/onboarding/presentation/controllers/onboarding_seen_controller.dart';
import 'package:careermatebd/shared/services/analytics/analytics_events.dart';
import 'package:careermatebd/shared/services/analytics/analytics_service.dart';
import 'package:careermatebd/shared/services/guidance/guidance_controller.dart';
import 'package:careermatebd/shared/services/guidance/guidance_store.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// How the user left onboarding.
enum OnboardingExit { createCv, explore, logIn, importCv }

/// The onboarding answers while the flow is open, and what happens when it
/// ends: answers saved (Hive + analytics user properties), the completed flag
/// set, and for "Create my first CV" a new CV in the chosen style.
final onboardingControllerProvider =
    NotifierProvider<OnboardingController, OnboardingAnswers>(
      OnboardingController.new,
    );

class OnboardingController extends Notifier<OnboardingAnswers> {
  @override
  OnboardingAnswers build() => const OnboardingAnswers();

  /// Tapping the selected goal again clears it (the question is optional).
  void selectGoal(OnboardingGoal goal) {
    state = state.goal == goal
        ? state.copyWith(clearGoal: true)
        : state.copyWith(goal: goal);
  }

  void selectMarket(OnboardingMarket market) {
    state = state.market == market
        ? state.copyWith(clearMarket: true)
        : state.copyWith(market: market);
  }

  /// The style and template "Create my first CV" will use.
  CvStyle get starterStyle => state.market?.cvStyle ?? CvStyle.international;

  CvTemplate? get starterTemplate => state.market?.suggestedTemplate;

  /// `onboarding_goal` / `onboarding_market` for the questions answered.
  void logAnswers() {
    final analytics = ref.read(analyticsServiceProvider);
    if (state.goal case final goal?) {
      unawaited(
        analytics.log(
          AnalyticsEvent.onboardingGoal(GoalProperty.values.byName(goal.name)),
        ),
      );
    }
    if (state.market case final market?) {
      unawaited(
        analytics.log(
          AnalyticsEvent.onboardingMarket(
            MarketProperty.values.byName(market.name),
          ),
        ),
      );
    }
  }

  /// Ends onboarding. Never throws: storage and analytics are best-effort.
  Future<void> complete(OnboardingExit exit) async {
    final answers = state;
    _logComplete(exit);
    unawaited(
      ref
          .read(analyticsServiceProvider)
          .setOnboardingAnswers(
            goal: switch (answers.goal) {
              final goal? => GoalProperty.values.byName(goal.name),
              null => null,
            },
            market: switch (answers.market) {
              final market? => MarketProperty.values.byName(market.name),
              null => null,
            },
          ),
    );
    try {
      await ref.read(onboardingRepositoryProvider).saveAnswers(answers);
    } catch (_) {
      // Best-effort: the answers only tune defaults.
    }
    ref.read(firstSessionProvider.notifier).markFirst();
    ref
        .read(guidanceControllerProvider.notifier)
        .markOnce(GuidanceFlag.checklistEligible);
    await ref.read(onboardingSeenControllerProvider.notifier).markSeen();
  }

  /// "Create my first CV": completes onboarding, then starts a new CV with
  /// the chosen market style and suggested template. Returns the error
  /// message when the CV could not be created.
  Future<String?> createFirstCv() async {
    await complete(OnboardingExit.createCv);
    final builder = ref.read(cvBuilderControllerProvider.notifier);
    await builder.startNewDraft();
    final error = ref.read(cvBuilderControllerProvider).errorMessage;
    if (error != null) {
      return error;
    }
    builder.applyStarterPreset(starterStyle, template: starterTemplate);
    return null;
  }

  void _logComplete(OnboardingExit exit) {
    final path = switch (exit) {
      OnboardingExit.createCv => OnboardingPath.create,
      OnboardingExit.explore => OnboardingPath.explore,
      OnboardingExit.logIn => OnboardingPath.logIn,
      OnboardingExit.importCv => OnboardingPath.importCv,
    };
    unawaited(
      ref
          .read(analyticsServiceProvider)
          .log(AnalyticsEvent.onboardingComplete(path)),
    );
  }
}
