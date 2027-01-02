import 'package:careermatebd/features/cv_builder/data/repositories/cv_repository_impl.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/cv_profile.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/cv_template.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/personal_info.dart';
import 'package:careermatebd/features/cv_builder/presentation/controllers/cv_builder_controller.dart';
import 'package:careermatebd/features/design_studio/data/repositories/hive_cv_layout_repository.dart';
import 'package:careermatebd/features/design_studio/domain/entities/cv_layout.dart';
import 'package:careermatebd/features/design_studio/presentation/controllers/studio_editor_controller.dart';
import 'package:careermatebd/shared/services/pdf/cv_pdf_exporter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_cv_repository.dart';
import '../../helpers/memory_cv_layout_repository.dart';

final _cv = CvProfile.empty().copyWith(
  id: 'cv-1',
  template: CvTemplate.classic,
  personalInfo: const PersonalInfo(fullName: 'Ayesha Rahman'),
);

const _saved = CvLayout(
  accent: 0x1F3A5F,
  columns: StudioColumns.sidebarLeft,
  sidebar: ['skills'],
  main: ['summary', 'experience'],
);

void main() {
  late MemoryCvLayoutRepository layouts;
  late ProviderContainer container;

  /// Stands in for the editor screen, which keeps the controller alive.
  late ProviderSubscription<Object?> screen;

  Future<StudioEditorController> open([CvLayout? saved]) async {
    layouts = MemoryCvLayoutRepository({'cv-1': ?saved});
    container = ProviderContainer(
      overrides: [
        cvRepositoryProvider.overrideWithValue(FakeCvRepository([_cv])),
        cvLayoutRepositoryProvider.overrideWithValue(layouts),
      ],
    );
    addTearDown(container.dispose);
    await container
        .read(cvBuilderControllerProvider.notifier)
        .loadDraft('cv-1');
    screen = container.listen(studioEditorControllerProvider, (_, _) {});
    await container.read(studioEditorControllerProvider.future);
    return container.read(studioEditorControllerProvider.notifier);
  }

  StudioEditorState state() =>
      container.read(studioEditorControllerProvider).requireValue;

  test(
    'a CV with no design starts with one column and saves nothing',
    () async {
      await open();

      expect(state().layout, CvLayout.fromTemplate(CvTemplate.classic));
      expect(state().layout.columns, StudioColumns.single);
      expect(state().hasLayout, isFalse);
      expect(state().canUndo, isFalse);
      expect(layouts.store, isEmpty);
    },
  );

  test('a change is saved, and undoing back to the start of a CV that had '
      'no design removes it again', () async {
    final editor = await open();

    await editor.setHeading(StudioHeading.filled);
    expect(layouts.store['cv-1']?.heading, StudioHeading.filled);
    expect(state().hasLayout, isTrue);

    await editor.undo();
    expect(layouts.store, isEmpty);
    expect(state().layout, CvLayout.fromTemplate(CvTemplate.classic));
    expect(state().hasLayout, isFalse);
    expect(state().canUndo, isFalse);
  });

  test('undo restores and saves the previous design', () async {
    final editor = await open(_saved);

    await editor.setAccent(0x0F766E);
    await editor.setDensity(StudioDensity.roomy);
    await editor.undo();

    expect(state().layout, _saved.copyWith(accent: 0x0F766E));
    expect(layouts.store['cv-1'], _saved.copyWith(accent: 0x0F766E));
  });

  test('choosing the same value again is not a change', () async {
    final editor = await open(_saved);

    await editor.setAccent(_saved.accent);

    expect(state().canUndo, isFalse);
    expect(layouts.saveCount, 0);
  });

  test('picking a side column for the first time puts skills and languages '
      'in it', () async {
    final editor = await open();

    await editor.setColumns(StudioColumns.sidebarRight);

    expect(state().layout.columns, StudioColumns.sidebarRight);
    expect(state().layout.sidebar, ['skills', 'languages']);
  });

  test('only short sections can move to the side column', () async {
    final editor = await open(_saved);

    await editor.moveSection('experience', toSideColumn: true);
    expect(state().layout, _saved);

    await editor.moveSection('education', toSideColumn: true);
    expect(state().layout.sidebar, ['skills', 'education']);
    expect(state().layout.main, isNot(contains('education')));

    await editor.moveSection('skills', toSideColumn: false);
    expect(state().layout.sidebar, ['education']);
    expect(state().layout.main.last, 'skills');
  });

  test('reorder moves a section within its column', () async {
    final editor = await open(_saved);
    final before = container
        .read(studioEditorControllerProvider.notifier)
        .mainIds;

    await editor.reorder(inSideColumn: false, from: 0, to: 1);

    expect(state().layout.main.take(2), [before[1], before[0]]);
  });

  test('"Start from" changes the look and keeps the columns and the '
      'section order', () async {
    final editor = await open(_saved);

    await editor.startFrom(CvTemplate.modern);

    final look = CvLayout.fromTemplate(CvTemplate.modern);
    expect(state().layout.header, look.header);
    expect(state().layout.heading, look.heading);
    expect(state().layout.accent, look.accent);
    expect(state().layout.columns, _saved.columns);
    expect(state().layout.sidebar, _saved.sidebar);
    expect(state().layout.main, _saved.main);
  });

  test('removing the design deletes the layout', () async {
    final editor = await open(_saved);

    await editor.removeDesign();

    expect(layouts.store, isEmpty);
    expect(state().hasLayout, isFalse);
  });

  test('nothing is written back once another CV is open', () async {
    final editor = await open(_saved);
    container.invalidate(cvBuilderControllerProvider); // no CV open

    await editor.setAccent(0x0F766E);

    expect(layouts.store['cv-1'], _saved);
  });

  test('quick changes in a row tell the preview once, with the last '
      'one', () async {
    final editor = await open(_saved);
    final seen = <CvLayout?>[];
    container.listen(cvLayoutProvider('cv-1'), (_, next) {
      if (next.hasValue && !next.isLoading) {
        seen.add(next.value);
      }
    });
    await container.read(cvLayoutProvider('cv-1').future);
    seen.clear();

    await editor.setAccent(0x0F766E);
    await editor.setHeading(StudioHeading.plain);
    await editor.setDensity(StudioDensity.compact);
    expect(seen, isEmpty);

    await Future<void>.delayed(
      StudioEditorController.previewPause + const Duration(milliseconds: 100),
    );
    expect(seen, [layouts.store['cv-1']]);
    expect(seen.single?.density, StudioDensity.compact);
  });

  test('the editor is let go once it is closed and the preview was '
      'told', () async {
    final editor = await open(_saved);
    await editor.setAccent(0x0F766E);
    await editor.setHeading(StudioHeading.plain);

    final told = <CvLayout?>[];
    container.listen(cvLayoutProvider('cv-1'), (_, next) {
      if (next.hasValue && !next.isLoading) {
        told.add(next.value);
      }
    });
    await container.read(cvLayoutProvider('cv-1').future);
    told.clear();

    await editor.setDensity(StudioDensity.roomy);
    screen.close(); // the editor screen closes before the pause is over
    await Future<void>.delayed(
      StudioEditorController.previewPause + const Duration(milliseconds: 100),
    );

    // The preview was still told about the last change...
    expect(told.single?.density, StudioDensity.roomy);
    // ...and only then was the editor let go.
    expect(container.exists(studioEditorControllerProvider), isFalse);
  });

  test('trying a side column and going back to one column keeps the order '
      'of the sections', () async {
    final editor = await open();
    final before = editor.mainIds;

    await editor.setColumns(StudioColumns.sidebarLeft);
    await editor.setColumns(StudioColumns.single);

    expect(editor.mainIds, before);
    expect(editor.sideIds, isEmpty);
  });

  test('a change that cannot be saved is taken back, not shown as '
      'saved', () async {
    final editor = await open(_saved);
    layouts.failWrites = true;

    await editor.setAccent(0x0F766E);

    expect(state().layout, _saved);
    expect(state().canUndo, isFalse);
    expect(state().saveFailed, isTrue);
    expect(layouts.store['cv-1'], _saved);
  });
}
