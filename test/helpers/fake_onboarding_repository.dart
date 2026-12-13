import 'package:careermatebd/features/onboarding/domain/entities/onboarding_answers.dart';
import 'package:careermatebd/features/onboarding/domain/repositories/onboarding_repository.dart';

/// In-memory [OnboardingRepository]. Flip [throwOnRead] / [throwOnWrite] to
/// simulate unavailable storage.
class FakeOnboardingRepository implements OnboardingRepository {
  FakeOnboardingRepository({
    this.seen = false,
    this.throwOnRead = false,
    this.throwOnWrite = false,
    this.answers = const OnboardingAnswers(),
  });

  bool seen;
  bool throwOnRead;
  bool throwOnWrite;
  OnboardingAnswers answers;

  @override
  Future<bool> isOnboardingSeen() async {
    if (throwOnRead) {
      throw StateError('storage unavailable');
    }
    return seen;
  }

  @override
  Future<void> markOnboardingSeen() async {
    if (throwOnWrite) {
      throw StateError('storage unavailable');
    }
    seen = true;
  }

  @override
  Future<OnboardingAnswers> loadAnswers() async {
    if (throwOnRead) {
      throw StateError('storage unavailable');
    }
    return answers;
  }

  @override
  Future<void> saveAnswers(OnboardingAnswers answers) async {
    if (throwOnWrite) {
      throw StateError('storage unavailable');
    }
    this.answers = answers;
  }
}
