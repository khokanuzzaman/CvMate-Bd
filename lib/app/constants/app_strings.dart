import 'package:careermatebd/app/constants/app_links.dart';

abstract final class AppStrings {
  static const String appName = 'CvMate';
  static const String playStoreTitle = 'CareerMate BD: AI CV Builder';
  static const String shortTagline = 'AI Career Assistant for Bangladesh';
  static const String longTagline =
      'Create CVs employers can read, write cover letters and keep '
      'track of your applications, with AI help in English and Bangla.';

  // Keyboard
  static const String keyboardDone = 'Done';

  // Brand / splash
  static const String brandName = 'CvMate';
  static const String splashTagline = 'Match. Apply. Get hired.';

  // Onboarding — welcome cards
  static const String onboardingSkip = 'Skip';
  static const String onboardingContinue = 'Continue';
  static const String onboardingDone = 'Done';
  static const String onboardingBack = 'Back';
  static String onboardingCardOf(int index, int count) =>
      'Card $index of $count';
  static const String onboardingBuildTitle =
      'Build a professional CV in minutes';
  static const String onboardingBuildBody =
      'Short steps, saved as you go. No account needed.';
  static const String onboardingAiTitle = 'AI matches your CV to any job';
  static const String onboardingAiBody =
      'Paste a job post and get a CV that fits it. AI can write in '
      'English or Bangla.';
  static const String onboardingExportTitle = 'Download a clean PDF and apply';
  static const String onboardingExportBody =
      'Pick a design, download your PDF and share it in seconds.';
  static const String onboardingAtsMatchLabel = 'Job match';
  static const String onboardingAtsMatchValue = '92%';
  static const String onboardingAiBefore = 'Before';
  static const String onboardingAiAfter = 'After, with AI';
  static const String onboardingAiBeforeText = 'Handled customer accounts.';
  static const String onboardingAiAfterText =
      'Managed customer accounts and resolved client requests on time.';
  static const String onboardingAiLanguages = 'English or Bangla';
  static const String onboardingExportPdf = 'PDF';
  static const String onboardingExportFile = 'My_CV.pdf';
  static const String onboardingExportReady = 'Ready to send';
  static const String onboardingExportShare = 'Share';
  static const String onboardingExportSave = 'Save';

  // Onboarding — personalize
  static const String onboardingPersonalizeTitle = 'Make CvMate yours';
  static const String onboardingPersonalizeBody =
      'Two quick questions, both optional.';
  static const String onboardingGoalQuestion = 'What is your goal?';
  static const String onboardingGoalFirstJob = 'First job';
  static const String onboardingGoalBetterJob = 'Better job';
  static const String onboardingGoalAbroad = 'Job abroad';
  static const String onboardingGoalExploring = 'Just exploring';
  static const String onboardingMarketQuestion = 'Where are you applying?';
  static const String onboardingMarketBangladesh = 'Bangladesh';
  static const String onboardingMarketGulf = 'Gulf';
  static const String onboardingMarketEurope = 'Europe';
  static const String onboardingMarketOther = 'Other countries';
  static String onboardingMarketHint(String style, String template) =>
      'Your CV starts in $style style with the $template design.';

  // Onboarding — start
  static const String onboardingStartTitle = "Let's start your first CV";
  static const String onboardingStartBody =
      'About 5 minutes. Everything saves as you go, and you can change it '
      'later.';
  static String onboardingStartStyle(String style, String template) =>
      '$style style · $template design';
  static const String onboardingCreateFirstCv = 'Create my first CV';
  static const String onboardingLookAround = 'Look around first';

  static const String onboardingHaveCv = 'I already have a CV';

  // Import my CV (PDF)
  static const String importCvTitle = 'Import my CV (PDF)';
  static const String importCvAction = 'Import CV';
  static const String importCvHeadline = 'Start from the CV you already have';
  static const String importCvBody =
      'Pick your CV as a PDF. We read the text on your phone and AI puts it '
      'into the right sections. You check everything before it is saved.';
  static const String importCvPoint1 = 'PDF only, up to 5 MB';
  static const String importCvPoint2 =
      'Nothing is added: fields we cannot find stay empty';
  static const String importCvPoint3 =
      'Your PDF is not uploaded, and we do not keep your CV text';
  static const String importCvCost =
      'Your first import is free. After that, each import uses 1 AI use.';
  static const String importCvChoose = 'Choose PDF';
  static const String importCvChooseAnother = 'Choose another PDF';
  static const String importCvBuildInstead = 'Build my CV instead';
  static const String importCvReading = 'Reading your PDF…';
  static const String importCvImporting = 'Putting your CV into sections…';
  static const String importCvImportingNote = 'This can take up to a minute.';
  static const String importCvTooLargeTitle = 'This PDF is too big';
  static const String importCvTooLargeBody =
      'Pick a PDF of 5 MB or less. Saving it again from Word or Google Docs '
      'usually makes it much smaller.';
  static const String importCvPictureTitle =
      "This PDF is a picture, we can't read it yet";
  static const String importCvPictureBody =
      'It looks like a scan or a photo of a CV, so there is no text in it. '
      'Export your CV as a PDF from Word or Google Docs, or build it here.';
  static const String importCvUnreadableTitle = "We couldn't open this PDF";
  static const String importCvUnreadableBody =
      'It may be damaged or locked with a password. Try another copy of '
      'your CV.';
  static const String importCvFailedTitle = "We couldn't import your CV";
  static const String importCvTryAgain = 'Try again';
  static const String importCvSignInTitle = 'Sign in to import your CV';
  static const String importCvSignInBody =
      'Importing uses AI, and AI needs a free account. Your first import is '
      'free.';
  static const String importCvCreateAccount = 'Create free account';
  static const String importCvLogIn = 'Log in';
  static const String importCvReviewTitle = 'Check your CV';
  static const String importCvReviewIntro =
      'We copied your CV into these sections. Fix anything that looks '
      'wrong, then save.';
  static String importCvReviewFlags(int count) => count == 1
      ? '1 field is highlighted. Please check it.'
      : '$count fields are highlighted. Please check them.';
  static const String importCvReviewTruncated =
      'Your CV is long, so we read only its first part. Check that the last '
      'sections are complete.';
  static const String importCvCheckThis = 'Please check this';
  static const String importCvSave = 'Save CV';
  static const String importCvSaveFailed =
      'Could not save this CV. Please try again.';
  static const String importCvRemove = 'Remove';
  static const String importCvEmptySection = 'Nothing found in your CV.';
  static String importCvSavedTitle(String name) =>
      name.trim().isEmpty ? 'Imported CV' : '${name.trim()} CV';

  // Import review — sections and fields
  static const String importSectionPersonal = 'Personal details';
  static const String importSectionAboutMe = 'About me';
  static const String importSectionObjective = 'Career goal';
  static const String importSectionExperience = 'Experience';
  static const String importSectionEducation = 'Education';
  static const String importSectionSkills = 'Skills';
  static const String importSectionProjects = 'Projects';
  static const String importSectionTraining = 'Training & certificates';
  static const String importSectionLanguages = 'Languages';
  static String importItemJob(int n) => 'Job $n';
  static String importItemEducation(int n) => 'Education $n';
  static String importItemProject(int n) => 'Project $n';
  static String importItemTraining(int n) => 'Training $n';
  static String importItemLanguage(int n) => 'Language $n';
  static const String importFieldFullName = 'Full name';
  static const String importFieldJobTitle = 'Job title';
  static const String importFieldEmail = 'Email';
  static const String importFieldPhone = 'Phone';
  static const String importFieldAddress = 'Location';
  static const String importFieldLinkedIn = 'LinkedIn';
  static const String importFieldWebsite = 'Website / portfolio';
  static const String importFieldCompany = 'Company';
  static const String importFieldLocation = 'Location';
  static const String importFieldStart = 'Start';
  static const String importFieldEnd = 'End';
  static const String importFieldPresent = 'Present';
  static const String importFieldBullets = 'What you did (one per line)';
  static const String importFieldDegree = 'Degree';
  static const String importFieldFieldOfStudy = 'Field of study';
  static const String importFieldInstitution = 'Institution';
  static const String importFieldResult = 'Result';
  static const String importFieldSkills = 'Skills (comma separated)';
  static const String importFieldProjectName = 'Project name';
  static const String importFieldRole = 'Your role';
  static const String importFieldDescription = 'Description';
  static const String importFieldTech = 'Tools (comma separated)';
  static const String importFieldLink = 'Link';
  static const String importFieldTrainingTitle = 'Title';
  static const String importFieldOrganization = 'Organisation';
  static const String importFieldYear = 'Year';
  static const String importFieldDetails = 'Details';
  static const String importFieldLanguage = 'Language';
  static const String importFieldProficiency = 'Level';

  // Auth — shared
  static const String authEmailLabel = 'Email';
  static const String authEmailHint = 'you@email.com';
  static const String authPasswordLabel = 'Password';
  static const String authOr = 'or';
  static const String authLogIn = 'Log in';
  static const String authHaveAccount = 'Already have an account?';
  static const String authShowPassword = 'Show password';
  static const String authHidePassword = 'Hide password';

  // Auth — login
  static const String loginTitle = 'Welcome back';
  static const String loginSubtitle = 'Log in to pick up where you left off.';
  static const String loginPasswordHint = '••••••••';
  static const String loginForgot = 'Forgot?';
  static const String loginSubmitting = 'Logging in...';
  static const String loginNewHere = 'New here?';
  static const String createAccount = 'Create account';

  // Auth — register
  static const String registerHeadline = 'Start landing interviews';
  static const String registerSubtitle =
      'Free to build. Your first 2 PDF downloads and 5 AI uses are on '
      'us.';
  static const String registerNameLabel = 'Full name';
  static const String registerNameHint = 'Your name';
  static const String registerPasswordHint = 'At least 8 characters';
  static const String registerTermsPrefix = 'I agree to the ';
  static const String registerTerms = 'Terms';
  static const String registerTermsAnd = ' and ';
  static const String registerPrivacy = 'Privacy Policy';
  static const String registerTermsSuffix = '.';
  static const String registerTermsRequired =
      'Please accept the Terms and Privacy Policy to continue.';
  static const String registerSubmitting = 'Creating account...';
  static const String passwordStrengthLabel = 'Password strength';
  static const String passwordStrengthEmpty = 'not entered';
  static const String passwordStrengthWeak = 'weak';
  static const String passwordStrengthFair = 'fair';
  static const String passwordStrengthStrong = 'strong';

