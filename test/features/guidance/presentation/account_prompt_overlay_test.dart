import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/features/auth/data/repositories/firebase_auth_repository_impl.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/cv_profile.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/personal_info.dart';
import 'package:careermatebd/features/guidance/presentation/widgets/coach_mark.dart';
import 'package:careermatebd/shared/services/entitlement/free_tier.dart';
import 'package:careermatebd/shared/services/guidance/guidance_store.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/builder_harness.dart';
import '../../../helpers/fake_auth_repository.dart';
import '../../../helpers/fake_cv_repository.dart';

void main() {
  testWidgets('the account sheet and a coach mark never show at once; the tip '
      'returns after "Later"', (tester) async {
    // A guest whose CV has a name and a summary, past the progress tip.
    final store = MemoryGuidanceStore({GuidanceFlag.tipProgress});
    final cv = CvProfile.empty().copyWith(
      personalInfo: const PersonalInfo(fullName: 'Ayesha Rahman'),
      professionalSummary: 'Frontend developer.',
    );
    final auth = FakeAuthRepository();
    addTearDown(auth.dispose);
    await pumpBuilderApp(
      tester,
      repository: FakeCvRepository([cv]),
      loadDraftId: cv.id,
      overrides: [
        guidanceStoreProvider.overrideWithValue(store),
        authRepositoryProvider.overrideWithValue(auth),
      ],
    );
    expect(find.byType(CoachMark), findsNothing);

    // Step 3 would show the Preview tip; the account sheet comes first.
    final chip = find.text(AppStrings.builderChipExperience);
    await tester.ensureVisible(chip);
    await tester.pumpAndSettle();
    await tester.tap(chip);
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.accountPromptTitle), findsOneWidget);
    expect(
      find.text(
        AppStrings.accountPromptFree(FreeTier.aiActions, FreeTier.exports),
      ),
      findsOneWidget,
    );
    expect(find.byType(CoachMark), findsNothing);

    await tester.tap(find.text(AppStrings.accountPromptLater));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.accountPromptTitle), findsNothing);
    expect(find.text(AppStrings.tipPreview), findsOneWidget);
  });
}
