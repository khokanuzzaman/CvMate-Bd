import 'package:careermatebd/features/onboarding/domain/entities/onboarding_answers.dart';

/// Persists whether first-run onboarding is done on this device, and the
/// optional answers given in it.
abstract class OnboardingRepository {
  Future<bool> isOnboardingSeen();

  Future<void> markOnboardingSeen();

  Future<OnboardingAnswers> loadAnswers();

  Future<void> saveAnswers(OnboardingAnswers answers);
}
