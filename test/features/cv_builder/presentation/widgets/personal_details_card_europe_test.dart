import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/cv_profile.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/cv_style.dart';
import 'package:careermatebd/features/cv_builder/presentation/controllers/cv_builder_controller.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/builder_harness.dart';
import '../../../../helpers/fake_cv_repository.dart';

void main() {
  testWidgets('Europe style: the personal form has no religion, marital status '
      'or declaration, only photo, nationality and work permit', (
    tester,
  ) async {
    final cv = CvProfile.empty().copyWith(id: 'cv-1', style: CvStyle.europe);
    final container = await pumpBuilderApp(
      tester,
      repository: FakeCvRepository([cv]),
      loadDraftId: 'cv-1',
    );

    bool shows(String label) =>
        find.text(label, skipOffstage: false).evaluate().isNotEmpty;

    expect(shows(AppStrings.personalFieldPhoto), isTrue);
    expect(shows(AppStrings.personalFieldNationality), isTrue);
    expect(shows(AppStrings.personalFieldWorkPermit), isTrue);
    for (final hidden in [
      AppStrings.personalFieldMarital,
      AppStrings.personalFieldReligion,
      AppStrings.personalFieldGender,
      AppStrings.personalFieldDob,
      AppStrings.personalFieldPassport,
      AppStrings.declarationTile,
      AppStrings.personalMoreFields,
    ]) {
      expect(shows(hidden), isFalse, reason: hidden);
    }

    // The same form in the Bangladesh style does offer them.
    container
        .read(cvBuilderControllerProvider.notifier)
        .applyStyle(CvStyle.southAsia);
    await tester.pumpAndSettle();
    expect(shows(AppStrings.personalFieldMarital), isTrue);
    expect(shows(AppStrings.declarationTile), isTrue);
    expect(shows(AppStrings.personalFieldWorkPermit), isFalse);

    await tester.pump(const Duration(seconds: 1));
  });
}
