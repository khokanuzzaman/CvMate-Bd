import 'package:careermatebd/features/cv_builder/domain/entities/cv_profile.dart';
import 'package:careermatebd/features/guidance/domain/cv_progress.dart';
import 'package:careermatebd/shared/services/guidance/guidance_store.dart';

/// The Home "Getting started" items, in order.
enum ChecklistItem { createCv, fillSections, tryAi, pickTemplate, exportPdf }

/// The checklist's state; [items] maps each item to done / not done.
class GettingStarted {
  const GettingStarted(this.items, {this.dismissed = false});

  final Map<ChecklistItem, bool> items;
  final bool dismissed;

  static const int sectionsGoal = 3;

  int get doneCount => items.values.where((done) => done).length;
  int get total => items.length;
  bool get allDone => doneCount == total;

  /// Home shows it until it is dismissed or everything is done.
  bool get visible => !dismissed && !allDone;

  /// The checklist, or null when this user has none: guidance off, or a
  /// user from before onboarding v2.
  static GettingStarted? of({
    required bool available,
    required Set<GuidanceFlag> done,
    required List<CvProfile> cvs,
  }) {
    if (!available || !done.contains(GuidanceFlag.checklistEligible)) {
      return null;
    }
    return GettingStarted({
      ChecklistItem.createCv: cvs.isNotEmpty,
      ChecklistItem.fillSections: cvs.any(
        (cv) => cv.filledSections >= sectionsGoal,
      ),
      ChecklistItem.tryAi: done.contains(GuidanceFlag.firstAiUsed),
      ChecklistItem.pickTemplate: done.contains(GuidanceFlag.templatePicked),
      ChecklistItem.exportPdf: done.contains(GuidanceFlag.firstExport),
    }, dismissed: done.contains(GuidanceFlag.checklistDismissed));
  }
}
