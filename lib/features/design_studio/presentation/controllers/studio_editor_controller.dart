import 'dart:async';

import 'package:careermatebd/features/cv_builder/domain/entities/cv_profile.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/cv_section.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/cv_template.dart';
import 'package:careermatebd/features/cv_builder/presentation/controllers/cv_builder_controller.dart';
import 'package:careermatebd/features/design_studio/data/repositories/hive_cv_layout_repository.dart';
import 'package:careermatebd/features/design_studio/domain/entities/cv_layout.dart';
import 'package:careermatebd/features/design_studio/presentation/controllers/cv_design_actions.dart';
import 'package:careermatebd/shared/services/pdf/cv_pdf_exporter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show KeepAliveLink;

/// A design as it was before a change, for undo.
typedef StudioSnapshot = ({CvLayout layout, bool hasLayout});

class StudioEditorState {
  const StudioEditorState({
    required this.cvId,
    required this.layout,
    required this.hasLayout,
    this.undoStack = const [],
    this.saveFailed = false,
  });

  final String cvId;

  /// The design on screen.
  final CvLayout layout;

  /// Whether [layout] is saved, so the CV is printed with it. False until the
  /// first change to a CV that had no design of its own.
  final bool hasLayout;
  final List<StudioSnapshot> undoStack;

  /// True when the last change could not be saved and was taken back.
  final bool saveFailed;

  bool get canUndo => undoStack.isNotEmpty;

  StudioEditorState _notSaved() => StudioEditorState(
    cvId: cvId,
    layout: layout,
    hasLayout: hasLayout,
    undoStack: undoStack,
    saveFailed: true,
  );
}

final studioEditorControllerProvider =
    AsyncNotifierProvider.autoDispose<
      StudioEditorController,
      StudioEditorState
    >(StudioEditorController.new);

/// The Design Studio editor for the CV open in the builder.
///
/// Every change is saved at once (like the builder's autosave) and can be
/// undone during this visit. A CV with no design of its own starts from a
/// one-column design close to its standard one, and nothing is saved until
/// the first change.
///
/// The preview (which prints the saved design, like an export) is told after
/// a short pause, so several quick changes print the CV once.
class StudioEditorController extends AsyncNotifier<StudioEditorState> {
  static const int maxUndo = 50;

  /// How long after the last change the preview is rebuilt.
  static const Duration previewPause = Duration(milliseconds: 300);

  Timer? _previewTimer;

  /// Keeps this controller alive while a preview update is waiting, even if
  /// the editor closes first.
  KeepAliveLink? _previewPending;

  /// Sections a new side column starts with, when the CV shows them.
  static const List<CvSectionKind> _firstSideColumn = [
    CvSectionKind.skills,
    CvSectionKind.languages,
  ];

  @override
  Future<StudioEditorState> build() async {
    ref.onDispose(() => _previewTimer?.cancel());
    final draft = ref.read(cvBuilderControllerProvider).draft;
    final saved = await ref.read(cvLayoutProvider(draft.id).future);
    return StudioEditorState(
      cvId: draft.id,
      layout: saved ?? CvLayout.fromTemplate(draft.template),
      hasLayout: saved != null,
    );
  }

  /// The CV being designed, or null once it is no longer the open CV.
  CvProfile? get _cv {
    final editing = state.value;
    final builder = ref.read(cvBuilderControllerProvider);
    if (editing == null ||
        !builder.hasActiveDraft ||
        builder.draft.id != editing.cvId) {
      return null;
    }
    return builder.draft;
  }

  /// The ids of the sections printed in the side column, top to bottom.
  List<String> get sideIds => _ids(sideColumn: true);

  /// The ids of the sections printed in the main column, top to bottom.
  List<String> get mainIds => _ids(sideColumn: false);

  List<String> _ids({required bool sideColumn}) {
    final cv = _cv;
    final layout = state.value?.layout;
    if (cv == null || layout == null) {
      return const [];
    }
    final placement = layout.place(cv.visibleSections);
    return [
      for (final section in sideColumn ? placement.sidebar : placement.main)
        section.config.id,
    ];
  }

  Future<void> setAccent(int accent) =>
      _change((l) => l.copyWith(accent: accent));

  Future<void> setHeading(StudioHeading heading) =>
      _change((l) => l.copyWith(heading: heading));

  Future<void> setHeader(StudioHeader header) =>
      _change((l) => l.copyWith(header: header));

  Future<void> setDensity(StudioDensity density) =>
      _change((l) => l.copyWith(density: density));

  Future<void> setSkills(StudioSkills skills) =>
      _change((l) => l.copyWith(skills: skills));

  /// One column, or a side column. A side column with nothing in it yet
  /// starts with the skills and the languages.
  Future<void> setColumns(StudioColumns columns) {
    return _change((layout) {
      final next = layout.copyWith(columns: columns);
      final cv = _cv;
      if (!next.hasSidebar ||
          cv == null ||
          next.place(cv.visibleSections).sidebar.isNotEmpty) {
        return next;
      }
      final first = [
        for (final section in cv.visibleSections)
          if (_firstSideColumn.contains(section.kind)) section.config.id,
      ];
      // Only the side column is written. The order of the main column is
      // left as it is, so going back to one column gives the same order as
      // before.
      return next.copyWith(
        sidebar: [...first, ...next.sidebar.where((id) => !first.contains(id))],
      );
    });
  }