  static const String routeErrorTitle = 'Screen not found';
  static const String routeErrorMessage =
      'This route is not available in the current build.';

  // Home — header
  static const String homeWelcomeEyebrow = 'Welcome back';

  /// Home greeting in a new account's first session.
  static const String homeWelcomeEyebrowNew = 'Welcome';
  static String homeWelcomeBackNamed(String name) => 'Welcome back, $name';
  static const String homeTitle = 'Ready to apply?';

  // Home — hero "Tailor to a Job" card
  static const String homeHeroEyebrow = 'Match my CV to a job';
  static const String homeHeroCardTitle = 'Make your CV fit any job post';
  static const String homeHeroCardBody =
      'Paste a job post. In about a minute you get your job match, a CV '
      'made for that job and a matching cover letter.';
  static const String homeHeroCta = 'Paste a job post';

  // Home — sections
  static const String homeQuickActions = 'Quick actions';
  static const String homeYourCvs = 'Your CVs';
  static const String homeNewCv = 'New';
  static const String homeCvsEmptyTitle = 'No CVs yet';
  static const String homeCvsEmptyBody = 'Create your first CV to see it here.';
  static const String homeCvsError = 'Could not load your CVs.';
  static const String homeRetry = 'Retry';

  // Home — quick action labels
  static const String actionCreateCv = 'Create CV';
  static const String actionAtsCheck = 'Check my CV';
  static const String actionCoverLetter = 'Cover Letter';
  static const String actionImproveCv = 'Improve with AI';
  static const String actionInterview = 'Interview practice';
  static const String actionTrackJob = 'My applications';

  static const String settings = 'Settings';

  // AI Improve
  static const String aiImproveSkillsContextHelper =
      'A job title or job post here helps the AI suggest more relevant skills.';

  // CV builder — chrome
  static const String builderChipPersonal = 'Personal';
  static const String builderChipEducation = 'Education';
  static const String builderChipExperience = 'Experience';
  static const String builderChipSkills = 'Skills';
  static const String builderChipProjects = 'Projects';
  static const String builderChipTraining = 'Training';
  static const String builderChipSummary = 'About me';
  static const String builderSectionPersonal = 'Personal';
  static const String builderSectionEducation = 'Education';
  static const String builderSectionExperience = 'Experience';
  static const String builderSectionSkills = 'Skills & languages';
  static const String builderSectionProjects = 'Projects';
  static const String builderSectionTraining = 'Training / certifications';
  static const String builderSectionSummary = 'About me';
  static const String builderBack = 'Back';
  static const String builderContinue = 'Continue';
  static const String builderPreviewCv = 'Preview CV';
  static const String builderPreparing = 'Preparing your CV draft...';
  static const String builderNoDraftTitle = 'No CV draft ready';
  static const String builderNoDraftBody =
      'Create a new CV or open a saved one from your CV list.';
  static const String builderRemoveEntry = 'Remove';
  static const String builderImproveWithAi = 'Improve with AI';
  static const String builderGenerateWithAi = 'Generate with AI';
  static const String builderSuggestWithAi = 'Suggest with AI';

  static String builderStepLabel(int step, int total, String section) =>
      'Step $step of $total · $section';

  // CV builder — personal
  static const String builderPhotoTitle = 'Profile photo';
  static const String builderPhotoHint =
      'Optional · leave it out for CVs to the US or Europe';
  static const String builderPhotoUpload = 'Upload';
  static const String builderFullName = 'Full name';
  static const String builderFullNameHint = 'e.g. Ayesha Rahman';
  static const String builderHeadline = 'Job title';
  static const String builderHeadlineHint = 'e.g. Junior Accountant';
  static const String builderPhone = 'Phone';
  static const String builderPhoneHint = 'e.g. 01712345678';
  static const String builderLocation = 'Location';
  static const String builderLocationHint = 'e.g. Dhaka';
  static const String builderWebsite = 'Website / LinkedIn';
  static const String builderWebsiteHint = 'e.g. linkedin.com/in/yourname';
  static const String builderEmail = 'Email';
  static const String builderEmailHint = 'e.g. ayesha@email.com';
  static const String builderPortfolio = 'Portfolio / GitHub';
  static const String builderPortfolioHint = 'e.g. github.com/yourname';
  static const String builderCvTitle = 'CV title';
  static const String builderCvTitleHint = 'e.g. Accountant CV';

  // CV builder — shared entry fields
  static const String builderDates = 'Dates';
  static const String builderLocationOpt = 'Location (optional)';
  static const String builderPlaceHint = 'e.g. Dhaka';
  static const String builderBulletsHint =
      'e.g. Prepared monthly sales reports for 5 branches';

  // CV builder — education
  static String builderDegreeTitle(int n) => 'Degree $n';
  static const String builderDegree = 'Degree';
  static const String builderDegreeHint = 'e.g. BBA in Accounting';
  static const String builderInstitution = 'Institution';
  static const String builderInstitutionHint = 'e.g. University of Dhaka';
  static const String builderEducationDatesHint = 'e.g. 2018 — 2022';
  static const String builderGrade = 'Grade (optional)';
  static const String builderGradeHint = 'e.g. CGPA 3.70';
  static const String builderFieldOfStudy = 'Field of study (optional)';
  static const String builderFieldOfStudyHint = 'e.g. Accounting';
  static const String builderAddFirstDegree = 'Add a degree';
  static const String builderAddAnotherDegree = 'Add another degree';

  // CV builder — experience
  static String builderRoleTitle(int n) => 'Role $n';
  static const String builderJobTitle = 'Job title';
  static const String builderJobTitleHint = 'e.g. Sales Executive';
  static const String builderCompany = 'Company';
  static const String builderCompanyHint = 'e.g. Rahman Traders';
  static const String builderExperienceDatesHint = 'e.g. 2022 — Now';
  static const String builderWhatYouDid = 'What you did';
  static const String builderAddFirstRole = 'Add a role';
  static const String builderAddAnotherRole = 'Add another role';

  // CV builder — projects
  static String builderProjectTitle(int n) => 'Project $n';
  static const String builderProjectName = 'Project name';
  static const String builderProjectNameHint = 'e.g. Expense Tracker App';
  static const String builderTechRole = 'Tools you used';
  static const String builderTechHint = 'e.g. Excel, Canva';
  static const String builderRoleOpt = 'Your role (optional)';
  static const String builderProjectRoleHint = 'e.g. Team leader';
  static const String builderLink = 'Link (optional)';
  static const String builderLinkHint = 'e.g. github.com/yourname/project';
  static const String builderWhatItDoes = 'What it does';
  static const String builderProjectDescHint =
      'e.g. A phone app that shows your daily spending';
  static const String builderAddFirstProject = 'Add a project';
  static const String builderAddAnotherProject = 'Add another project';

  // CV builder — training / certifications
  static String builderTrainingCardTitle(int n) => 'Training $n';
  static const String builderTrainingName = 'Title';
  static const String builderTrainingNameHint = 'e.g. Excel for accountants';
  static const String builderOrganization = 'Organization';
  static const String builderOrganizationHint = 'e.g. BRAC Institute';
  static const String builderYear = 'Year';
  static const String builderYearHint = 'e.g. 2024';
  static const String builderDetailsOpt = 'Details (optional)';
  static const String builderTrainingDetailsHint =
      'e.g. 3-month course on Excel and Tally';
  static const String builderAddFirstTraining = 'Add training or certification';
  static const String builderAddAnotherTraining = 'Add another';

  // CV builder — skills & languages
  static const String builderSkillsLabel = 'Skills';
  static const String builderSkillInputHint = 'e.g. Excel (press enter to add)';
  static const String builderAddSkill = 'Add skill';
  static const String builderSuggested = 'Suggested for this CV';
  static String builderRemoveSkill(String name) => 'Remove $name';
  static String builderAddSkillNamed(String name) => 'Add $name';
  static const String builderLanguagesLabel = 'Languages';
  static const String builderAddLanguage = 'Add language';
  static const String builderEditLanguage = 'Edit language';
  static const String builderLanguageName = 'Language';
  static const String builderLanguageNameHint = 'e.g. Bangla';
  static const String builderProficiency = 'Proficiency';
  static const String builderLanguageLevel = 'Level (A1–C2)';
  static const String builderSaveLanguage = 'Save language';
  static const String builderUpdateLanguage = 'Update language';
  static const String builderDeleteLanguage = 'Remove language';

  // CV builder — summary
  static const String builderToggleSummary = 'About me';
  static const String builderToggleObjective = 'Career goal';
  static const String builderProfessionalSummary = 'About me';
  static const String builderCareerObjective = 'Career goal';
  static const String builderSummaryHint =
      'e.g. Careful accountant with 2 years in billing and payroll. '
      'Good with Excel and Tally.';
  static const String builderObjectiveHint =
      'e.g. To work as a junior accountant and grow with a friendly '
      'team.';
  static const String builderSummaryTip =
      'Keep it to 2–3 lines. Employers read this first.';
  static const String builderAllDone =
      "All sections done — you're ready to preview and download.";

  // Bangla helpers under the harder builder fields. Shown only when the CV's
  // market is Bangladesh (see BanglaHelper).
  static const String banglaHelperJobTitle =
      'আপনি যে চাকরির জন্য আবেদন করছেন, তার পদের নাম লিখুন।';
  static const String banglaHelperAboutMe =
      'আপনার সম্পর্কে ২–৩ লাইনে লিখুন: কী কাজ জানেন এবং কত দিনের অভিজ্ঞতা আছে।';
  static const String banglaHelperCareerGoal =
      'আপনি কোন পদে কাজ করতে চান এবং কীভাবে অবদান রাখবেন, ১–২ লাইনে লিখুন।';
  static const String banglaHelperSkills =
      'যে কাজগুলো আপনি ভালো পারেন, সেগুলো একটি একটি করে যোগ করুন।';

