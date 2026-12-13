import 'dart:async';

import 'package:careermatebd/features/cv_builder/domain/entities/cv_profile.dart';
import 'package:careermatebd/features/cv_builder/presentation/controllers/cv_library_controller.dart';
import 'package:careermatebd/features/guidance/domain/getting_started.dart';
import 'package:careermatebd/shared/services/analytics/analytics_events.dart';
import 'package:careermatebd/shared/services/analytics/analytics_service.dart';
import 'package:careermatebd/shared/services/guidance/guidance_controller.dart';
import 'package:careermatebd/shared/services/guidance/guidance_store.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// This user's checklist, hidden or not; null when they have none (or while
/// the CVs load).
final checklistStateProvider = Provider<GettingStarted?>((ref) {
  final guidance = ref.watch(guidanceControllerProvider);
  final cvs = ref.watch(cvLibraryControllerProvider).asData?.value;
  if (cvs == null) {
    return null;
  }
  return GettingStarted.of(
    available: guidance.available,
    done: guidance.done,
    cvs: cvs,
  );
});

/// Home's checklist, or null while it is hidden.
final gettingStartedProvider = Provider<GettingStarted?>((ref) {
  final state = ref.watch(checklistStateProvider);
  return state != null && state.visible ? state : null;
});

/// Logs `checklist_item_done` once per item, when Home first sees it done.
/// Watched by Home.
final checklistItemLoggerProvider = Provider<void>((ref) {
  ref.listen(checklistStateProvider, (_, state) {
    if (state == null) {
      return;
    }
    // Not during the build that reads this provider: marking changes state.
    scheduleMicrotask(() {
      final guidance = ref.read(guidanceControllerProvider.notifier);
      for (final MapEntry(key: item, value: done) in state.items.entries) {
        if (done && guidance.markOnce(_loggedFlag(item))) {
          unawaited(
            ref
                .read(analyticsServiceProvider)
                .log(AnalyticsEvent.checklistItemDone(item)),
          );
        }
      }
    });
  }, fireImmediately: true);
});

GuidanceFlag _loggedFlag(ChecklistItem item) => switch (item) {
  ChecklistItem.createCv => GuidanceFlag.loggedCreateCv,
  ChecklistItem.fillSections => GuidanceFlag.loggedFillSections,
  ChecklistItem.tryAi => GuidanceFlag.loggedTryAi,
  ChecklistItem.pickTemplate => GuidanceFlag.loggedPickTemplate,
  ChecklistItem.exportPdf => GuidanceFlag.loggedExportPdf,
};

/// The CV the checklist links open: the most recently edited one.
final checklistTargetCvProvider = Provider<CvProfile?>((ref) {
  final cvs = ref.watch(cvLibraryControllerProvider).asData?.value ?? [];
  if (cvs.isEmpty) {
    return null;
  }
  return cvs.reduce((a, b) => a.updatedAt.isAfter(b.updatedAt) ? a : b);
});

void dismissGettingStarted(WidgetRef ref) => ref
    .read(guidanceControllerProvider.notifier)
    .markOnce(GuidanceFlag.checklistDismissed);
