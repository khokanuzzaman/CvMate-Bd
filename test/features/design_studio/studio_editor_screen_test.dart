import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/app/router/route_names.dart';
import 'package:careermatebd/features/cv_builder/data/repositories/cv_repository_impl.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/cv_profile.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/cv_section.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/cv_template.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/experience_info.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/language_info.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/personal_info.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/skill_info.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/training_info.dart';
import 'package:careermatebd/features/cv_builder/presentation/controllers/cv_builder_controller.dart';
import 'package:careermatebd/features/cv_builder/presentation/widgets/cv_pdf_pages_view.dart';
import 'package:careermatebd/features/design_studio/data/repositories/hive_cv_layout_repository.dart';
import 'package:careermatebd/features/design_studio/domain/entities/cv_layout.dart';
import 'package:careermatebd/features/design_studio/presentation/screens/studio_editor_screen.dart';
import 'package:careermatebd/features/design_studio/studio_gate.dart';
import 'package:careermatebd/shared/services/pdf/cv_pdf_rasterizer.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/builder_harness.dart';
import '../../helpers/fake_cv_repository.dart';
import '../../helpers/memory_cv_layout_repository.dart';
import '../../helpers/preview_pages.dart';

/// Training is hidden; every other section here is shown.
final _cv = CvProfile.empty().copyWith(
  id: 'cv-1',
  template: CvTemplate.classic,
  personalInfo: const PersonalInfo(
    fullName: 'Ayesha Rahman',
    desiredRole: 'Staff Nurse',
    email: 'ayesha@email.com',
  ),
  professionalSummary: 'Nurse with five years of ward experience.',
  experiences: [
    ExperienceInfo.empty(
      id: 'x',
    ).copyWith(jobTitle: 'Staff Nurse', companyName: 'City Hospital'),
  ],
  skills: [SkillInfo.empty(id: 's').copyWith(name: 'Patient care')],
  languages: [LanguageInfo.empty(id: 'l').copyWith(name: 'Bangla')],
  trainings: [TrainingInfo.empty(id: 't').copyWith(title: 'BLS')],
  sectionLayout: [
    for (final kind in CvSectionLayout.standardOrder)
      SectionConfig.builtIn(kind, visible: kind != CvSectionKind.training),
  ],
);

const _sideColumn = CvLayout(
  columns: StudioColumns.sidebarLeft,
  sidebar: ['skills'],
);

const _pause = Duration(milliseconds: 350);

/// A screen tall enough to build every row of the Layout tab at once: its
/// lists build only the rows on screen.
const _tall = Size(390, 2400);