  // CV preview + template picker
  static const String previewTitle = 'Preview';
  static const String previewTemplate = 'Design';
  static const String previewExport = 'Download PDF';
  static const String previewChangeTemplate = 'Change design';
  static const String previewMoreOptions = 'More options';
  static const String previewPrint = 'Print';
  static const String previewLoading = 'Loading your CV preview...';
  static const String previewRendering = 'Building your PDF preview...';
  static const String previewRenderFailedTitle = "Couldn't show the preview";
  static const String previewRenderFailedBody =
      'Your CV is saved. Try again, or download the PDF to view it.';
  static String previewPageLabel(int page, int count) =>
      'CV page $page of $count';
  static const String previewNoDraftBody =
      'Open a saved CV or create a new one before previewing.';
  static const String previewOpenCvList = 'Open CV list';
  static const String previewSummary = 'About me';
  static const String previewObjective = 'Career goal';
  static const String previewExperience = 'Experience';
  static const String previewSkills = 'Skills';
  static const String previewEducation = 'Education';
  static const String previewProjects = 'Projects';
  static const String previewTraining = 'Training / certifications';
  static const String previewLanguages = 'Languages';
  static String previewWarningsSummary(int count) =>
      count == 1 ? '1 thing to fix' : '$count things to fix';
  static const String previewWarningsExpand = 'Show details';
  static const String previewWarningsCollapse = 'Hide details';
  static const String templateTitle = 'Choose a design';
  static const String templateAtsBadge = 'Simple';
  static String templateUse(String name) => 'Use $name design';

  // A CV's own design (Design Studio)
  static const String studioMyDesign = 'My design';
  static const String studioKeepMyDesign = 'Keep my design';
  static String studioReplaceTitle(String name) =>
      'Use $name instead of your own design?';
  static const String studioReplaceBody =
      'Your own design will be removed from this CV.';
  static String studioReplaceConfirm(String name) => 'Use $name';

  // "My design" editor (Design Studio; debug builds only for now)
  static const String studioDebugEntry = 'My design (debug)';
  static const String studioUndo = 'Undo';
  static const String studioTabLook = 'Look';
  static const String studioTabLayout = 'Layout';
  static const String studioStartFrom = 'Start from';
  static String studioStartFromLabel(String name) => 'Start from $name';
  static const String studioColour = 'Colour';
  static const String studioSectionTitles = 'Section titles';
  static const String studioTopOfPage = 'Top of page';
  static const String studioSpacing = 'Spacing';
  static const String studioHeadingUnderline = 'Underlined';
  static const String studioHeadingFilled = 'Filled';
  static const String studioHeadingPlain = 'Plain';
  static const String studioHeadingBar = 'Bar';
  static const String studioHeaderLeft = 'Left';
  static const String studioHeaderCentred = 'Centred';
  static const String studioHeaderBand = 'Band';
  static const String studioSpacingTight = 'Tight';
  static const String studioSpacingNormal = 'Normal';
  static const String studioSpacingRoomy = 'Roomy';
  static const String studioColumns = 'Columns';
  static const String studioOneColumn = 'One column';
  static const String studioOneColumnHint =
      'Best for online application forms';
  static const String studioSideLeft = 'Side column on the left';
  static const String studioSideRight = 'Side column on the right';
  static const String studioSideColumnNote =
      'Good for sending to a person. For online application forms, use one '
      'column.';
  static const String studioSideColumn = 'Side column';
  static const String studioMainColumn = 'Main column';
  static const String studioSectionOrder = 'Order of sections';
  static const String studioSideColumnEmpty =
      'Nothing here yet. Move a short section here, such as Skills.';
  static String studioMoveToSide(String section) =>
      'Move $section to the side column';
  static String studioMoveToMain(String section) =>
      'Move $section to the main column';
  static String studioDragHandle(String section) => 'Drag to move $section';
  static const String studioSaveFailed =
      'Could not save this change. Please try again.';
  static const String studioSkillsStyle = 'Skills shown as';
  static const String studioSkillsInline = 'In a line';
  static const String studioSkillsTags = 'Tags';
  static const String studioSkillsList = 'List';
  static const String studioRemove = 'Remove my design';
  static const String studioRemoveTitle = 'Remove your own design?';
  static String studioRemoveBody(String name) =>
      'This CV will use the $name design again.';
  static const String studioRemoveConfirm = 'Remove';
  static const String studioSideColumnDropped =
      'The side column is too long for one page, so this CV is printed in '
      'one column. Move a section to the main column.';
  static const String studioLoading = 'Opening your design...';
  static const String studioLoadFailedTitle = "Couldn't open your design";
  static const String studioLoadFailedBody = 'Please try again.';
  static const List<String> studioColourNames = [
    'Slate',
    'Black',
    'Grey',
    'Navy',
    'Blue',
    'Teal',
    'Green',
    'Maroon',
    'Purple',
    'Brown',
  ];

  // CV sections (reorder / hide / rename / custom)
  static const String sectionsTitle = 'Sections';
  static const String sectionsTooltip = 'Sections';
  static const String sectionsIntro =
      'Drag to reorder. Hidden sections stay in your CV data but are left out '
      'of the preview and the PDF.';
  static const String sectionsPersonalNote =
      'Your name and contact details always come first.';
  static const String sectionsDragHandle = 'Reorder';
  static String sectionsShow(String title) => 'Show $title';
  static const String sectionsHiddenTag = 'Hidden';
  static const String sectionsCustomTag = 'Custom';
  static const String sectionsEmptyTag = 'Empty';
  static const String sectionsRename = 'Rename';
  static const String sectionsRenameTitle = 'Rename section';
  static const String sectionsRenameLabel = 'Section title';
  static const String sectionsRenameHint = 'e.g. Work history';
  static const String sectionsResetToDefault = 'Reset to default';
  static const String sectionsSave = 'Save';
  static const String sectionsCancel = 'Cancel';
  static const String sectionsTitleRequired = 'Enter a title.';
  static const String sectionsAddCustom = 'Add custom section';
  static const String sectionsAddCustomTitle = 'New section';
  static const String sectionsCustomTitleLabel = 'Section title';
  static const String sectionsCustomTitleHint = 'e.g. Volunteering, Awards';
  static const String sectionsLayoutLabel = 'Layout';
  static const String sectionsLayoutTitledRows = 'Titled rows';
  static const String sectionsLayoutTitledRowsHint =
      'Each item has a bold title and a description.';
  static const String sectionsLayoutBullets = 'Bullet list';
  static const String sectionsLayoutBulletsHint = 'Each item is one bullet.';
  static const String sectionsCreate = 'Add section';
  static const String sectionsEditContent = 'Edit content';
  static const String sectionsDelete = 'Delete section';
  static const String sectionsDeleteTitle = 'Delete this section?';
  static String sectionsDeleteBody(String title) =>
      'Delete "$title" and everything in it? This cannot be undone.';
  static const String sectionsDeleteConfirm = 'Delete';
  static const String sectionsResetOrder = 'Reset order and titles';
  static const String sectionsResetOrderTitle = 'Reset the layout?';
  static const String sectionsResetOrderBody =
      'Sections go back to the design order, all shown, with their '
      'default titles. Your custom sections and all your content are '
      'kept.';
  static const String sectionsResetConfirm = 'Reset';
  static const String sectionsMoreOptions = 'More options';
  static const String sectionsCustomDefaultTitle = 'Additional';
  static const String sectionsNoSections = 'No sections yet.';

  // CV builder — custom section page
  static const String customSectionAddFirstRow = 'Add an item';
  static const String customSectionAddAnotherRow = 'Add another item';
  static String customSectionRowTitle(int n) => 'Item $n';
  static String customSectionBulletTitle(int n) => 'Bullet $n';
  static const String customSectionRowName = 'Title';
  static const String customSectionRowNameHint = 'e.g. Red Crescent';
  static const String customSectionRowDescription = 'Description (optional)';
  static const String customSectionBulletText = 'Bullet text';
  static const String customSectionBulletHint = 'e.g. Best Nurse Award 2024';
  static const String customSectionBulletDetailsHint =
      'e.g. Given by the Ministry of Health';
  static const String customSectionRowDescriptionHint =
      'e.g. Helped at flood relief camps in 2024';
  static const String customSectionBulletDetails = 'Details (optional)';
  static const String customSectionMoveUp = 'Move up';
  static const String customSectionMoveDown = 'Move down';
  static const String customSectionEmptyHint =
      'Add at least one item. Empty sections are left out of the PDF.';
  static const String customSectionHiddenNote =
      'This section is hidden, so it is not in the preview or the PDF.';
  static const String customSectionFillOrRemove =
      'Fill in or remove the empty items in this section.';
  static const String customSectionEdit = 'Edit section';

  // Bottom navigation
  static const String navHome = 'Home';
  static const String navCvs = 'CVs';
  static const String navMatch = 'Match my CV';
  static const String navApplications = 'Applications';
  static const String navProfile = 'Profile';

