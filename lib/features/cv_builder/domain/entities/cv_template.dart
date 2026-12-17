enum CvTemplate { classic, modern, minimal, professional, fresher }

extension CvTemplateX on CvTemplate {
  String get label => switch (this) {
    CvTemplate.classic => 'Classic',
    CvTemplate.modern => 'Modern',
    CvTemplate.minimal => 'Minimal',
    CvTemplate.professional => 'Professional',
    CvTemplate.fresher => 'Fresher',
  };

  String get description => switch (this) {
    CvTemplate.classic => 'Balanced layout with clear section separation.',
    CvTemplate.modern => 'Bold titles. Good for newer job seekers.',
    CvTemplate.minimal =>
      'Compact, text-only layout that employer software reads easily.',
    CvTemplate.professional => 'Formal structure for corporate applications.',
    CvTemplate.fresher => 'Puts projects and education before experience.',
  };
}
