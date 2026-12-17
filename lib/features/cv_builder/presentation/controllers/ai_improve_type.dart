enum AiImproveType {
  professionalSummary,
  careerObjective,
  experienceBullet,
  projectDescription,
  skillsSuggestion,
}

extension AiImproveTypeX on AiImproveType {
  String get label => switch (this) {
    AiImproveType.professionalSummary => 'About me',
    AiImproveType.careerObjective => 'Career goal',
    AiImproveType.experienceBullet => 'Experience line',
    AiImproveType.projectDescription => 'Project description',
    AiImproveType.skillsSuggestion => 'Skill ideas',
  };

  String get description => switch (this) {
    AiImproveType.professionalSummary =>
      'Rewrite your About me so it reads clearly and sounds professional.',
    AiImproveType.careerObjective =>
      'Make your career goal clearer and stronger.',
    AiImproveType.experienceBullet =>
      'Improve one experience line with stronger action words and clearer results.',
    AiImproveType.projectDescription =>
      'Make a project description clearer and closer to the job you want.',
    AiImproveType.skillsSuggestion =>
      'Get skill ideas for the job you want and add the ones you like to your CV.',
  };

  String get inputLabel => switch (this) {
    AiImproveType.professionalSummary => 'Current About me',
    AiImproveType.careerObjective => 'Current career goal',
    AiImproveType.experienceBullet => 'Current line',
    AiImproveType.projectDescription => 'Current project description',
    AiImproveType.skillsSuggestion => 'Role or job context',
  };

  String get outputLabel => switch (this) {
    AiImproveType.skillsSuggestion => 'Suggested skills',
    _ => 'AI suggestion',
  };

  String get emptyRequirementMessage => switch (this) {
    AiImproveType.professionalSummary =>
      'The selected CV is ready for an About me improvement.',
    AiImproveType.careerObjective =>
      'The selected CV is ready for a Career goal improvement.',
    AiImproveType.experienceBullet =>
      'Add at least one job in the CV builder to improve an experience line.',
    AiImproveType.projectDescription =>
      'Add at least one project entry in the CV builder to improve a project description.',
    AiImproveType.skillsSuggestion =>
      'The selected CV is ready for skill ideas.',
  };

  bool get needsExperienceSelection => this == AiImproveType.experienceBullet;
  bool get needsProjectSelection => this == AiImproveType.projectDescription;
  bool get isSkillsSuggestion => this == AiImproveType.skillsSuggestion;
}