  // CV style (market preset), personal details, photo, declaration
  static const String styleTitle = 'CV style';
  static const String styleTooltip = 'CV style';
  static const String styleIntro =
      "Where are you applying? We'll show the right personal details and "
      'layout for that market. You can change any field later.';
  static const String styleInternational = 'International';
  static const String styleInternationalBody =
      'Online portals, remote and Western employers. No photo, age or '
      'personal details.';
  static const String styleAtsSafe = 'EASY TO SCAN';
  static const String styleGulf = 'Gulf (UAE, Saudi, Qatar…)';
  static const String styleGulfBody =
      'Photo, nationality, date of birth, passport and visa status, as Gulf '
      'recruiters expect.';
  static const String styleSouthAsia = 'Bangladesh / South Asia';
  static const String styleSouthAsiaBody =
      'Local companies and government jobs. Photo, personal details, '
      'declaration and signature.';
  static const String styleEurope = 'Europe (Europass-style)';
  static const String styleEuropeBody =
      'Germany, France, Netherlands and the wider EU. No religion, marital '
      'status or date of birth. Photo, nationality and work permit are '
      'optional. Languages use A1–C2 levels.';
  static const String styleShortEurope = 'Europe';
  static const String styleShortInternational = 'International';
  static const String styleShortGulf = 'Gulf';
  static const String styleShortSouthAsia = 'South Asia';
  static const String stylePaperTitle = 'Paper size';
  static const String stylePaperHint =
      'A4 for BD, Gulf, Europe · Letter for US';
  static const String paperA4 = 'A4';
  static const String paperLetter = 'Letter';
  static const String styleTip =
      'Keep one CV per market. Duplicate this CV and switch style for the '
      'other.';
  static String styleUse(String name) => 'Use $name style';

  static const String personalInfoHeader = 'Personal information';
  static const String personalShowOnCv = 'Show on CV';
  static const String personalNotAdded = 'Not added';
  static const String personalFieldPhoto = 'Photo';
  static const String personalFieldDob = 'Date of birth';
  static const String personalFieldNationality = 'Nationality';
  static const String personalFieldPassport = 'Passport no. · expiry';
  static const String personalPassportLabel = 'Passport';
  static const String personalFieldVisa = 'Visa status';
  static const String personalFieldLicence = 'Driving licence';
  static const String personalFieldMarital = 'Marital status';
  static const String personalFieldReligion = 'Religion';
  static const String personalFieldGender = 'Gender';
  static const String personalFieldWorkPermit = 'Work permit';
  static const String personalWorkPermitHint =
      'e.g. EU Blue Card · valid to 2028';
  static const String personalEuropeNote =
      'European CVs leave out religion, marital status and date of birth, so '
      "they aren't offered or printed in this style. Photo, nationality and "
      'work permit are optional.';
  static const String personalDobHint = 'e.g. 12 Mar 1996';
  static const String personalNationalityHint = 'e.g. Bangladeshi';
  static const String personalPassportNumberHint = 'e.g. A01234567';
  static const String personalPassportExpiryHint = 'e.g. 14 Jun 2030';
  static const String personalVisaHint = 'e.g. Visit visa · available now';
  static const String personalLicenceHint = 'e.g. UAE light vehicle';
  static const String personalMaritalHint = 'e.g. Single';
  static const String personalReligionHint = 'e.g. Islam';
  static const String personalGenderHint = 'e.g. Male';
  static const String personalMoreFields =
      'More fields (religion, gender, custom row)';
  static const String personalFewerFields = 'Fewer fields';
  static const String personalAddRow = 'Add custom row';
  static const String personalRowLabelHint = 'Label';
  static const String personalRowValueHint = 'Value';
  static const String personalRemoveRow = 'Remove row';
  static const String personalPrivacyNote =
      'Only share what the employer asks for. Never put your passport number '
      'on a CV you post publicly.';
  static const String personalDetailsPreview = 'Personal details';

  static const String photoPassportTitle = 'Passport-style photo';
  static const String photoPassportHint =
      'Plain background, face centred. We crop it to 35×45.';
  static const String photoTake = 'Take photo';
  static const String photoGallery = 'Gallery';
  static const String photoRemove = 'Remove photo';
  static const String photoCropTitle = 'Crop photo';
  static const String photoCropHint =
      'Drag and pinch to fit your face in the frame.';
  static const String photoCropUse = 'Use photo';
  static const String photoFailed =
      'Could not use that photo. Please try another one.';

  static const String declarationTile = 'Declaration & signature';
  static const String declarationTileHint =
      'A sign-off line and your signature, common on Bangladeshi CVs.';
  static const String declarationTitle = 'Declaration & signature';
  static const String declarationAdd = 'Add declaration';
  static const String declarationAddHint =
      'Common on Bangladeshi and government CVs';
  static const String declarationTextLabel = 'Declaration text';
  static const String declarationEnglish = 'English';
  static const String declarationBangla = 'বাংলা';
  static const String declarationPlace = 'Place';
  static const String declarationPlaceHint = 'e.g. Dhaka';
  static const String declarationDate = 'Date';
  static const String declarationDateOnExport = 'On download';
  static const String signatureTitle = 'Signature';
  static const String signatureDraw = 'Draw';
  static const String signatureUpload = 'Upload';
  static const String signatureClear = 'Clear';
  static const String signatureSignAbove = 'Sign above the line';
  static const String signatureNote =
      'This places an image of your signature on the PDF. It is not a '
      'digital certificate.';
  static const String signatureShow = 'Show signature on CV';
  static const String signaturePick = 'Choose an image';
  static const String signatureReplace = 'Choose another image';
  static const String declarationSave = 'Save';

  // Tailor — shared
  static const String tailorTitle = 'Match my CV to a job';
  static String tailorStepPill(int step) => 'Step $step/3';
  static const String tailorBack = 'Back';

  // Tailor 1 — paste
  static const String tailorWhichCv = 'Which CV?';
  static const String tailorChooseCv = 'Choose a CV';
  static String tailorTemplateSubtitle(String template) => '$template design';
  static const String tailorPasteLabel = 'Paste the job post';
  static const String tailorPasteHint =
      'Paste the full job post here: what the job involves and what '
      "they ask for. We'll find the important words for you.";
  static const String tailorWorksForAnyRole =
      'Works for any role — nurse, accountant, driver, developer.';
  static const String tailorAnyLanguage =
      'Paste the job post in any language. Your CV for the job is in '
      'English.';
  static const String tailorJobTitleLabel = 'Job title';
  static const String tailorJobTitleHint = 'e.g. Sales Executive';
  static const String tailorCompanyLabel = 'Company';
  static const String tailorCompanyHint = 'e.g. Rahman Traders';
  static const String tailorOptional = '(optional)';
  static const String tailorAnalyze = 'Check my job match';
  static const String tailorAnalyzing = 'Analyzing...';
  static const String tailorLoadingCvs = 'Loading your CVs...';
  static const String tailorNoCvTitle = 'No CV to match yet';
  static const String tailorNoCvBody =
      'Create a CV first. Then paste a job post here to match your CV '
      'to it and write a cover letter.';

  // Tailor 2 — match
  static const String tailorMatchTitle = 'Your job match';
  static const String tailorMatchStrong = 'Job match: strong';
  static const String tailorMatchGood = 'Job match: good start';
  static const String tailorMatchLow = 'Job match: needs work';
  static const String tailorMatchBodyMissing =
      'Add the missing words below to raise your job match toward 90%.';
  static const String tailorMatchBodyCovered =
      'Your CV already has the important words from this job post.';
  static const String keywordMatchEnglishOnly =
      'Job match works for English job posts';
  static const String keywordMatchEnglishOnlyBody =
      'This post is mostly in another language, so there is no job '
      'match number. You can still match your CV: the AI reads the post '
      'in any language.';
  static const String tailorMatched = 'Matched';
  static const String tailorMissing = 'Missing — add these';
  static const String tailorTruthfulPrefix =
      'We add these to your About me and skills ';
  static const String tailorTruthfulEmphasis = 'truthfully';
  static const String tailorTruthfulSuffix =
      " — never inventing experience you don't have.";
  static const String tailorTailorMyCv = 'Match my CV';
  static const String tailorTailoring = 'Matching your CV to the job...';

  // Tailor 3 — result
  static const String tailorEnglishOutputNote = 'This CV is in English';
  static const String tailorResultTitle = 'CV for this job';
  static const String jobMatchLabel = 'Job match';
  static String jobMatchChange(int before, int after) =>
      'Job match $before% → $after%';
  static String tailorOutcomeUp(int points) =>
      'Your job match went up $points ${points == 1 ? 'point' : 'points'}';
  static const String tailorOutcomeSame = 'Your job match did not change';
  static const String tailorOutcomeDown = 'Your job match went down';
  static const String tailorOutcomeGained = 'Words gained';
  static const String tailorOutcomeStillMissing = 'Still missing';
  static const String tailorOutcomeNoGainBody =
      'Matching did not bring in any new words from this job post. '
      'Add the ones below only if they are true for you.';
  static const String tailorOutcomeDownBody =
      'The edits cover fewer of this job post\'s words than before. '
      'Add the ones below only if they are true for you.';
  static const String tailorOutcomeAllCovered =
      'Your CV covers every important word we found in this job post.';
  static const String tailorSummaryLabel = 'About me';
  static const String tailorAiTailored = 'Matched by AI';
  static const String tailorEdit = 'Edit';
  static const String tailorDone = 'Done';
  static const String tailorSkillsLabel = 'Skills to show for this job';
  static const String tailorSkillsEditHint = 'e.g. Excel, Tally, Communication';
  static const String tailorBulletsLabel = 'Experience — rewritten lines';
  static const String tailorBulletsReview =
      'Check each new line before you save. Keep only what is true.';
  static const String tailorBulletWas = 'Your original line';
  static const String tailorBulletNow = 'New line';
  static const String tailorCoverLetter = 'Cover letter';
  static const String tailorSaveExport = 'Save & download';
  static const String tailorSavesAsCopy =
      'Saves a new copy made for this job. Your original CV stays '
      'untouched.';
  static String tailorSavedSnack(String title) => 'Saved "$title".';
  static const String tailorMoreOptions = 'More options';
  static const String tailorPrint = 'Print';
  static const String tailorStartOver = 'Start over';
  static const String tailorStartOverTitle = 'Start over?';
  static const String tailorStartOverBody =
      'This clears the job post, the job match and your CV for this '
      'job. Your saved CVs are not affected.';
  static const String tailorCancel = 'Cancel';

