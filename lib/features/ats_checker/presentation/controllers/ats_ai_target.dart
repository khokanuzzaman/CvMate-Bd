enum AtsAiTarget { professionalSummary, careerObjective }

extension AtsAiTargetX on AtsAiTarget {
  String get label => switch (this) {
    AtsAiTarget.professionalSummary => 'About me',
    AtsAiTarget.careerObjective => 'Career goal',
  };
}
