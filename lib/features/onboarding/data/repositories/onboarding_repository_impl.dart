import 'package:careermatebd/features/onboarding/data/datasources/onboarding_local_data_source.dart';
import 'package:careermatebd/features/onboarding/domain/entities/onboarding_answers.dart';
import 'package:careermatebd/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final onboardingRepositoryProvider = Provider<OnboardingRepository>((ref) {
  return OnboardingRepositoryImpl(ref.watch(onboardingLocalDataSourceProvider));
});

class OnboardingRepositoryImpl implements OnboardingRepository {
  const OnboardingRepositoryImpl(this._localDataSource);

  final OnboardingLocalDataSource _localDataSource;

  @override
  Future<bool> isOnboardingSeen() => _localDataSource.isSeen();

  @override
  Future<void> markOnboardingSeen() => _localDataSource.markSeen();

  @override
  Future<OnboardingAnswers> loadAnswers() async {
    final raw = await _localDataSource.readAnswers();
    return OnboardingAnswers(
      goal: OnboardingGoal.tryParse(raw.goal),
      market: OnboardingMarket.tryParse(raw.market),
    );
  }

  @override
  Future<void> saveAnswers(OnboardingAnswers answers) => _localDataSource
      .writeAnswers(goal: answers.goal?.name, market: answers.market?.name);
}