  // Cover letter
  static const String coverLetterTitle = 'Cover letter';
  static const String coverLetterShare = 'Share';
  static const String coverLetterMoreOptions = 'More options';
  static const String coverLetterCopyToClipboard = 'Copy to clipboard';
  static String coverLetterAlignedTo(String target) => 'Aligned to $target';
  static const String coverLetterChangeDetails = 'Change details';
  static const String coverLetterTone = 'Tone';
  static const String coverLetterToneProfessional = 'Professional';
  static const String coverLetterToneFriendly = 'Friendly';
  static const String coverLetterToneConfident = 'Confident';
  static const String coverLetterEdit = 'Edit';
  static const String coverLetterDoneEditing = 'Done';
  static const String coverLetterRegenerate = 'Regenerate';
  static const String coverLetterExport = 'Download PDF';
  static const String coverLetterGenerating = 'Writing your cover letter...';
  static const String coverLetterSubject = 'Subject';
  static const String coverLetterCopy = 'Copy';
  static const String coverLetterSaveDraft = 'Save draft';
  static const String coverLetterLoading =
      'Loading CVs and cover letter drafts...';
  static const String coverLetterNewDraft = 'New draft';
  static const String coverLetterViewLetter = 'View letter';
  static const String coverLetterNewLetter = 'New letter';
  static const String coverLetterNewLetterTitle = 'Start a new letter?';
  static const String coverLetterNewLetterBody =
      'This letter is not saved yet. Download it first to keep a copy.';
  static const String coverLetterSetupTitle = 'Cover letter generator';
  static const String coverLetterSetupBody =
      'Generate editable cover letters, job application emails, and LinkedIn '
      'messages from a saved CV or a short summary of your own.';
  static const String coverLetterEditingDraft = 'Editing saved draft';
  static const String coverLetterNoCvs =
      'No saved CV found yet. You can still generate content manually, or '
      'create a CV first for stronger role-based results.';
  static String coverLetterSelectedCv(String title, String role) =>
      'Selected CV: $title • $role';
  static String coverLetterTailoredCv(String title) =>
      'Using the version of $title made for this job';
  static const String coverLetterCreateCv = 'Create CV';
  static const String coverLetterCreateAnotherCv = 'Create another CV';
  static const String coverLetterOpenSelectedCv = 'Open selected CV';
  static const String coverLetterRecentDrafts = 'Recent drafts';
  static String coverLetterDraftMeta(String type, String updated) =>
      '$type • Updated $updated';
  static String coverLetterDraftCv(String title) => 'Using CV: $title';
  static const String coverLetterOpenDraft = 'Open draft';
  static const String coverLetterDeleteDraft = 'Delete draft';
  static const String coverLetterDeleteTitle = 'Delete draft';
  static String coverLetterDeleteBody(String title) =>
      'Delete "$title" from local storage? This cannot be undone.';
  static const String coverLetterCancel = 'Cancel';
  static const String coverLetterDelete = 'Delete';
  static const String coverLetterOpenBadge = 'Open';
  static const String coverLetterCandidate = 'Candidate source';
  static const String coverLetterSelectCv = 'Select CV';
  static const String coverLetterManualCv =
      'No CV selected, use manual summary';
  static const String coverLetterOutputType = 'Output type';
  static const String coverLetterLanguage = 'Language';
  static const String coverLetterEnglish = 'English';
  static const String coverLetterBangla = 'Bangla';
  static const String coverLetterJobDetails = 'Job details';
  static const String coverLetterCompanyLabel = 'Company (optional)';
  static const String coverLetterCompanyHint = 'e.g. BRAC Bank, Shohoz';
  static const String coverLetterJobTitleLabel = 'Job title';
  static const String coverLetterJobTitleHint = 'e.g. Marketing Executive';
  static const String coverLetterJobPostLabel = 'Job post or job details';
  static const String coverLetterJobPostHint =
      'Paste responsibilities, skills, company expectations, or a short job '
      'description.';
  static const String coverLetterManagerLabel = 'Hiring manager name';
  static const String coverLetterManagerHint = 'e.g. Mr. Rahman (optional)';
  static const String coverLetterSummaryLabel = 'Candidate summary';
  static const String coverLetterSummaryHint =
      'Optional if a CV is selected. Add your strengths, projects or a '
      'short note about you.';
  static const String coverLetterSummaryNeeded =
      'Required when you are generating without a selected CV.';
  static const String coverLetterSummaryReuse =
      'Leave blank to reuse About me or Career goal from the selected '
      'CV.';
  static const String coverLetterGenerate = 'Generate';
  static const String coverLetterSubjectLabel = 'Subject line';
  static const String coverLetterSubjectHint = 'Application for the role';
  static const String coverLetterNameTitle = 'Your full name';
  static const String coverLetterNameBody =
      'Your CV has no name yet. Add it so the letter is signed with it.';
  static const String coverLetterNameLabel = 'Full name';
  static const String coverLetterNameContinue = 'Continue';

  // Paywall
  static const String paywallClose = 'Close';
  // Optional sheet after closing the paywall without buying.
  static const String paywallExitTitle = 'Before you go: what held you back?';
  static const String paywallExitBody =
      'Tap one. It helps us make CvMate better.';
  static const String paywallExitTooExpensive = 'Too expensive';
  static const String paywallExitJustLooking = 'Just looking';
  static const String paywallExitNeedLater = 'Need it later';
  static const String paywallExitMissingFeature = 'Missing a feature';
  static const String paywallExitNoteLabel = 'Anything to add? (optional)';
  static const String paywallExitSkip = 'Skip';
  // The outcome Pro sells. Every number comes from FreeTier.
  static const String paywallTitle =
      'A CV and cover letter made for every job you apply to';
  static const String paywallBodyPrefix = "You've used your ";
  static String paywallBodyEmphasis(int downloads) =>
      '$downloads free PDF downloads';
  static const String paywallBodySuffix =
      '. Go Pro, or pay once for just this CV.';
  // Opened from Profile, Restore or anywhere but an export or the AI quota.
  static const String paywallBodyNeutral =
      'Go Pro for every application, or pay once for a single CV.';
  // Opened because the AI uses ran out. No number: bought uses count too.
  static const String paywallTitleAiQuota = "You've used your free AI uses";
  static String paywallBodyAiQuota(int monthly) =>
      'Go Pro for $monthly AI uses a month and unlimited PDF downloads.';
  static const String paywallBenefitsLabel = 'With Pro';
  static const String paywallBenefitDownloads = 'Unlimited PDF downloads';
  static String paywallBenefitAiUses(int monthly) => '$monthly AI uses a month';
  static const String paywallBenefitMatch = 'Match every CV to a job';
  static const String paywallMonthly = 'Monthly';
  static const String paywallYearly = 'Yearly';
  static const String paywallPerMonth = '/mo';
  static const String paywallPerYear = '/yr';
  static String paywallSave(int percent) => 'SAVE $percent%';
  static String paywallTrial(int count, String unit) =>
      '$count-$unit free trial';
  static const String paywallOr = 'or';
  static const String paywallOneTimeTitle = 'Just this CV';
  static const String paywallNoSubscription = 'No subscription';
  static String paywallOneTimeSubtitle(int aiUses) =>
      'Download this CV as a PDF, plus $aiUses AI uses';
  static const String paywallOneTimeUnit = 'one-time';
  static const String paywallChoosePlan = 'Choose a plan';
  static const String paywallCtaSubscribe = 'Subscribe';
  static const String paywallCtaTrial = 'Start free trial';
  static String paywallCtaBuy(String price) => 'Buy for $price';
  static const String paywallCtaSignIn = 'Sign in to continue';
  static const String paywallCtaProcessing = 'Processing…';
  static const String paywallCtaActivating = 'Activating your plan…';
  static const String paywallRestore = 'Restore purchases';
  static const String paywallTerms = 'Terms of Use';
  static const String paywallPrivacy = 'Privacy Policy';
  static const String paywallLoading = 'Loading plans…';
  static const String paywallLoadFailed = "Couldn't load the plans";
  static const String paywallUnavailable =
      "Purchases aren't available on this device.";
  static const String paywallSignInNeeded =
      'Sign in first so your purchase stays with your account.';
  static const String paywallCancelled =
      'Purchase cancelled. Nothing was charged.';
  static const String paywallPending =
      'Your purchase is waiting for approval. It unlocks as soon as the store '
      'confirms it.';
  static const String paywallActivationSlow =
      'Payment received. Activating can take a minute — your plan updates '
      'automatically.';
  static const String paywallRestoredNothing =
      'No active subscription was found for this store account.';
  static const String paywallRestoreActivationSlow =
      'We found your plan. Activating it can take a minute — your plan '
      'updates automatically.';
  static const String paywallProActive =
      "You're Pro. Thanks for supporting "
      'CvMate!';
  static const String paywallPurchaseDone = 'Purchase complete.';
  static String paywallStoreAccount({required bool apple}) =>
      apple ? 'Apple ID' : 'Google Play account';

  /// The auto-renew terms Apple requires next to a subscription's price.
  static String paywallSubscriptionTerms({
    required String price,
    required bool yearly,
    required String account,
    String? trial,
  }) {
    final period = yearly ? 'year' : 'month';
    final start = trial == null
        ? '$price per $period. Payment is charged to your $account when you '
              'confirm the purchase.'
        : '$trial, then $price per $period. Payment is charged to your '
              '$account when the trial ends; cancel before then and you are '
              'not charged.';
    return '$start The subscription renews automatically for the same price '
        'and period unless auto-renew is turned off at least 24 hours before '
        'the end of the current period; the renewal is charged within the 24 '
        'hours before it ends. Manage or cancel it any time in your $account '
        'settings.';
  }

  static String paywallOneTimeTerms({
    required String price,
    required String account,
    required int aiUses,
  }) =>
      'One-time payment of $price, charged to your $account. Unlocks PDF '
      'downloads of one CV and adds $aiUses AI uses. No subscription, nothing '
      'renews.';

