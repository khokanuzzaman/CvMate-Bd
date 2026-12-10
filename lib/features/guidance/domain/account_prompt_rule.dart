import 'package:careermatebd/features/cv_builder/domain/entities/cv_profile.dart';
import 'package:careermatebd/features/guidance/domain/cv_progress.dart';
import 'package:careermatebd/shared/services/guidance/guidance_store.dart';

/// The guest "create a free account" sheet: once, and only after the CV has
/// a name and one filled section, so the ask comes after real value.
bool shouldOfferAccount({
  required bool available,
  required Set<GuidanceFlag> done,
  required bool isGuest,
  required CvProfile cv,
}) {
  return available &&
      isGuest &&
      !done.contains(GuidanceFlag.accountPrompt) &&
      cv.hasName &&
      cv.filledContentSections >= 1;
}
