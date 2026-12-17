import 'package:careermatebd/features/auth/domain/entities/auth_user.dart';
import 'package:careermatebd/features/cv_builder/data/repositories/cv_repository_impl.dart';
import 'package:careermatebd/features/cv_import/data/cv_pdf_source.dart';
import 'package:careermatebd/features/cv_import/domain/cv_import_fields.dart';
import 'package:careermatebd/features/cv_import/presentation/controllers/cv_import_controller.dart';
import 'package:careermatebd/features/cv_import/presentation/controllers/cv_import_state.dart';
import 'package:careermatebd/shared/services/ai/mock_ai_career_service.dart';
import 'package:careermatebd/shared/services/analytics/analytics_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/core_flow_harness.dart';
import '../../helpers/fake_cv_repository.dart';
import 'cv_import_test_support.dart';

void main() {
  late FakePdfSource pdf;
  late FakeImportAi ai;
  late FakeCvRepository cvs;
  late RecordingAnalytics analytics;
  late ProviderContainer container;

  setUp(() {
    pdf = FakePdfSource(text: cvText);
    ai = FakeImportAi(result: importedCv());
    cvs = FakeCvRepository();
    analytics = RecordingAnalytics();
    container = ProviderContainer(
      overrides: [
        cvPdfSourceProvider.overrideWithValue(pdf),
        aiCareerServiceProvider.overrideWithValue(ai),
        cvRepositoryProvider.overrideWithValue(cvs),
        analyticsServiceProvider.overrideWithValue(analytics),
      ],
    );
    container.listen(cvImportControllerProvider, (_, _) {});
  });
  tearDown(() => container.dispose());

  CvImportController controller() =>
      container.read(cvImportControllerProvider.notifier);
  CvImportState state() => container.read(cvImportControllerProvider);

  test('a picture PDF (no usable text) stops before the AI', () async {
    pdf.text = '  \n\n 1 2 3 • • \n';

    await controller().choosePdf();

    expect(state().stage, CvImportStage.picture);
    expect(ai.texts, isEmpty);
    expect(analytics.paramsFor('cv_import_file'), [
      {'result': 'picture'},
    ]);
  });

  test('a PDF over 5 MB is refused without reading it', () async {
    pdf.sizeBytes = CvImportController.maxPdfBytes + 1;

    await controller().choosePdf();

    expect(state().stage, CvImportStage.tooLarge);
    expect(pdf.extractCalls, 0);
    expect(ai.texts, isEmpty);
  });

  test('the import is reviewed with its flags, edited and saved as a new '
      'CV', () async {
    await controller().choosePdf();

    expect(ai.texts.single, cvText);
    expect(state().stage, CvImportStage.review);
    expect(state().flags, {
      'personalInfo.desiredRole',
      'experiences.1.startDate',
    });

    // Editing a flagged field counts as checking it.
    controller().editField('personalInfo.desiredRole', 'Senior Staff Nurse');
    // Removing the first job moves the second job's flag down.
    controller().removeItem(ImportList.experiences, 0);
    expect(state().flags, {'experiences.0.startDate'});

    final id = await controller().save();

    final saved = cvs.saved(id!)!;
    expect(saved.title, 'Ayesha Rahman CV');
    expect(saved.personalInfo.desiredRole, 'Senior Staff Nurse');
    expect(saved.experiences.single.companyName, 'Clinic B');
    expect(analytics.paramsFor('cv_import_saved'), [
      {'entry': 'home'},
    ]);
  });

  test('guests and anonymous users must sign in first', () {
    expect(needsSignIn(null), isTrue);
    expect(
      needsSignIn(const AuthUser(uid: 'g', email: '', isAnonymous: true)),
      isTrue,
    );
    expect(
      needsSignIn(const AuthUser(uid: 'u', email: 'a@example.com')),
      isFalse,
    );
  });
}