  // Account deletion (Settings)
  static const String deleteAccount = 'Delete account';
  static const String deleteAccountDeleting = 'Deleting…';
  static const String deleteAccountTitle = 'Delete your account?';
  static const String deleteAccountBody =
      'This permanently deletes your CvMate account: your CV backup, your '
      'plan and AI history on our server, and all CvMate data on this '
      "device. It can't be undone.";
  static String deleteAccountSubscriptionNote({required bool apple}) =>
      'Deleting your account does not cancel a subscription. If you have '
      'CvMate Pro, cancel it first in your '
      '${apple ? 'Apple ID' : 'Google Play'} settings.';
  static const String deleteAccountManageSubscriptions = 'Manage subscriptions';
  static const String deleteLocalDataTitle = 'Delete CvMate data?';
  static const String deleteLocalDataBody =
      "You're not signed in, so there's no account to delete. This removes "
      "all CvMate data from this device. It can't be undone.";
  static const String deleteAccountConfirm = 'Delete';
  static const String deleteAccountCancel = 'Cancel';
  static const String deleteAccountPasswordTitle = 'Confirm your password';
  static const String deleteAccountPasswordBody =
      'For your security, enter your password to delete your account.';
  static const String deleteAccountPasswordLabel = 'Password';
  static const String deleteAccountDone = 'Your account was deleted.';
  static const String deleteLocalDataDone =
      'CvMate data was removed from '
      'this device.';

  // ATS check
  static const String atsTitle = 'Check my CV';
  static const String atsCheckedNow = 'Checked just now';
  static const String atsLoading = 'Checking your CV...';
  static const String atsLoadErrorTitle = 'Could not check your CV';
  static const String atsNoCvTitle = 'No CV to check yet';
  static const String atsNoCvBody =
      'Create a CV first, then come back to see your CV score.';
  static const String atsCreateCv = 'Create CV';
  static const String atsNoSelectionTitle = 'No CV selected';
  static const String atsNoSelectionBody =
      'Reload the screen and choose a saved CV.';
  static const String atsHeadlineStrong = 'Strong';
  static const String atsHeadlineGood = 'Good';
  static const String atsHeadlineNeedsWork = 'Needs work';
  static String atsHeadline(String band, int fixes) => fixes == 0
      ? band
      : fixes == 1
      ? '$band, with 1 fix'
      : '$band, with $fixes fixes';
  static const String atsBodyStrong =
      'This CV reads well. Review the items below to polish it further.';
  static const String atsBodyGood =
      'Most employer software can read this CV. Fix the high-priority '
      'items first.';
  static const String atsBodyNeedsWork =
      'Some employer software may struggle to read this CV. Start with '
      'the high-priority items.';
  /// For a CV whose own design has a side column, whatever its score: it is
  /// never said to read well in employer software.
  static const String atsBodySideColumn =
      'This CV has a side column. Good for sending to a person. For online '
      'application forms, use one column.';
  static const String atsWhatToFix = 'What to fix';
  static const String atsFix = 'Fix';
  static const String atsSeverityHigh = 'HIGH';
  static const String atsSeverityMed = 'MED';
  static const String atsSeverityLow = 'LOW';
  static const String atsNoIssues = 'No issues found — nice work.';
  static String atsExample(String text) => 'Example: $text';
  static const String atsDisclaimer =
      'A guide, not a promise. Employers decide who they shortlist.';
  static const String atsCheckAgainstJob = 'Check against a job post';
  static const String atsMenuImproveWithAi = 'Improve About me with AI';
  static const String atsMenuOpenAiImprove = 'Open Improve with AI';
  static const String atsMenuApplySkills = 'Apply detected skills';
  static const String atsMenuCopySuggestions = 'Copy suggestions';
  static const String atsNeedsJobPost =
      'Add a job post first: tap "Add job post" above.';
  static const String atsJobPostLabel = 'Job post';
  static const String atsJobPostFromTailor = 'From job match';
  static const String atsJobPostAddedHere = 'Added here';
  static const String atsJobPostNone =
      'No job post. Your job match and AI help use only your CV.';
  static const String atsJobPostAdd = 'Add job post';
  static const String atsJobPostChange = 'Change';
  static const String atsJobPostClear = 'Clear';
  static const String atsJobPostSheetTitle = 'Job post for matching';
  static const String atsJobPostSheetHint = 'Paste the job post here';
  static const String atsJobPostSave = 'Use this job post';
  static const String atsAiSheetTitle = 'Improve with AI';
  static const String atsAiSheetBody =
      'Write an About me or Career goal with AI. Check it and keep only '
      'what is true.';
  static const String atsAiSuggestionLabel = 'AI suggestion';
  static const String atsAiGenerate = 'Generate';
  static const String atsAiGenerating = 'Generating...';
  static const String atsAiApply = 'Apply to CV';
  static const String atsAiCopy = 'Copy';

  // Interview prep
  static const String interviewTitle = 'Interview practice';
  static const String interviewLoading = 'Loading interview practice...';
  static const String interviewLoadErrorTitle =
      'Could not load interview practice';
  static String interviewContext({
    required bool fromCv,
    required String role,
    required String company,
  }) {
    final lead = fromCv ? 'From your CV' : 'From your target role';
    if (role.isEmpty) {
      return lead;
    }
    return company.isEmpty ? '$lead · $role' : '$lead · $role at $company';
  }

  static String interviewFilterAll(int count) => 'All $count';
  static String interviewQuestionLabel(String category, int number) =>
      '$category · Q$number';
  static const String interviewSuggestedAnswer = 'Suggested answer';
  static const String interviewStarSuffix = ' · STAR';
  static const String interviewNoAnswer = 'No suggested answer yet.';
  static const String interviewPractice = 'Practice answer';
  static const String interviewShowInBangla = 'বাংলায় দেখো';
  static const String interviewShowInEnglish = 'Show in English';
  static const String interviewGenerateMore = 'Generate more questions';
  static const String interviewGenerate = 'Generate questions';
  static const String interviewGenerating = 'Generating questions...';
  static String interviewMoreAdded(int count) =>
      count == 1 ? 'Added 1 new question.' : 'Added $count new questions.';
  static const String interviewNoNewQuestions =
      'No new questions this time. Try again or adjust the job details.';
  static const String interviewReplaceEditedTitle = 'Replace your answers?';
  static const String interviewReplaceEditedBody =
      'This replaces your edited answers. Continue?';
  static const String interviewReplaceEditedCancel = 'Keep my answers';
  static const String interviewReplaceEditedContinue = 'Continue';
  static const String interviewRegeneratedBangla =
      'Questions regenerated in Bangla.';
  static const String interviewRegeneratedEnglish =
      'Questions regenerated in English.';
  static const String interviewMoreOptions = 'More options';
  static const String interviewSaveSession = 'Save session';
  static const String interviewCopyAllQuestions = 'Copy all questions';
  static const String interviewCopyAllAnswers = 'Copy all answers';
  static const String interviewStartOver = 'Start over';
  static const String interviewSetupLabel = 'Set up your practice';
  static const String interviewNoCvSelected = 'No CV selected';
  static const String interviewWithoutCv = 'Continue without a CV';
  static const String interviewNoCvTitle = 'No saved CV yet';
  static const String interviewNoCvBody =
      'You can still practice with a target role and job post. A CV makes the '
      'questions more personal.';
  static const String interviewCreateCv = 'Create CV';
  static const String interviewRoleLabel = 'Target job title';
  static const String interviewRoleHint = 'e.g. Frontend Developer';
  static const String interviewCompanyLabel = 'Company';
  static const String interviewCompanyHint = 'e.g. Acme Inc.';
  static const String interviewJobPostLabel = 'Job post or details';
  static const String interviewJobPostHint =
      'Paste responsibilities, required skills or interview expectations.';
  static const String interviewTypeLabel = 'Interview type';
  static const String interviewLanguageLabel = 'Language';
  static const String interviewEnglish = 'English';
  static const String interviewBangla = 'Bangla';
  static const String interviewAnswerStyleLabel = 'Answer style';
  static const String interviewOptional = '(optional)';
  static const String interviewRecent = 'Recent sessions';
  static const String interviewQuickPractice = 'Quick practice';
  static const String interviewQuickPracticeBody =
      'Common questions you can rehearse any time.';
  static const String interviewCopyQuestion = 'Copy question';
  static const String interviewQuestionCopied = 'Question copied.';
  static const String interviewCopyAnswer = 'Copy answer';
  static const String interviewFavorite = 'Save favorite';
  static const String interviewUnfavorite = 'Remove favorite';
  static const String interviewPracticeTitle = 'Practice your answer';
  static const String interviewWhyItMatters = 'Why it matters';
  static String interviewAnswerTip(String tip) => 'Tip: $tip';
  static const String interviewYourAnswer = 'Your answer (editable)';
  static const String interviewTruthful =
      'Review everything before a real interview and never claim skills or '
      'experience you do not have.';

  // Job tracker
  static const String trackerTitle = 'My applications';
  static const String trackerAdd = 'Add application';
  static const String trackerSearch = 'Search applications';
  static const String trackerSearchHint = 'Company or job title';
  static const String trackerStatApplied = 'Applied';
  static const String trackerStatInterview = 'Interview';
  static const String trackerStatOffer = 'Offer';
  static const String trackerStatClosed = 'Closed';
  static const String trackerFilterAll = 'All';
  static const String trackerLoading = 'Loading your applications...';
  static const String trackerLoadErrorTitle = 'Could not load applications';
  static const String trackerLoadErrorBody =
      'Something went wrong. Please try again.';
  static const String trackerEmptyTitle = 'No applications yet';
  static const String trackerEmptyBody =
      'Add your first application to keep interviews, follow-ups and '
      'your CVs in one place.';
  static const String trackerNoMatchTitle = 'No matching applications';
  static const String trackerNoMatchBody =
      'Try another company, job title or status.';
  static const String trackerClearFilters = 'Clear filters';
  static const String trackerUntitledRole = 'Untitled role';
  static const String trackerUnknownCompany = 'Unknown company';
  static String trackerVia(String company, String source) =>
      '$company · via $source';
  static String trackerHintInterview(String when) =>
      'Interview $when · Practice now';
  static const String trackerToday = 'today';
  static const String trackerTomorrow = 'tomorrow';
  // A date the user picks to follow up; the app shows it in the tracker but
  // sends no notification (reminders are v1.1), so the labels say "plan".
  static const String trackerFollowUpPlanLabel = 'Plan to follow up on';
  static const String trackerFollowUpPlanRow = 'Follow up on';
  static const String trackerHintFollowUpDue =
      'Follow-up due · Send a follow-up';
  static String trackerHintApplied(int days) {
    final when = switch (days) {
      0 => 'Applied today',
      1 => 'Applied 1 day ago',
      _ => 'Applied $days days ago',
    };
    return days >= 7 ? '$when · Send a follow-up' : when;
  }

