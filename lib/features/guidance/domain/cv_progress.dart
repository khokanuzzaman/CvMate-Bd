import 'package:careermatebd/features/cv_builder/domain/entities/cv_profile.dart';

/// How far a CV is filled in, for guidance (not validation).
extension CvProgress on CvProfile {
  bool get hasName => personalInfo.fullName.trim().isNotEmpty;

  /// Filled sections besides Personal.
  int get filledContentSections => [
    professionalSummary.trim().isNotEmpty || careerObjective.trim().isNotEmpty,
    education.isNotEmpty,
    experiences.isNotEmpty,
    skills.isNotEmpty,
    projects.isNotEmpty,
    trainings.isNotEmpty,
    languages.isNotEmpty,
    ...customSections.map((section) => section.hasContent),
  ].where((filled) => filled).length;

  /// Filled sections, Personal included.
  int get filledSections =>
      (personalInfo.isEmpty ? 0 : 1) + filledContentSections;
}
