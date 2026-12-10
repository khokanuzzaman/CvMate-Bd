import 'package:careermatebd/features/cv_builder/domain/entities/cv_profile.dart';
import 'package:careermatebd/features/guidance/domain/cv_progress.dart';
import 'package:careermatebd/shared/services/guidance/guidance_store.dart';

/// The Home "Getting started" items, in order.
enum ChecklistItem { createCv, fillSections, tryAi, pickTemplate, exportPdf }

/// The checklist's state; [items] maps each item to done / not done.
class GettingStarted {
  const GettingStarted(this.items);

  final Map<ChecklistItem, bool> items;

  static const int sectionsGoal = 3;

  int get doneCount => items.values.where((done) => done).length;
  int get total => items.length;
  bool get allDone => doneCount == total;

  /// The checklist, or null when it is hidden: guidance off, a user from
  /// before onboarding v2, dismissed, or everything done.
  static GettingStarted? of({
    required bool available,
    required Set<GuidanceFlag> done,
    required List<CvProfile> cvs,
  }) {
    if (!available ||
        !done.contains(GuidanceFlag.checklistEligible) ||
        done.contains(GuidanceFlag.checklistDismissed)) {
      return null;
    }
    final state = GettingStarted({
      ChecklistItem.createCv: cvs.isNotEmpty,
      ChecklistItem.fillSections: cvs.any(
        (cv) => cv.filledSections >= sectionsGoal,
      ),
      ChecklistItem.tryAi: done.contains(GuidanceFlag.firstAiUsed),
      ChecklistItem.pickTemplate: done.contains(GuidanceFlag.templatePicked),
      ChecklistItem.exportPdf: done.contains(GuidanceFlag.firstExport),
    });
    return state.allDone ? null : state;
  }
}