void main() {
  late MemoryCvLayoutRepository layouts;

  Future<ProviderContainer> openEditor(
    WidgetTester tester, {
    CvLayout? saved,
    Size size = const Size(390, 844),
    double textScale = 1,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    layouts = MemoryCvLayoutRepository({'cv-1': ?saved});
    final container = ProviderContainer(
      overrides: [
        cvRepositoryProvider.overrideWithValue(FakeCvRepository([_cv])),
        cvLayoutRepositoryProvider.overrideWithValue(layouts),
        cvPdfRasterizerProvider.overrideWithValue(const BlankPdfRasterizer()),
      ],
    );
    addTearDown(container.dispose);
    await container
        .read(cvBuilderControllerProvider.notifier)
        .loadDraft('cv-1');

    final router = GoRouter(
      initialLocation: '/editor',
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) =>
              const Scaffold(body: Center(child: Text('preview-page'))),
          routes: [
            GoRoute(
              path: 'editor',
              builder: (context, state) => const StudioEditorScreen(),
            ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          routerConfig: router,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return container;
  }

  Future<void> tapAndWait(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pump(_pause);
    await tester.pumpAndSettle();
  }

  Future<void> openLayoutTab(WidgetTester tester) =>
      tapAndWait(tester, find.text(AppStrings.studioTabLayout));

  testWidgets('shows the CV preview and the look choices', (tester) async {
    await openEditor(tester);

    expect(find.byType(CvPdfPagesView), findsOneWidget);
    for (final title in [
      AppStrings.studioStartFrom,
      AppStrings.studioColour,
      AppStrings.studioSectionTitles,
      AppStrings.studioTopOfPage,
      AppStrings.studioSpacing,
    ]) {
      expect(find.text(title.toUpperCase()), findsOneWidget, reason: title);
    }
    // Nothing is saved by opening the editor.
    expect(layouts.store, isEmpty);
  });

  testWidgets('a look choice is saved, and Undo takes it back', (tester) async {
    await openEditor(tester, saved: const CvLayout());

    expect(find.byTooltip(AppStrings.studioUndo), findsNothing);
    await tapAndWait(tester, find.text(AppStrings.studioHeadingFilled));
    expect(layouts.store['cv-1']?.heading, StudioHeading.filled);

    await tapAndWait(tester, find.byTooltip(AppStrings.studioUndo));
    expect(layouts.store['cv-1'], const CvLayout());
    expect(find.byTooltip(AppStrings.studioUndo), findsNothing);
  });

  testWidgets('"Start from" gives a CV the look of a standard design in one '
      'tap', (tester) async {
    await openEditor(tester);

    await tapAndWait(
      tester,
      find.bySemanticsLabel(AppStrings.studioStartFromLabel('Modern')),
    );

    final look = CvLayout.fromTemplate(CvTemplate.modern);
    expect(layouts.store['cv-1']?.header, look.header);
    expect(layouts.store['cv-1']?.heading, look.heading);
    expect(layouts.store['cv-1']?.columns, StudioColumns.single);
  });

  testWidgets('a side column shows the plain note, one column hides it', (
    tester,
  ) async {
    await openEditor(tester);
    await openLayoutTab(tester);
    const note =
        'Good for sending to a person. For online application forms, use one '
        'column.';
    expect(find.text(note), findsNothing);

    await tapAndWait(tester, find.text(AppStrings.studioSideLeft));
    expect(layouts.store['cv-1']?.columns, StudioColumns.sidebarLeft);
    expect(find.text(note), findsOneWidget);

    await tapAndWait(tester, find.text(AppStrings.studioOneColumn));
    expect(find.text(note), findsNothing);
  });

  testWidgets('lists the shown sections by column, not the hidden ones, and '
      'moves a short section across', (tester) async {
    await openEditor(tester, saved: _sideColumn, size: _tall);
    await openLayoutTab(tester);

    expect(find.text(AppStrings.previewSkills), findsOneWidget);
    expect(find.text(AppStrings.previewExperience), findsOneWidget);
    expect(find.text(AppStrings.previewTraining), findsNothing);
    // Experience stays in the main column: it has no button to move it.
    expect(
      find.byTooltip(AppStrings.studioMoveToSide(AppStrings.previewExperience)),
      findsNothing,
    );

    await tapAndWait(
      tester,
      find.byTooltip(AppStrings.studioMoveToSide(AppStrings.previewLanguages)),
    );
    expect(layouts.store['cv-1']?.sidebar, ['skills', 'languages']);
  });

  testWidgets('uses the app\'s plain words: no "template", "sidebar", '
      '"density" or "ATS" anywhere', (tester) async {
    await openEditor(tester, saved: _sideColumn, size: _tall);

    Iterable<String> words() => tester
        .widgetList<Text>(find.byType(Text, skipOffstage: false))
        .map((text) => text.data ?? text.textSpan?.toPlainText() ?? '');
    final seen = [...words()];
    await openLayoutTab(tester);
    seen.addAll(words());

    expect(seen, isNotEmpty);
    for (final text in seen) {
      final lower = text.toLowerCase();
      for (final banned in ['template', 'sidebar', 'density']) {
        expect(lower, isNot(contains(banned)), reason: text);
      }
      expect(text, isNot(contains('ATS')), reason: text);
    }
  });

  testWidgets('fits a small phone at the largest text size, on both tabs', (
    tester,
  ) async {
    await openEditor(
      tester,
      saved: _sideColumn,
      size: const Size(320, 568),
      textScale: 1.5,
    );
    expect(tester.takeException(), isNull);

    await openLayoutTab(tester);
    expect(tester.takeException(), isNull);
    await tester.scrollUntilVisible(
      find.text(AppStrings.studioRemove),
      200,
      scrollable: find
          .descendant(
            of: find.byKey(StudioEditorScreen.controlsKey),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('dragging a section to the edge scrolls the choices, so it '
      'can be moved any distance in one go', (tester) async {
    await openEditor(tester, saved: _sideColumn, size: const Size(320, 568));
    await openLayoutTab(tester);
    final scrollable = find
        .descendant(
          of: find.byKey(StudioEditorScreen.controlsKey),
          matching: find.byType(Scrollable),
        )
        .first;
    // The first section of the main column.
    final handle = find.descendant(
      of: find.byKey(const ValueKey('summary')),
      matching: find.byIcon(Icons.drag_indicator_rounded),
    );
    await tester.scrollUntilVisible(handle, 100, scrollable: scrollable);
    await tester.pumpAndSettle();
    final position = tester.state<ScrollableState>(scrollable).position;
    final before = position.pixels;
    expect(position.maxScrollExtent, greaterThan(before + 100));

    final panel = tester.getRect(find.byKey(StudioEditorScreen.controlsKey));
    final drag = await tester.startGesture(tester.getCenter(handle));
    await tester.pump(const Duration(milliseconds: 100));
    await drag.moveTo(Offset(panel.center.dx, panel.bottom - 4));
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    final after = position.pixels;
    await drag.up();
    await tester.pump(_pause);
    await tester.pumpAndSettle();

    expect(after, greaterThan(before + 50));
  });

  testWidgets('"Remove my design" asks first, then goes back to the '
      'standard design', (tester) async {
    await openEditor(tester, saved: _sideColumn, size: _tall);
    await openLayoutTab(tester);

    await tapAndWait(tester, find.text(AppStrings.studioRemove));
    expect(find.text(AppStrings.studioRemoveTitle), findsOneWidget);
    await tester.tap(find.text(AppStrings.studioRemoveConfirm));
    await tester.pumpAndSettle();

    expect(layouts.store, isEmpty);
    expect(find.text('preview-page'), findsOneWidget);
  });

  group('the way in from the preview', () {
    Future<void> openMenu(WidgetTester tester, {required bool studio}) async {
      await pumpBuilderApp(
        tester,
        repository: FakeCvRepository([_cv]),
        initialLocation: RouteNames.cvPreviewPath,
        loadDraftId: 'cv-1',
        overrides: [studioAvailableProvider.overrideWithValue(studio)],
      );
      await tester.tap(find.byTooltip(AppStrings.previewMoreOptions));
      await tester.pumpAndSettle();
    }

    testWidgets('is in the menu while Studio is on', (tester) async {
      await openMenu(tester, studio: true);
      expect(find.text(AppStrings.studioDebugEntry), findsOneWidget);
    });

    testWidgets('is not there when Studio is off', (tester) async {
      await openMenu(tester, studio: false);
      expect(find.text(AppStrings.studioDebugEntry), findsNothing);
      expect(find.text(AppStrings.previewPrint), findsOneWidget);
    });
  });
}
