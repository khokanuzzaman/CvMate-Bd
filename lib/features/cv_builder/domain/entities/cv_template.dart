enum CvTemplate { classic, modern, minimal, professional, fresher, europe }

extension CvTemplateX on CvTemplate {
  String get label => switch (this) {
    CvTemplate.classic => 'Classic',
    CvTemplate.modern => 'Modern',
    CvTemplate.minimal => 'Minimal',
    CvTemplate.professional => 'Professional',
    CvTemplate.fresher => 'Fresher',
    CvTemplate.europe => 'Europe',
  };

  String get description => switch (this) {
    CvTemplate.classic => 'Balanced layout with clear section separation.',
    CvTemplate.modern => 'Bold titles. Good for newer job seekers.',
    CvTemplate.minimal =>
      'Compact, text-only layout that employer software reads easily.',
    CvTemplate.professional => 'Formal structure for corporate applications.',
    CvTemplate.fresher => 'Puts projects and education before experience.',
    CvTemplate.europe =>
      'Europass-style: dates on the left, languages with CEFR levels.',
  };
}
