import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/app/router/route_names.dart';
import 'package:careermatebd/features/auth/data/repositories/firebase_auth_repository_impl.dart';
import 'package:careermatebd/features/cv_builder/data/repositories/cv_repository_impl.dart';
import 'package:careermatebd/features/cv_import/data/cv_pdf_source.dart';
import 'package:careermatebd/features/cv_import/presentation/controllers/cv_import_controller.dart';
import 'package:careermatebd/features/cv_import/presentation/screens/cv_import_screen.dart';
import 'package:careermatebd/shared/services/ai/mock_ai_career_service.dart';
import 'package:careermatebd/shared/services/analytics/analytics_params.dart';
import 'package:careermatebd/shared/services/analytics/analytics_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/core_flow_harness.dart';
import '../../helpers/fake_auth_repository.dart';
import '../../helpers/fake_cv_repository.dart';
import '../../helpers/routed_screen_harness.dart';
import 'cv_import_test_support.dart';

void main() {
  late FakeImportAi ai;
  late RecordingAnalytics analytics;

  setUp(() {
    ai = FakeImportAi(result: importedCv());
    analytics = RecordingAnalytics();
  });

  Future<void> pumpImport(WidgetTester tester, List<Override> extra) async {
    await pumpRoutedScreen(
      tester,
      path: RouteNames.cvImportPath,
      screen: const CvImportScreen(entry: CvImportEntry.cvList),
      surface: const Size(390, 3200),
      overrides: [
        cvPdfSourceProvider.overrideWithValue(FakePdfSource(text: cvText)),
        aiCareerServiceProvider.overrideWithValue(ai),
        cvRepositoryProvider.overrideWithValue(FakeCvRepository()),
        analyticsServiceProvider.overrideWithValue(analytics),
        ...extra,
      ],
    );
  }

  testWidgets('a guest is asked to sign in and cannot pick a PDF', (
    tester,
  ) async {
    final auth = FakeAuthRepository(); // nobody signed in
    addTearDown(auth.dispose);
    await pumpImport(tester, [authRepositoryProvider.overrideWithValue(auth)]);

    expect(find.text(AppStrings.importCvSignInTitle), findsOneWidget);
    expect(find.text(AppStrings.importCvChoose), findsNothing);

    await tester.tap(find.text(AppStrings.importCvLogIn));
    await tester.pumpAndSettle();
    expect(find.text(placeholderFor(RouteNames.loginPath)), findsOneWidget);
    expect(analytics.paramsFor('cv_import_start'), [
      {'entry': 'cv_list', 'account': 'guest'},
    ]);
    expect(ai.texts, isEmpty);
  });

  testWidgets('low-confidence fields are highlighted until edited', (
    tester,
  ) async {
    await pumpImport(tester, [
      cvImportNeedsSignInProvider.overrideWithValue(false),
    ]);

    await tester.tap(find.text(AppStrings.importCvChoose));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.importCvReviewTitle), findsOneWidget);
    expect(find.text(AppStrings.importCvReviewFlags(2)), findsOneWidget);
    expect(find.text(AppStrings.importCvCheckThis), findsNWidgets(2));

    await tester.enterText(
      find.descendant(
        of: find.byKey(const ValueKey('personal.desiredRole')),
        matching: find.byType(EditableText),
      ),
      'Senior Staff Nurse',
    );
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.importCvCheckThis), findsOneWidget);
    expect(find.text(AppStrings.importCvReviewFlags(1)), findsOneWidget);
  });
}