  // Profile & settings
  static const String profileTitle = 'Profile';
  static const String profileLoading = 'Loading account details...';
  static const String profileGuest = 'Guest';
  static const String profileGuestSubtitle = 'Using CvMate without an account';
  static const String planFree = 'Free';
  static const String planPro = 'Pro';
  static const String goProTitle = 'Go Pro';
  static const String goProBody =
      '100 AI uses a month and unlimited PDF downloads';
  static const String goProCta = 'See plans';
  static const String profilePreferences = 'Preferences';
  static const String profileAccount = 'Account';
  static const String profileAppLanguage = 'App language';
  static const String profileLanguageNote =
      'Saves your preferred language. The app itself is English-only for now.';
  static const String profileTheme = 'Theme';
  static const String themeLight = 'Light';
  static const String themeDark = 'Dark';
  static const String themeAuto = 'Auto';
  static const String themeComingSoon = 'Dark and Auto are coming soon.';
  static const String profileCloudBackup = 'Cloud backup';
  static const String profileCloudOn = 'On';
  static const String profileCloudOff = 'Off';
  static const String profileCloudOnNote = 'CVs backed up';
  static const String profileCloudOffNote = 'Sign in to back up your CVs';
  static const String profileComingSoon = 'Coming soon';
  static const String profilePrivacyTerms = 'Privacy & terms';
  static const String profileMoreSettings = 'More settings';
  static const String profileLogOut = 'Log out';
  static const String profileLogIn = 'Log in';
  static const String profileCreateAccount = 'Create account';
  static String profileVersion(String version) => 'CvMate $version';
  static const String profileHelp = 'Help';
  static const String profileReplayIntro = 'Replay intro';
  static const String guestBackupHint =
      'Your CVs are saved only on this device. Sign in to back them up.';
  static const String guestBackupSignIn = 'Sign in';

  // Settings: clear all data
  static const String clearDataTitle = 'Clear all local data';
  static const String clearDataBody =
      'This permanently removes saved CVs, cover letter drafts, job '
      'applications and interview practice sessions from this device. '
      'Theme and language preferences stay.\n\nThis cannot be undone.';
  static const String clearDataAlsoCloud = 'Also delete my CV cloud backup';
  static const String clearDataCloudKeptNote =
      'Your CVs stay in your cloud backup. They come back to this '
      'device the next time you open the app and are signed in.';
  static const String clearDataCloudDeletedNote =
      'Your CV backup is deleted from the cloud too, so nothing comes back.';
  static const String clearDataCancel = 'Cancel';
  static const String clearDataConfirm = 'Clear data';
  static const String clearDataDone =
      'Local career data cleared. Theme and language preferences were kept.';
  static const String clearDataDoneWithCloud =
      'Local career data and your CV cloud backup were deleted.';
  static const String clearDataFailed = 'Could not clear local data right now.';
  static const String clearDataCloudFailed =
      'Could not delete your cloud backup, so nothing was cleared. Check your '
      'connection and try again.';

  static const String logOutTitle = 'Log out';
  static const String logOutBody =
      'Log out now? Your CVs stay on this device but are hidden until you '
      'log in again.';
  static const String logOutCancel = 'Cancel';
  static const String legalClose = 'Close';
  static const String privacyPolicyTitle = 'Privacy Policy';
  // Shown only when the published page cannot be opened (no browser, no
  // connection). A short, true summary; the page itself is the policy.
  static const String privacyPolicyBody =
      'The full Privacy Policy could not be opened. In short:\n\n'
      '• Your CVs, cover letters, job applications and interview practice are '
      'stored on this device.\n'
      '• When you are signed in, a copy of your CVs is kept in your account '
      'so you can restore them.\n'
      '• AI features send only the CV text you choose to our server and to '
      'Anthropic (Claude), and only after you allow it.\n'
      '• Usage analytics and crash reports can be turned off in Settings > '
      'Privacy.\n\n'
      'Full policy: ${AppLinks.privacyPolicy}';
  static const String termsTitle = 'Terms of Use';
  static const String termsBody =
      'The full Terms of Use could not be opened. In short: CvMate helps you '
      'write CVs, cover letters and interview answers. AI suggestions can be '
      'wrong, so check everything before you send it and keep only what is '
      'true.\n\n'
      'Full terms: ${AppLinks.termsOfUse}';

  // Settings > About, Support, log out, account
  static const String aboutTagline = 'AI CV and job application assistant';
  static const String aboutBody =
      'CvMate helps job seekers build CVs, match them to job posts, '
      'write cover letters, practice for interviews and keep track of '
      'applications.';
  static String aboutVersion(String version) => 'Version: $version';
  static const String supportTitle = 'Support';
  static const String supportBody =
      'Need help? Use "Message the developer" below. We read every '
      'message, and if you allow it we reply to your sign-in email.';
  static const String settingsLogOutBody =
      'Log out of CvMate now? Your CVs stay on this device but are hidden '
      'until you log in again.';
  static const String settingsGuestModeBody =
      'You are using CvMate without an account. Your data stays on this '
      'device.';

  // More settings: sections and rows
  static const String settingsSectionAi = 'AI Settings';
  static const String settingsSectionData = 'Data Management';
  static const String settingsSectionAbout = 'About App';
  static const String settingsSectionLegal = 'Legal / Safety';
  static const String settingsSectionSupport = 'Support / Feedback';
  static const String settingsGuestMode = 'Guest / local mode';
  static const String settingsSignedIn = 'Signed in';
  static const String settingsLogin = 'Login';
  static const String settingsRegister = 'Register';
  static const String settingsResetPassword = 'Reset password';
  static const String settingsResetSending = 'Sending reset...';
  static const String settingsResetSent = 'Password reset email sent.';
  static const String settingsResetFailed =
      'Could not send a reset email right now.';
  static const String settingsLogout = 'Log out';
  static const String settingsLoggingOut = 'Logging out...';
  static const String settingsLoggedOut = 'Logged out successfully.';
  static const String settingsLogoutFailed = 'Could not log out right now.';
  static const String settingsSummaryError =
      'Could not load local data summary';
  static const String settingsSummaryErrorBody =
      'Something went wrong. Please try again.';
  static const String settingsSavedCvs = 'Saved CVs';
  static const String settingsCoverLetters = 'Cover letters';
  static const String settingsJobApplications = 'Job applications';
  static const String settingsInterviewSessions = 'Interview sessions';
  static const String settingsClearDataNote =
      'Clear all local data removes saved CVs, cover letter drafts, job '
      'applications and interview practice sessions from this device.';
  static const String settingsClearing = 'Clearing data...';
  static const String settingsVersion = 'Version';
  static const String settingsUnknownVersion = 'Unknown version';
  static const String settingsAiDisclaimer = 'AI disclaimer';
  static const String settingsAiDisclaimerTitle = 'AI Disclaimer';
  static const String settingsAiDisclaimerBody =
      'AI suggestions may contain mistakes.\n\nReview everything before '
      'sending.\n\nDo not add false skills, false experience, or fake '
      'achievements.';
  static const String settingsAtsDisclaimer = 'CV score note';
  static const String settingsAtsDisclaimerTitle = 'CV score note';
  static const String settingsAtsDisclaimerBody =
      'A good CV score can make your CV easier to read and closer to '
      'the job post. It does not promise you a job, a shortlist or an '
      'interview.';
  static const String settingsSupportContact = 'Support / contact';

  // My CVs: delete
  static String cvDeleteBodyLocal(String title) =>
      'Delete "$title" from this device? This cannot be undone.';
  static String cvDeleteBodyWithBackup(String title) =>
      'Delete "$title"? It is removed from this device and from your cloud '
      'backup. This cannot be undone.';

  // AI consent (App Store guideline 5.1.2) and the AI quota
  static const String aiConsentTitle = 'Use AI features?';
  static const String aiConsentBody =
      'AI features send the CV text you choose to our server and to Anthropic '
      '(Claude) to write suggestions. Passport number, date of birth, '
      'religion, marital status, gender and your photo are never sent. '
      'Anthropic does not use this data to train its models.';
  static const String aiConsentPrivacyLink = 'Privacy policy';
  static const String aiConsentAllow = 'Allow AI';
  static const String aiConsentNotNow = 'Not now';
  static const String aiFeaturesSetting = 'AI features';
  static const String aiFeaturesOnNote =
      'CV text you choose is sent to our server and Anthropic (Claude).';
  static const String aiFeaturesOffNote =
      'Off: AI asks for permission first and sends nothing until you '
      'allow it.';
  static String aiActionsLeft(int count) => 'AI uses left: $count';

  // AI result recovered after the app was closed mid-request
  static const String pendingAiReadyTitle = 'Your last result is ready';
  static const String pendingAiReadyBody =
      'The app closed before it arrived. You were not charged again.';
  static const String pendingAiCopy = 'Copy';
  static const String pendingAiCopied = 'Copied';
  static const String pendingAiClose = 'Close';

  // One-time survey on Home (after the 3rd export or day 7).
  static const String nextFeatureTitle = 'What should CvMate do next?';
  static const String nextFeatureBody = 'Tap one. We read every answer.';
  static const String nextFeatureJobAlerts = 'Job alerts that match my CV';
  static const String nextFeatureMoreTemplates = 'More CV designs';
  static const String nextFeatureInterviewPractice =
      'Interview practice with feedback';
  static const String nextFeatureMoreLanguages = 'More languages';
  static const String nextFeatureNoteLabel = 'Something else? (optional)';
  static const String nextFeatureSkip = 'Skip';