  /// Takes the colour, section titles, top of page and spacing of a standard
  /// design, and keeps the columns and the order of the sections.
  Future<void> startFrom(CvTemplate template) {
    final look = CvLayout.fromTemplate(template);
    return _change(
      (layout) => layout.copyWith(
        accent: look.accent,
        heading: look.heading,
        header: look.header,
        density: look.density,
      ),
    );
  }

  /// Moves a section to the end of the other column. Only the short sections
  /// ([CvLayout.sidebarKinds]) can go to the side column.
  Future<void> moveSection(String id, {required bool toSideColumn}) {
    return _change((layout) {
      final cv = _cv;
      if (cv == null || !layout.hasSidebar) {
        return layout;
      }
      if (toSideColumn) {
        final kind = [
          for (final section in cv.visibleSections)
            if (section.config.id == id) section.kind,
        ].firstOrNull;
        if (kind == null || !CvLayout.sidebarKinds.contains(kind)) {
          return layout;
        }
      }
      final side = [...sideIds]..remove(id);
      final main = [...mainIds]..remove(id);
      (toSideColumn ? side : main).add(id);
      return _withColumns(layout, side: side, main: main);
    });
  }

  /// Moves the section at [from] to [to] (its final place) in its column.
  Future<void> reorder({
    required bool inSideColumn,
    required int from,
    required int to,
  }) {
    return _change((layout) {
      final side = [...sideIds];
      final main = [...mainIds];
      final list = inSideColumn ? side : main;
      if (from < 0 || from >= list.length) {
        return layout;
      }
      final id = list.removeAt(from);
      list.insert(to.clamp(0, list.length), id);
      return _withColumns(layout, side: side, main: main);
    });
  }

  /// [layout] with these visible sections in its columns. Ids of sections
  /// that are hidden (or gone) stay listed after them, so a section shown
  /// again comes back to its column.
  CvLayout _withColumns(
    CvLayout layout, {
    required List<String> side,
    required List<String> main,
  }) {
    final listed = {...side, ...main};
    return layout.copyWith(
      sidebar: [...side, ...layout.sidebar.where((id) => !listed.contains(id))],
      main: [...main, ...layout.main.where((id) => !listed.contains(id))],
    );
  }

  Future<void> undo() async {
    final current = state.value;
    if (current == null || !current.canUndo || _cv == null) {
      return;
    }
    final previous = current.undoStack.last;
    state = AsyncData(
      StudioEditorState(
        cvId: current.cvId,
        layout: previous.layout,
        hasLayout: previous.hasLayout,
        undoStack: current.undoStack.sublist(0, current.undoStack.length - 1),
      ),
    );
    await _persist(current, () async {
      if (previous.hasLayout) {
        await _save(current.cvId, previous.layout);
      } else {
        _cancelPreviewUpdate();
        await ref.read(cvDesignActionsProvider).remove(current.cvId);
      }
    });
  }

  /// Back to the CV's standard design.
  Future<void> removeDesign() async {
    final current = state.value;
    final cv = _cv;
    if (current == null || cv == null) {
      return;
    }
    state = AsyncData(
      StudioEditorState(
        cvId: current.cvId,
        layout: CvLayout.fromTemplate(cv.template),
        hasLayout: false,
      ),
    );
    await _persist(current, () async {
      _cancelPreviewUpdate();
      await ref.read(cvDesignActionsProvider).remove(current.cvId);
    });
  }

  /// Runs [write]. When it fails, [before] goes back on screen, marked, so a
  /// change that was not saved is never shown as saved.
  Future<void> _persist(
    StudioEditorState before,
    Future<void> Function() write,
  ) async {
    try {
      await write();
    } catch (_) {
      if (ref.mounted) {
        state = AsyncData(before._notSaved());
      }
    }
  }

  Future<void> _save(String cvId, CvLayout layout) async {
    await ref.read(cvLayoutRepositoryProvider).saveLayout(cvId, layout);
    if (!ref.mounted) {
      return;
    }
    _cancelPreviewUpdate();
    _previewPending = ref.keepAlive();
    _previewTimer = Timer(previewPause, () {
      ref.invalidate(cvLayoutProvider(cvId));
      _cancelPreviewUpdate();
    });
  }

  void _cancelPreviewUpdate() {
    _previewTimer?.cancel();
    _previewTimer = null;
    _previewPending?.close();
    _previewPending = null;
  }

  Future<void> _change(CvLayout Function(CvLayout layout) edit) async {
    final current = state.value;
    // Not after the CV was closed or deleted: nothing is written back.
    if (current == null || _cv == null) {
      return;
    }
    final next = edit(current.layout);
    if (next == current.layout) {
      return;
    }
    final undoStack = [
      ...current.undoStack,
      (layout: current.layout, hasLayout: current.hasLayout),
    ];
    state = AsyncData(
      StudioEditorState(
        cvId: current.cvId,
        layout: next,
        hasLayout: true,
        undoStack: undoStack.length > maxUndo
            ? undoStack.sublist(undoStack.length - maxUndo)
            : undoStack,
      ),
    );
    await _persist(current, () => _save(current.cvId, next));
  }
}
