import 'package:careermatebd/features/cv_builder/domain/entities/cv_style.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/cv_template.dart';

/// Why the user is here (Personalize, optional).
enum OnboardingGoal {
  firstJob,
  betterJob,
  jobAbroad,
  exploring;

  static OnboardingGoal? tryParse(Object? raw) {
    for (final value in values) {
      if (value.name == raw) {
        return value;
      }
    }
    return null;
  }
}

/// Where the user is applying (Personalize, optional). It picks the first
/// CV's market style and a suggested template.
enum OnboardingMarket {
  bangladesh,
  gulf,
  europe,
  other;

  /// Reads a stored answer. Answers saved before Europe existed say
  /// `international`, which is now [other]: same style, same template, so
  /// existing users keep their choice.
  static OnboardingMarket? tryParse(Object? raw) {
    if (raw == 'international') {
      return other;
    }
    for (final value in values) {
      if (value.name == raw) {
        return value;
      }
    }
    return null;
  }

  CvStyle get cvStyle => switch (this) {
    OnboardingMarket.bangladesh => CvStyle.southAsia,
    OnboardingMarket.gulf => CvStyle.gulf,
    OnboardingMarket.europe => CvStyle.europe,
    OnboardingMarket.other => CvStyle.international,
  };

  /// Classic suits the photo-and-declaration layout common in Bangladesh,
  /// Professional the formal Gulf CV, Europe the Europass-style one, Minimal
  /// the keyword-first CV for everywhere else.
  CvTemplate get suggestedTemplate => switch (this) {
    OnboardingMarket.bangladesh => CvTemplate.classic,
    OnboardingMarket.gulf => CvTemplate.professional,
    OnboardingMarket.europe => CvTemplate.europe,
    OnboardingMarket.other => CvTemplate.minimal,
  };
}

/// The two optional onboarding answers. Both null when skipped.
class OnboardingAnswers {
  const OnboardingAnswers({this.goal, this.market});

  final OnboardingGoal? goal;
  final OnboardingMarket? market;

  OnboardingAnswers copyWith({
    OnboardingGoal? goal,
    OnboardingMarket? market,
    bool clearGoal = false,
    bool clearMarket = false,
  }) {
    return OnboardingAnswers(
      goal: clearGoal ? null : (goal ?? this.goal),
      market: clearMarket ? null : (market ?? this.market),
    );
  }
}
