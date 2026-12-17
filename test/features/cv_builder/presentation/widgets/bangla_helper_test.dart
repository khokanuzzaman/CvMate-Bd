import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/cv_profile.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/cv_style.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/builder_harness.dart';
import '../../../../helpers/fake_cv_repository.dart';

Future<void> _openBuilder(WidgetTester tester, CvStyle style) async {
  await pumpBuilderApp(
    tester,
    repository: FakeCvRepository([
      CvProfile.empty().copyWith(id: 'cv-1', title: 'CV', style: style),
    ]),
    loadDraftId: 'cv-1',
  );
}

void main() {
  testWidgets('the Bangla helper shows when the market is Bangladesh', (
    tester,
  ) async {
    await _openBuilder(tester, CvStyle.southAsia);

    expect(find.text(AppStrings.banglaHelperJobTitle), findsOneWidget);
  });

  testWidgets('the Bangla helper is hidden for other markets', (tester) async {
    await _openBuilder(tester, CvStyle.gulf);
    expect(find.text(AppStrings.banglaHelperJobTitle), findsNothing);

    await _openBuilder(tester, CvStyle.international);
    expect(find.text(AppStrings.banglaHelperJobTitle), findsNothing);
  });
}
