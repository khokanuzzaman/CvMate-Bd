import 'package:careermatebd/features/cv_builder/domain/entities/cv_profile.dart';

/// A CV the AI read from the user's own CV text (`importCv`).
class CvImportResult {
  const CvImportResult({required this.profile, this.lowConfidence = const {}});

  /// The CV's sections; anything the text did not state is empty.
  final CvProfile profile;

  /// Field paths the user should check, e.g. `personalInfo.fullName`,
  /// `experiences.0.startDate` or `skills` (see `CvImportFields`).
  final Set<String> lowConfidence;
}