  // AI request whose answer was lost after it may have reached the server
  static const String aiResultUnconfirmed =
      'Your connection dropped before the result arrived. If it was '
      "created, you'll get it without a second charge: try again, or "
      'reopen the app.';

  // Builder coach marks (one-time tips)
  static String tipProgress(int steps) =>
      '$steps short steps, saved automatically.';
  static const String tipAiImprove =
      'Stuck? Tap here and AI writes a first draft you can edit.';
  static const String tipPreview = 'Tap the eye to preview your CV any time.';
  static const String tipGotIt = 'Got it';
  static const String tipDismiss = 'Dismiss tip';

  // Guest account sheet
  static const String accountPromptTitle =
      'Back up your CV and use AI — create a free account';
  static const String accountPromptBody =
      'Keep your CV safe if you change phones, and sign in on any device.';
  static String accountPromptFree(int aiActions, int exports) =>
      'Free includes $aiActions AI uses and $exports '
      '${exports == 1 ? 'PDF download' : 'PDF downloads'}.';
  static const String accountPromptCreate = 'Create account';
  static const String accountPromptLater = 'Later';

  // Home: Getting started checklist
  static const String checklistTitle = 'Getting started';
  static String checklistProgress(int done, int total) =>
      '$done of $total done';
  static const String checklistHide = 'Hide checklist';
  static const String checklistCreateCv = 'Create your CV';
  static const String checklistFillSections = 'Fill 3 sections';
  static const String checklistTryAi = 'Try Improve with AI';
  static const String checklistPickTemplate = 'Pick a design';
  static const String checklistExport = 'Download your PDF';
  static String checklistItemDone(String label) => '$label, done';

  // First export
  static const String firstExportTitle = 'Your CV is ready';
  static const String firstExportBody =
      'Send it to employers, or make a version for one job.';
  static const String firstExportShare = 'Share';
  static const String firstExportTailor = 'Match it to a job next';

  // Profile > How to use CvMate
  static const String howToTitle = 'How to use CvMate';
  static const String howToBuildTitle = 'Build your CV';
  static const String howToBuildBody =
      'Fill 7 short steps. Everything saves as you go.';
  static const String howToTemplatesTitle = 'Pick a design';
  static const String howToTemplatesBody =
      'Switch designs any time from the preview. Your words stay.';
  static const String howToAiTitle = 'Improve with AI';
  static const String howToAiBody =
      'AI drafts About me, job lines or skills. Edit them before you '
      'save.';
  static const String howToTailorTitle = 'Match my CV to a job';
  static const String howToTailorBody =
      'Paste a job post to get a version of your CV that fits it.';
  static const String howToAtsTitle = 'Check my CV';
  static const String howToAtsBody =
      'See your CV score and which words from a job post your CV is '
      'missing.';
  static const String howToExportTitle = 'Download and apply';
  static const String howToExportBody =
      'Download a clean PDF and share it straight from your phone.';
  static const String howToMore = 'More';
  static const String howToSendFeedback = 'Send feedback';

  // Privacy, rating and feedback (Settings)
  static const String privacySection = 'Privacy';
  static const String shareUsageAnalytics = 'Share usage analytics';
  static const String shareUsageAnalyticsNote =
      'Anonymous app usage and crash reports help us fix problems. Never your '
      'CV, job posts or messages. Turning this off stops it right away.';
  static const String rateCvMate = 'Rate CvMate';
  static const String rateCvMateFailed = 'Could not open the App Store.';
  // The ways into the feedback form (Profile, Home, More settings).
  static const String messageDeveloper = 'Message the developer';
  static const String messageDeveloperNote =
      'Stuck, or missing something? Message me — I read every message.';
  // The Profile card; the avatar shows the initial until a photo is added.
  static const String developerInitial = 'K';
  static const String developerCardTitle = "Hi, I'm Khokan — I build CvMate";
  static const String homeMessageDeveloper =
      'Got a problem or an idea? Tell the developer →';
  // Home, once, after the first successful export.
  static const String firstExportAskTitle =
      'Your first CV is ready 🎉 What would make CvMate better for you?';
  static const String firstExportAskTellMe = 'Tell me';
  static const String firstExportAskClose = 'Close';
  // Onboarding start screen footnote.
  static const String onboardingDeveloperNote =
      'Built by one developer in Dhaka. Tell me what you need anytime from '
      'Profile.';
  // After an update, once, when the version has release notes.
  static const String whatsNewTitle = 'You asked, we built';
  static const String whatsNewDone = 'Got it';
  static const String feedbackTitle = messageDeveloper;
  static const String feedbackIntro =
      'This goes directly to the developer of CvMate. Tell me what went wrong '
      "or what you'd like to see.";
  static const String feedbackCategoryLabel = 'What is it about?';
  static const String feedbackCategoryProblem = 'Problem';
  static const String feedbackCategoryIdea = 'Idea';
  static const String feedbackCategoryOther = 'Other';
  static const String feedbackMessageLabel = 'Your message';
  static const String feedbackMessageHint =
      'What happened, and what did you expect?';
  static const String feedbackMessageEmpty = 'Please write a short message.';
  static const String feedbackAttachDiagnostics =
      'Attach app info to help fix the problem';
  static const String feedbackAttachDiagnosticsNote =
      'App version, iOS version, device model and the names of your last 20 '
      'actions in the app. Never your CVs or messages.';
  static const String feedbackAllowReply =
      'You may reply to me at my sign-in email';
  static const String feedbackSend = 'Send';
  static const String feedbackSending = 'Sending…';
  static const String feedbackSendFailed =
      'Could not send your message. Please try again.';
  static const String feedbackThanksTitle = 'Got it — thanks!';
  static const String feedbackThanksBody =
      "If you allowed replies, I'll write back by email.";
  static const String feedbackDone = 'Done';
  // Under an AI error; opens the form with the action and error code.
  static const String aiFailureTellUs = 'Tell me what happened';
  static const String aiFailureTellUsShort = 'Tell me';
  static String feedbackAiFailurePrefill(String action, String code) =>
      'AI use: $action\nError code: $code\n\nWhat happened: ';
  // After an export, PDF, share or save failure: screen and error code only.
  static String feedbackAppFailurePrefill(String screen, String code) =>
      'Screen: $screen\nError code: $code\n\nWhat happened: ';

  // Profile > Help & feedback.
  static const String helpFeedbackTitle = 'Help & feedback';
  static const String helpFeedbackNote =
      'Report a bug, ask for a feature or vote on what comes next.';
  static const String helpFeedbackIntro =
      'Everything here goes straight to the developer of CvMate.';
  static const String helpReportBug = 'Report a bug';
  static const String helpReportBugNote = 'Something broke or looks wrong';
  static const String helpRequestFeature = 'Request a feature';
  static const String helpRequestFeatureNote = 'Tell us what CvMate should do';
  static const String helpShareFeedback = 'Share feedback';
  static const String helpShareFeedbackNote = 'Rate CvMate from 1 to 5';
  static const String helpVoteFeatures = 'Vote on features';
  static const String helpVoteFeaturesNote = "See what's planned and vote";
  static const String helpRateNote = 'Leave a rating on the store';
  static const String helpHowToNote = 'Short guides for every feature';

  // Report a bug.
  static const String bugIntro =
      'Tell us what went wrong. Please leave out passwords and personal '
      'details.';
  static const String bugWhatLabel = 'What happened?';
  static const String bugWhatHint =
      'E.g. The PDF was blank after I tapped Share.';
  static const String bugStepsLabel = 'What did you tap? (optional)';
  static const String bugStepsHint = '1. Open …\n2. Tap …';
  static const String feedbackStepsHeading = 'Steps:';
  static const String screenshotAdd = 'Add a screenshot';
  static const String screenshotNote =
      'One image, up to 2 MB. We remove hidden details such as location '
      'before storing it.';
  static const String screenshotRemove = 'Remove screenshot';
  static const String screenshotTooLarge =
      'That image is larger than 2 MB. Please pick a smaller one.';
  static const String screenshotFailed = 'Could not open that image.';

  // Request a feature.
  static const String featureIntro =
      'What should CvMate do for you? One idea per message helps us most.';
  static const String featureLabel = 'Your idea';
  static const String featureHint = 'E.g. A CV design for jobs in the Gulf.';

  // Share feedback and the one-question satisfaction prompt.
  static const String csatQuestion = 'How satisfied are you with CvMate?';
  static const String csatLowLabel = 'Not at all';
  static const String csatHighLabel = 'Very';
  static String csatScoreLabel(int score) => '$score out of 5';
  static const String shareFeedbackLabel = 'Anything to add? (optional)';
  static const String shareFeedbackHint =
      'What would make CvMate better for you?';
  static const String feedbackRatingOnly = 'No comment.';
  static const String csatNotNow = 'Not now';
  static const String csatThanksTitle = 'Thank you!';
  static const String csatThanksBody =
      'Glad CvMate helps. Good luck with your applications.';

  // Vote on features.
  static const String votingIntro =
      'Vote for what you want next. You can take your vote back any time.';
  static const String votingSignInTitle = 'Sign in to vote';
  static const String votingSignInBody =
      'Anyone can see the list. Voting needs an account, so each person '
      'counts once.';
  static const String votingSignIn = 'Sign in';
  static const String votingStatusPlanned = 'Planned';
  static const String votingStatusInProgress = 'In progress';
  static const String votingStatusShipped = 'Shipped';
  static String votingVotes(int votes) =>
      votes == 1 ? '1 vote' : '$votes votes';
  static const String votingVote = 'Vote';
  static const String votingVoted = 'Voted';
  static const String votingEmptyTitle = 'Nothing to vote on yet';
  static const String votingEmptyBody =
      'Check back soon, or tell us what you would like.';
  static const String votingLoadFailed = "Couldn't load the list.";
  static const String votingFailed =
      'Could not save your vote. Please try again.';
}
