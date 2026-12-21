import 'package:careermatebd/features/cv_builder/data/repositories/cv_repository_impl.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/tailor_match.dart';
import 'package:careermatebd/features/tailoring/presentation/controllers/tailoring_controller.dart';
import 'package:careermatebd/shared/models/ai/ai_models.dart';
import 'package:careermatebd/shared/services/ai/mock_ai_career_service.dart';
import 'package:careermatebd/shared/services/analytics/analytics_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/core_flow_harness.dart';
import '../../../../helpers/design_cv.dart';
import '../../../../helpers/fake_ai_career_service.dart';
import '../../../../helpers/fake_cv_repository.dart';

const _jobPost =
    'We are hiring a Frontend Developer to build accessible, performant '
    'interfaces with React, JavaScript, TypeScript, Next.js, REST API and Git. '
    'Experience with CI/CD, design systems and Agile teams is a plus.';

class _Setup {
  _Setup(this.ai) {
    container = ProviderContainer(
      overrides: [
        cvRepositoryProvider.overrideWithValue(repository),
        aiCareerServiceProvider.overrideWithValue(ai),
        analyticsServiceProvider.overrideWithValue(analytics),
      ],
    );
  }

  final FakeAiCareerService ai;
  final repository = FakeCvRepository([designCv()]);
  final analytics = RecordingAnalytics();
  late final ProviderContainer container;

  TailoringController get controller =>
      container.read(tailoringControllerProvider.notifier);

  Future<void> tailor() async {
    await controller.initialize();
    controller.updateJobPost(jobPostText: _jobPost);
    await controller.analyze();
    await controller.tailor();
  }
}

void main() {
  test('a rise is shown with the keywords gained, saved with the CV and '
      'logged as tailor_result', () async {
    final setup = _Setup(FakeAiCareerService());
    addTearDown(setup.container.dispose);
    await setup.tailor();

    final before = setup.container
        .read(tailoringControllerProvider)
        .matchReport!;
    final outcome = setup.controller.tailorOutcome()!;

    expect(outcome.match.before, before.matchPercentage);
    expect(outcome.improved, isTrue);
    expect(outcome.gainedKeywords, isNotEmpty);
    expect(
      outcome.gainedKeywords.toSet().intersection(
        before.matchedKeywords.toSet(),
      ),
      isEmpty,
      reason: 'a keyword the CV already matched is not "gained"',
    );

    expect(setup.analytics.paramsFor('tailor_result').single, {
      'before': outcome.match.before,
      'after': outcome.match.after,
    });

    final saved = await setup.controller.saveAsTailoredCopy();
    expect(saved!.tailorMatch, outcome.match);
  });

  test('no rise is reported as it is, with what is still missing and the '
      'same numbers in the event and the saved CV', () async {
    final cv = designCv();
    final ai = FakeAiCareerService()
      // The CV's own summary back, no new skills, no rewrites.
      ..tailorSuggestion = CvTailoringSuggestion(
        tailoredSummary: cv.professionalSummary,
        emphasizedSkills: const [],
        rewrittenBullets: const [],
        language: AiOutputLanguage.english,
      );
    final setup = _Setup(ai);
    addTearDown(setup.container.dispose);
    await setup.tailor();

    final before = setup.container
        .read(tailoringControllerProvider)
        .matchReport!;
    final outcome = setup.controller.tailorOutcome()!;

    expect(outcome.improved, isFalse);
    expect(outcome.match.after, outcome.match.before);
    expect(outcome.gainedKeywords, isEmpty);
    expect(outcome.stillMissing, before.missingKeywords);
    expect(outcome.stillMissing, isNotEmpty);

    expect(setup.analytics.paramsFor('tailor_result').single, {
      'before': before.matchPercentage,
      'after': before.matchPercentage,
    });
    final saved = await setup.controller.saveAsTailoredCopy();
    expect(
      saved!.tailorMatch,
      TailorMatch(
        before: before.matchPercentage,
        after: before.matchPercentage,
      ),
    );
  });
}
