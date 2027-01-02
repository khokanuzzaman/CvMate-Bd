abstract final class RouteNames {
  static const String splash = 'splash';
  static const String onboarding = 'onboarding';
  static const String onboardingPersonalize = 'onboarding-personalize';
  static const String onboardingStart = 'onboarding-start';
  static const String introReplay = 'intro-replay';
  static const String howToUse = 'how-to-use';
  static const String home = 'home';
  static const String settings = 'settings';
  static const String login = 'login';
  static const String register = 'register';
  static const String forgotPassword = 'forgot-password';
  static const String profile = 'profile';
  static const String cvList = 'cv-list';
  static const String cvBuilder = 'cv-builder';
  static const String cvPreview = 'cv-preview';
  static const String cvImport = 'cv-import';
  static const String cvTemplate = 'cv-template';
  static const String cvSections = 'cv-sections';
  static const String cvStyle = 'cv-style';
  static const String cvDeclaration = 'cv-declaration';
  static const String aiImprove = 'ai-improve';
  static const String coverLetter = 'cover-letter';
  static const String jobTracker = 'job-tracker';
  static const String jobApplicationForm = 'job-application-form';
  static const String jobApplicationDetails = 'job-application-details';
  static const String interviewPrep = 'interview-prep';
  static const String atsChecker = 'ats-checker';
  static const String tailoring = 'tailoring';
  static const String componentGallery = 'component-gallery';
  static const String studioEditor = 'studio-editor';
  static const String paywall = 'paywall';
  static const String feedback = 'feedback';
  static const String helpFeedback = 'help-feedback';
  static const String reportBug = 'report-bug';
  static const String requestFeature = 'request-feature';
  static const String shareFeedback = 'share-feedback';
  static const String voteFeatures = 'vote-features';

  static const String splashPath = '/';
  static const String onboardingPath = '/onboarding';
  static const String onboardingPersonalizePath = '/onboarding/personalize';
  static const String onboardingStartPath = '/onboarding/start';

  /// Profile > How to use CvMate > Replay intro: the welcome cards again.
  static const String introReplayPath = '/intro';
  static const String howToUsePath = '/help';
  static const String homePath = '/home';
  static const String settingsPath = '/settings';
  static const String loginPath = '/login';
  static const String registerPath = '/register';
  static const String forgotPasswordPath = '/forgot-password';
  static const String profilePath = '/profile';
  static const String cvListPath = '/cvs';
  static const String cvBuilderPath = '/cvs/builder';
  static const String cvPreviewPath = '/cvs/preview';

  /// Import my CV (PDF); `?entry=onboarding|cv_list|home`.
  static const String cvImportPath = '/cvs/import';
  static const String cvTemplatePath = '/cvs/template';
  static const String cvSectionsPath = '/cvs/sections';
  static const String cvStylePath = '/cvs/style';
  static const String cvDeclarationPath = '/cvs/declaration';
  static const String aiImprovePath = '/cvs/ai-improve';
  static const String coverLetterPath = '/cover-letter';
  static const String jobTrackerPath = '/job-tracker';
  static const String jobApplicationFormPath = '/job-tracker/form';
  static const String jobApplicationDetailsPath = '/job-tracker/details';
  static const String interviewPrepPath = '/interview-prep';
  static const String atsCheckerPath = '/ats-checker';
  static const String tailoringPath = '/tailor';

  /// Dev-only component gallery (registered only in debug builds).
  static const String componentGalleryPath = '/dev/gallery';
  static const String studioEditorPath = '/cvs/design';
  static const String paywallPath = '/paywall';
  static const String feedbackPath = '/feedback';

  /// Profile > Help & feedback, and its forms and voting screen.
  static const String helpFeedbackPath = '/help-feedback';
  static const String reportBugPath = '/report-bug';
  static const String requestFeaturePath = '/request-feature';
  static const String shareFeedbackPath = '/share-feedback';
  static const String voteFeaturesPath = '/vote-features';
}
