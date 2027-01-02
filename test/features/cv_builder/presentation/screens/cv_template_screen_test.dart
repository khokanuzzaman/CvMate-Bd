import 'dart:ui' show Tristate;

import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/app/router/route_names.dart';
import 'package:careermatebd/core/widgets/app_buttons.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/cv_profile.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/cv_template.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/personal_info.dart';
import 'package:careermatebd/features/cv_builder/presentation/controllers/cv_builder_controller.dart';
import 'package:careermatebd/features/design_studio/data/repositories/hive_cv_layout_repository.dart';
import 'package:careermatebd/features/design_studio/domain/entities/cv_layout.dart';
import 'package:careermatebd/features/design_studio/studio_gate.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/builder_harness.dart';
import '../../../../helpers/fake_cv_repository.dart';
import '../../../../helpers/memory_cv_layout_repository.dart';

CvProfile _profile(CvTemplate template) {
  return CvProfile.empty().copyWith(
    id: 'cv-1',
    template: template,
    personalInfo: const PersonalInfo(fullName: 'Ayesha Rahman'),
  );
}

void main() {
  Future<dynamic> openPicker(
    WidgetTester tester,
    FakeCvRepository repository, {
    MemoryCvLayoutRepository? layouts,
  }) async {
    final container = await pumpBuilderApp(
      tester,
      repository: repository,
      initialLocation: RouteNames.cvPreviewPath,
      loadDraftId: 'cv-1',
      overrides: [
        if (layouts != null)
          cvLayoutRepositoryProvider.overrideWithValue(layouts),
      ],
    );
    await tester.tap(
      find.widgetWithText(SecondaryButton, AppStrings.previewTemplate),
    );
    await tester.pumpAndSettle();
    return container;
  }

  testWidgets('lists every template with an ATS badge, current one selected', (
    tester,
  ) async {
    await openPicker(tester, FakeCvRepository([_profile(CvTemplate.modern)]));

    for (final template in CvTemplate.values) {
      expect(find.text(template.label), findsWidgets, reason: template.label);
    }
    expect(
      find.text(AppStrings.templateAtsBadge),
      findsNWidgets(CvTemplate.values.length),
    );
    expect(find.text('Use Modern design'), findsOneWidget);
  });

  testWidgets('choosing a template and confirming applies it', (tester) async {
    final container = await openPicker(
      tester,
      FakeCvRepository([_profile(CvTemplate.modern)]),
    );

    await tester.tap(find.text('Minimal'));
    await tester.pumpAndSettle();
    expect(find.text('Use Minimal design'), findsOneWidget);
    // Nothing is applied until the user confirms.
    expect(
      container.read(cvBuilderControllerProvider).draft.template,
      CvTemplate.modern,
    );

    await tester.tap(find.text('Use Minimal design'));
    await tester.pumpAndSettle();

    expect(
      container.read(cvBuilderControllerProvider).draft.template,
      CvTemplate.minimal,
    );
    // Back on the preview, whose pill now shows the new template.
    expect(find.text(AppStrings.previewTitle), findsOneWidget);
    expect(find.text('Minimal'), findsOneWidget);
  });

  testWidgets('going back without confirming leaves the template alone', (
    tester,
  ) async {
    final container = await openPicker(
      tester,
      FakeCvRepository([_profile(CvTemplate.classic)]),
    );

    await tester.tap(find.text('Fresher'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.chevron_left_rounded));
    await tester.pumpAndSettle();

    expect(
      container.read(cvBuilderControllerProvider).draft.template,
      CvTemplate.classic,
    );
  });

  testWidgets('a design name gets the full card width, not a shared line', (
    tester,
  ) async {
    await openPicker(tester, FakeCvRepository([_profile(CvTemplate.modern)]));

    // Regression: the "Simple" badge beside the name cut "Professional" off.
    final name = tester.getRect(find.text(CvTemplate.professional.label));
    final badge = tester.getRect(find.text(AppStrings.templateAtsBadge).at(3));
    expect(badge.top, greaterThanOrEqualTo(name.bottom));
  });

  group('a CV with its own design', () {
    const layout = CvLayout(heading: StudioHeading.filled);
    late MemoryCvLayoutRepository layouts;

    setUp(() => layouts = MemoryCvLayoutRepository({'cv-1': layout}));

    Finder inDialog(String text) =>
        find.descendant(of: find.byType(AlertDialog), matching: find.text(text));

    testWidgets('shows "My design" first and selected, with no Simple '
        'badge', (tester) async {
      await pumpBuilderApp(
        tester,
        repository: FakeCvRepository([_profile(CvTemplate.modern)]),
        initialLocation: RouteNames.cvPreviewPath,
        loadDraftId: 'cv-1',
        overrides: [cvLayoutRepositoryProvider.overrideWithValue(layouts)],
      );
      // The preview's pill names the design in use.
      expect(find.text(AppStrings.studioMyDesign), findsOneWidget);
      expect(find.text('Modern'), findsNothing);

      await tester.tap(
        find.widgetWithText(SecondaryButton, AppStrings.previewTemplate),
      );
      await tester.pumpAndSettle();

      expect(
        find.bySemanticsLabel(AppStrings.studioMyDesign),
        findsOneWidget,
      );
      expect(
        tester
            .getSemantics(find.bySemanticsLabel(AppStrings.studioMyDesign))
            .flagsCollection
            .isSelected,
        Tristate.isTrue,
      );
      expect(
        find.widgetWithText(PrimaryButton, AppStrings.studioKeepMyDesign),
        findsOneWidget,
      );
      // Only the six standard designs are called "Simple".
      expect(
        find.text(AppStrings.templateAtsBadge),
        findsNWidgets(CvTemplate.values.length),
      );
    });

    testWidgets('picking a standard design asks first, and "Keep my design" '
        'changes nothing', (tester) async {
      final container = await openPicker(
        tester,
        FakeCvRepository([_profile(CvTemplate.modern)]),
        layouts: layouts,
      );

      await tester.tap(find.text('Classic'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Use Classic design'));
      await tester.pumpAndSettle();

      expect(
        inDialog('Use Classic instead of your own design?'),
        findsOneWidget,
      );
      await tester.tap(inDialog(AppStrings.studioKeepMyDesign));
      await tester.pumpAndSettle();

      expect(layouts.store['cv-1'], layout);
      expect(
        container.read(cvBuilderControllerProvider).draft.template,
        CvTemplate.modern,
      );
      // Still on the picker.
      expect(find.text(AppStrings.templateTitle), findsOneWidget);
    });

    testWidgets('confirming removes the own design and uses the standard '
        'one', (tester) async {
      final container = await openPicker(
        tester,
        FakeCvRepository([_profile(CvTemplate.modern)]),
        layouts: layouts,
      );

      await tester.tap(find.text('Classic'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Use Classic design'));
      await tester.pumpAndSettle();
      await tester.tap(inDialog('Use Classic'));
      await tester.pumpAndSettle();

      expect(layouts.store, isEmpty);
      expect(
        container.read(cvBuilderControllerProvider).draft.template,
        CvTemplate.classic,
      );
      // Back on the preview, whose pill now names the standard design.
      expect(find.text(AppStrings.previewTitle), findsOneWidget);
      expect(find.text('Classic'), findsOneWidget);
      expect(find.text(AppStrings.studioMyDesign), findsNothing);
    });
  });

  testWidgets('with Studio off (a release build), a layout left on the phone '
      'changes nothing: standard name, no "My design" card', (tester) async {
    await pumpBuilderApp(
      tester,
      repository: FakeCvRepository([_profile(CvTemplate.modern)]),
      initialLocation: RouteNames.cvPreviewPath,
      loadDraftId: 'cv-1',
      overrides: [
        cvLayoutRepositoryProvider.overrideWithValue(
          MemoryCvLayoutRepository({
            'cv-1': const CvLayout(
              columns: StudioColumns.sidebarLeft,
              sidebar: ['summary', 'skills', 'education'],
            ),
          }),
        ),
        studioAvailableProvider.overrideWithValue(false),
      ],
    );
    expect(find.text('Modern'), findsOneWidget);
    expect(find.text(AppStrings.studioMyDesign), findsNothing);
    expect(find.text(AppStrings.studioSideColumnDropped), findsNothing);

    await tester.tap(
      find.widgetWithText(SecondaryButton, AppStrings.previewTemplate),
    );
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.studioMyDesign), findsNothing);
    expect(find.text('Use Modern design'), findsOneWidget);
    expect(
      find.text(AppStrings.templateAtsBadge),
      findsNWidgets(CvTemplate.values.length),
    );
  });

  testWidgets('a CV without its own design has no "My design" card', (
    tester,
  ) async {
    await openPicker(tester, FakeCvRepository([_profile(CvTemplate.modern)]));

    expect(find.text(AppStrings.studioMyDesign), findsNothing);
  });
}
