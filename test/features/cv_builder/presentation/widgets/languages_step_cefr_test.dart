import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/cv_profile.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/cv_style.dart';
import 'package:careermatebd/features/cv_builder/presentation/controllers/cv_builder_controller.dart';
import 'package:careermatebd/features/cv_builder/presentation/controllers/cv_builder_step.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/builder_harness.dart';
import '../../../../helpers/fake_cv_repository.dart';

void main() {
  testWidgets('Europe style: a language is added with a CEFR level (A1–C2)', (
    tester,
  ) async {
    final cv = CvProfile.empty().copyWith(id: 'cv-1', style: CvStyle.europe);
    final container = await pumpBuilderApp(
      tester,
      repository: FakeCvRepository([cv]),
      loadDraftId: 'cv-1',
    );

    container
        .read(cvBuilderControllerProvider.notifier)
        .goToStep(CvBuilderStep.skills.index);
    await tester.pumpAndSettle();
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.builderAddLanguage));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, AppStrings.builderLanguageNameHint),
      'German',
    );
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    for (final level in ['A1 - Beginner', 'C2 - Proficient']) {
      expect(find.text(level), findsWidgets, reason: level);
    }
    await tester.tap(find.text('C1 - Advanced').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.builderSaveLanguage));
    await tester.pumpAndSettle();

    final language = container
        .read(cvBuilderControllerProvider)
        .draft
        .languages
        .single;
    expect((language.name, language.proficiency), ('German', 'C1'));

    await tester.pump(const Duration(seconds: 1));
  });
}
