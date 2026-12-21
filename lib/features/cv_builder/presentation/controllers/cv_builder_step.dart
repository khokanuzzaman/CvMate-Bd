enum CvBuilderStep {
  personalInfo,
  summaryObjective,
  education,
  experience,
  skills,
  projects,
  training,
  languages,
  template,
  preview,
}

extension CvBuilderStepX on CvBuilderStep {
  String get title => switch (this) {
    CvBuilderStep.personalInfo => 'Personal Info',
    CvBuilderStep.summaryObjective => 'About me / Career goal',
    CvBuilderStep.education => 'Education',
    CvBuilderStep.experience => 'Experience',
    CvBuilderStep.skills => 'Skills',
    CvBuilderStep.projects => 'Projects',
    CvBuilderStep.training => 'Training / Certifications',
    CvBuilderStep.languages => 'Languages',
    CvBuilderStep.template => 'Design',
    CvBuilderStep.preview => 'Preview',
  };

  String get description => switch (this) {
    CvBuilderStep.personalInfo =>
      'Add the contact details recruiters should see first.',
    CvBuilderStep.summaryObjective =>
      'Write a short About me and a clear career goal.',
    CvBuilderStep.education =>
      'Education is especially important for fresh graduates.',
    CvBuilderStep.experience =>
      'Add experience if you have it. Freshers can skip this step.',
    CvBuilderStep.skills =>
      'List the skills that matter for the jobs you want.',
    CvBuilderStep.projects =>
      'Highlight projects to show proof of work, especially for freshers.',
    CvBuilderStep.training =>
      'Add certificates, bootcamps or short courses if they fit.',
    CvBuilderStep.languages =>
      'Mention Bangla, English, or other working languages clearly.',
    CvBuilderStep.template => 'Choose a clean CV layout before final review.',
    CvBuilderStep.preview => 'Review the full CV, then download it as a PDF.',
  };

  bool get isPreview => this == CvBuilderStep.preview;
}
