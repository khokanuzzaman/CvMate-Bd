import 'package:careermatebd/features/cv_builder/domain/entities/cv_profile.dart';
import 'package:careermatebd/features/cv_builder/presentation/controllers/cv_library_controller.dart';
import 'package:careermatebd/features/guidance/domain/getting_started.dart';
import 'package:careermatebd/shared/services/guidance/guidance_controller.dart';
import 'package:careermatebd/shared/services/guidance/guidance_store.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Home's checklist, or null while hidden (or while the CVs load).
final gettingStartedProvider = Provider<GettingStarted?>((ref) {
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
