import 'package:careermatebd/features/cv_builder/domain/entities/cv_style.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/cv_template.dart';
import 'package:careermatebd/features/onboarding/data/datasources/onboarding_local_data_source.dart';
import 'package:careermatebd/features/onboarding/data/repositories/onboarding_repository_impl.dart';
import 'package:careermatebd/features/onboarding/domain/entities/onboarding_answers.dart';
import 'package:careermatebd/shared/services/analytics/analytics_params.dart';
import 'package:flutter_test/flutter_test.dart';

/// What an older install has on disk.
class _StoredMarket extends OnboardingLocalDataSource {
  const _StoredMarket(this.market);

  final String market;

  @override
  Future<({String? goal, String? market})> readAnswers() async =>
      (goal: 'first_job', market: market);
}

void main() {
  test('onboarding offers Bangladesh, Gulf, Europe and Other countries', () {
    expect(OnboardingMarket.values.map((m) => m.name), [
      'bangladesh',
      'gulf',
      'europe',
      'other',
    ]);
    expect(OnboardingMarket.europe.cvStyle, CvStyle.europe);
    expect(OnboardingMarket.europe.suggestedTemplate, CvTemplate.europe);
    // Every market has a matching analytics wire value.
    expect(MarketProperty.values.map((m) => m.wire), [
      for (final market in OnboardingMarket.values) market.name,
    ]);
  });

  test('a stored "international" answer now reads as Other countries and '
      'keeps the same style and template', () async {
    expect(OnboardingMarket.tryParse('international'), OnboardingMarket.other);
    expect(OnboardingMarket.other.cvStyle, CvStyle.international);
    expect(OnboardingMarket.other.suggestedTemplate, CvTemplate.minimal);
    // The values stored before Europe existed still read as they did.
    expect(
      OnboardingMarket.tryParse('bangladesh'),
      OnboardingMarket.bangladesh,
    );
    expect(OnboardingMarket.tryParse('gulf'), OnboardingMarket.gulf);
    expect(OnboardingMarket.tryParse('nonsense'), isNull);

    final answers = await const OnboardingRepositoryImpl(
      _StoredMarket('international'),
    ).loadAnswers();
    expect(answers.market, OnboardingMarket.other);
  });
}
