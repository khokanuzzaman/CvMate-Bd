// Renders the key screens at 390×844 with the real brand fonts and writes PNGs
// to build/screenshots/ (gitignored) for visual review against docs/design/.
// It also guards against layout errors: any overflow or exception fails it.
import 'package:careermatebd/core/theme/app_colors.dart';
import 'package:careermatebd/core/theme/app_text_styles.dart';
import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/features/ats_checker/presentation/screens/ats_checker_screen.dart';
import 'package:careermatebd/features/auth/data/repositories/firebase_auth_repository_impl.dart';
import 'package:careermatebd/features/auth/presentation/screens/login_screen.dart';
import 'package:careermatebd/features/auth/presentation/screens/register_screen.dart';
import 'package:careermatebd/features/cv_builder/data/repositories/cv_repository_impl.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/cv_profile.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/cv_style.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/cv_template.dart';
import 'package:careermatebd/features/cv_builder/presentation/controllers/cv_builder_controller.dart';
import 'package:careermatebd/features/cv_builder/presentation/controllers/cv_builder_flow.dart';
import 'package:careermatebd/features/cv_builder/presentation/screens/cv_builder_screen.dart';
import 'package:careermatebd/features/cv_builder/presentation/screens/cv_preview_screen.dart';
import 'package:careermatebd/features/cv_builder/presentation/screens/cv_style_screen.dart';
import 'package:careermatebd/shared/services/pdf/cv_pdf_rasterizer.dart';
import 'package:careermatebd/features/cv_builder/presentation/screens/cv_template_screen.dart';
import 'package:careermatebd/features/cover_letter/data/repositories/cover_letter_repository_impl.dart';
import 'package:careermatebd/features/cover_letter/presentation/controllers/cover_letter_controller.dart';
import 'package:careermatebd/features/cover_letter/presentation/screens/cover_letter_screen.dart';
import 'package:careermatebd/features/home/presentation/screens/home_screen.dart';
import 'package:careermatebd/features/interview_prep/presentation/controllers/interview_prep_controller.dart';
import 'package:careermatebd/features/interview_prep/presentation/screens/interview_prep_screen.dart';
import 'package:careermatebd/features/job_tracker/data/repositories/job_application_repository_impl.dart';
import 'package:careermatebd/features/job_tracker/presentation/screens/job_application_details_screen.dart';
import 'package:careermatebd/features/job_tracker/presentation/screens/job_application_form_screen.dart';
import 'package:careermatebd/features/job_tracker/presentation/screens/job_tracker_screen.dart';
import 'package:careermatebd/features/profile/presentation/screens/profile_screen.dart';
import 'package:careermatebd/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:careermatebd/features/settings/presentation/controllers/settings_overview_controller.dart';
import 'package:careermatebd/shared/services/entitlement/entitlement_store.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:careermatebd/features/interview_prep/data/repositories/interview_prep_session_repository_impl.dart';
import 'package:careermatebd/features/guidance/presentation/screens/how_to_use_screen.dart';
import 'package:careermatebd/features/onboarding/presentation/screens/onboarding_personalize_screen.dart';
import 'package:careermatebd/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:careermatebd/features/onboarding/presentation/screens/onboarding_start_screen.dart';
import 'package:careermatebd/features/splash/presentation/screens/splash_screen.dart';
import 'package:careermatebd/features/subscription/presentation/screens/paywall_screen.dart';
import 'package:careermatebd/features/tailoring/presentation/screens/tailoring_screen.dart';
import 'package:careermatebd/shared/services/ai/mock_ai_career_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';

import 'package:careermatebd/shared/services/analytics/analytics_params.dart';
import 'package:careermatebd/features/cv_import/data/cv_pdf_source.dart';
import 'package:careermatebd/features/cv_import/presentation/controllers/cv_import_controller.dart';
import 'package:careermatebd/features/cv_import/presentation/screens/cv_import_screen.dart';

import '../features/cv_import/cv_import_test_support.dart';
import '../helpers/preview_pages.dart';
import '../helpers/fake_auth_repository.dart';
import '../helpers/core_flow_harness.dart';
import '../helpers/design_cv.dart';
import '../helpers/fake_ai_career_service.dart';
import '../helpers/fake_cv_repository.dart';
import '../helpers/builder_harness.dart';
import '../helpers/fake_interview_session_repository.dart';
import '../helpers/fake_settings_repository.dart';
import '../helpers/fake_job_application_repository.dart';
import '../helpers/screenshot_harness.dart';

Future<ProviderContainer> _containerWith(CvProfile profile) async {
  final container = ProviderContainer(
    overrides: [
      cvRepositoryProvider.overrideWithValue(FakeCvRepository([profile])),
      cvPdfRasterizerProvider.overrideWithValue(testPdfRasterizer()),
    ],
  );
  addTearDown(container.dispose);
  await container
      .read(cvBuilderControllerProvider.notifier)
      .loadDraft(profile.id);
  return container;
}

void main() {
  setUpAll(loadTestFonts);

  Future<void> expectCaptured(
    WidgetTester tester,
    GlobalKey key,
    String name,
  ) async {
    expect(tester.takeException(), isNull, reason: '$name rendered an error');
    final file = await saveScreenshot(tester, key, name);
    final size = pngSize(file);
    expect(size.width, 390 * 2, reason: name);
    expect(size.height, 844 * 2, reason: name);
    expect(file.lengthSync(), greaterThan(5000), reason: '$name looks blank');
  }

  test('the brand fonts are really loaded (not the placeholder font)', () {
    // The test placeholder font is monospaced-wide: "Ready to apply?" at 26px
    // would be 15 × 26 = 390px. Sora Bold is far narrower.
    final painter = TextPainter(
      text: TextSpan(text: 'Ready to apply?', style: AppTextStyles.h1),
      textDirection: TextDirection.ltr,
    )..layout();
    expect(painter.width, inInclusiveRange(150, 280));
  });

  test('৳ and Bangla text use the bundled Bengali font, not boxes', () {
    double width(String text, {bool fallback = true}) {
      final style = fallback
          ? AppTextStyles.body
          : AppTextStyles.body.copyWith(fontFamilyFallback: const <String>[]);
      final painter = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: TextDirection.ltr,
      )..layout();
      return painter.width;
    }

    // Without the fallback these glyphs are missing and drawn as one narrow
    // placeholder each; with it they get real Bengali glyph widths.
    expect(width('৳'), isNot(width('৳', fallback: false)));
    expect(width('বাংলা'), isNot(width('বাংলা', fallback: false)));
  });

  group('home + auth', () {
    testWidgets('home', (tester) async {
      useScreenshotSurface(tester);
      final auth = FakeAuthRepository();
      addTearDown(auth.dispose);
      await auth.signInWithEmailAndPassword(
        email: 'khokan@example.com',
        password: 'secret12',
      );
      final key = GlobalKey();

      await pumpScreenshotScreen(
        tester,
        key,
        const HomeScreen(),
        overrides: [
          authRepositoryProvider.overrideWithValue(auth),
          cvRepositoryProvider.overrideWithValue(
            FakeCvRepository([
              designCv(),
              designCv(
                id: 'cv-designer',
                title: 'Product Designer CV',
                template: CvTemplate.professional,
                updatedAt: DateTime.now().subtract(const Duration(days: 9)),
              ),
            ]),
          ),
        ],
      );
      await expectCaptured(tester, key, '01_home');
    });

    testWidgets('splash', (tester) async {
      useScreenshotSurface(tester);
      final key = GlobalKey();
      await pumpScreenshotScreen(tester, key, const SplashScreen());
      await expectCaptured(tester, key, '02_splash');
    });

    testWidgets('onboarding', (tester) async {
      useScreenshotSurface(tester);
      final key = GlobalKey();
      await pumpScreenshotScreen(tester, key, const OnboardingScreen());
      await expectCaptured(tester, key, '03_onboarding');
    });

    testWidgets('onboarding personalize', (tester) async {
      useScreenshotSurface(tester);
      final key = GlobalKey();
      await pumpScreenshotScreen(
        tester,
        key,
        const OnboardingPersonalizeScreen(),
      );
      await expectCaptured(tester, key, '03b_onboarding_personalize');
    });

    testWidgets('onboarding start', (tester) async {
      useScreenshotSurface(tester);
      final key = GlobalKey();
      await pumpScreenshotScreen(tester, key, const OnboardingStartScreen());
      await expectCaptured(tester, key, '03c_onboarding_start');
    });

    testWidgets('how to use CvMate', (tester) async {
      useScreenshotSurface(tester);
      final key = GlobalKey();
      await pumpScreenshotScreen(tester, key, const HowToUseScreen());
      await expectCaptured(tester, key, '24d_how_to_use');
    });

    testWidgets('login', (tester) async {
      useScreenshotSurface(tester);
      final auth = FakeAuthRepository();
      addTearDown(auth.dispose);
      final key = GlobalKey();
      await pumpScreenshotScreen(
        tester,
        key,
        const LoginScreen(),
        overrides: [authRepositoryProvider.overrideWithValue(auth)],
      );
      await expectCaptured(tester, key, '04_login');
    });

    testWidgets('register', (tester) async {
      useScreenshotSurface(tester);
      final auth = FakeAuthRepository();
      addTearDown(auth.dispose);
      final key = GlobalKey();
      await pumpScreenshotScreen(
        tester,
        key,
        const RegisterScreen(),
        overrides: [authRepositoryProvider.overrideWithValue(auth)],
      );
      await expectCaptured(tester, key, '05_register');
    });
  });

  group('cv builder steps', () {
    for (final (index, page) in CvBuilderFlow.pages.indexed) {
      testWidgets('step ${index + 1}: ${page.name}', (tester) async {
        useScreenshotSurface(tester);
        // The Personal design shows an empty form; every other page shows data.
        final container = await _containerWith(
          designCv(blankPersonal: page == CvBuilderPage.personal),
        );
        container
            .read(cvBuilderControllerProvider.notifier)
            .goToStep(page.entryStep.index);
        final key = GlobalKey();

        await pumpScreenshotScreen(
          tester,
          key,
          const CvBuilderScreen(),
          container: container,
        );
        await expectCaptured(
          tester,
          key,
          '${(index + 6).toString().padLeft(2, '0')}_builder_${index + 1}_${page.name}',
        );
      });
    }
  });

  // An empty CV for the Bangladesh market: shows the field hints and, where
  // the app has them, the Bangla helper lines (and checks the Bangla shapes).
  group('cv builder, Bangladesh market', () {
    for (final page in [
      CvBuilderPage.personal,
      CvBuilderPage.summary,
      CvBuilderPage.skills,
    ]) {
      testWidgets(page.name, (tester) async {
        useScreenshotSurface(tester);
        final container = await _containerWith(
          designCv(blankPersonal: true).copyWith(
            style: CvStyle.southAsia,
            professionalSummary: '',
            skills: const [],
          ),
        );
        container
            .read(cvBuilderControllerProvider.notifier)
            .goToStep(page.entryStep.index);
        final key = GlobalKey();

        await pumpScreenshotScreen(
          tester,
          key,
          const CvBuilderScreen(),
          container: container,
        );
        await expectCaptured(tester, key, 'bd_builder_${page.name}');
      });
    }
  });

  group('preview', () {
    testWidgets('preview', (tester) async {
      useScreenshotSurface(tester);
      final container = await _containerWith(designCv());
      final key = GlobalKey();

      await pumpScreenshotScreen(
        tester,
        key,
        const CvPreviewScreen(),
        container: container,
      );
      await waitForPreviewPages(tester, container);
      await expectCaptured(tester, key, '13_preview');
    });

    testWidgets('preview with review notes expanded', (tester) async {
      useScreenshotSurface(tester);
      final container = await _containerWith(
        designCv(withTraining: false, withLanguages: false),
      );
      final key = GlobalKey();

      await pumpScreenshotScreen(
        tester,
        key,
        const CvPreviewScreen(),
        container: container,
      );
      await waitForPreviewPages(tester, container);
      await tester.tap(find.text('2 things to fix'));
      await tester.pumpAndSettle();
      await expectCaptured(tester, key, '14_preview_notes');
    });

    testWidgets('template picker', (tester) async {
      useScreenshotSurface(tester);
      final container = await _containerWith(designCv());
      final key = GlobalKey();

      await pumpScreenshotScreen(
        tester,
        key,
        const CvTemplateScreen(),
        container: container,
      );
      // Let the thumbnails (bundled PNGs) decode, which is real async work.
      await tester.runAsync(() async {
        final context = tester.element(find.byType(CvTemplateScreen));
        for (final image in tester.widgetList<Image>(find.byType(Image))) {
          await precacheImage(image.image, context);
        }
      });
      await tester.pumpAndSettle();
      await expectCaptured(tester, key, '15_template_picker');
    });

    testWidgets('CV style: the selected card is plain behind its text', (
      tester,
    ) async {
      useScreenshotSurface(tester);
      final container = await _containerWith(designCv());
      final key = GlobalKey();

      await pumpScreenshotScreen(
        tester,
        key,
        const CvStyleScreen(),
        container: container,
      );
      await tester.tap(find.text(AppStrings.styleInternational));
      await tester.pumpAndSettle();
      await expectCaptured(tester, key, '15b_cv_style');

      // The empty strip between the icon and the text, top to bottom.
      final card = tester.getRect(
        find
            .ancestor(
              of: find.text(AppStrings.styleInternational),
              matching: find.byType(InkWell),
            )
            .first,
      );
      final icon = tester.getRect(find.byIcon(Icons.public_rounded));
      final text = tester.getRect(find.text(AppStrings.styleInternational));
      final colors = await pixelColumn(
        tester,
        key,
        x: text.left - 4,
        top: card.top + 4,
        bottom: card.bottom - 4,
      );
      expect(icon.right, lessThan(text.left - 4));
      expect(colors, {AppColors.surface});
    });
  });
  group('tailoring, cover letter, paywall', () {
    const jobPost =
        'We are hiring a Frontend Developer to build accessible, performant '
        'interfaces with React, JavaScript, TypeScript, Next.js, REST API and '
        'Git. Experience with CI/CD, design systems and Agile teams is a plus.';

    List<Override> overrides(FakeAiCareerService ai) => [
      cvRepositoryProvider.overrideWithValue(FakeCvRepository([designCv()])),
      aiCareerServiceProvider.overrideWithValue(ai),
      coverLetterRepositoryProvider.overrideWithValue(
        FakeCoverLetterRepository(),
      ),
    ];

    Future<GlobalKey> openTailoring(
      WidgetTester tester,
      FakeAiCareerService ai,
    ) async {
      useScreenshotSurface(tester);
      final key = GlobalKey();
      await pumpScreenshotScreen(
        tester,
        key,
        const TailoringScreen(),
        overrides: overrides(ai),
      );
      return key;
    }

    Future<void> tapText(WidgetTester tester, String text) async {
      await tester.tap(find.text(text));
      await tester.pumpAndSettle();
    }

    testWidgets('tailor 1: paste the job post', (tester) async {
      final key = await openTailoring(tester, FakeAiCareerService());
      await expectCaptured(tester, key, '16_tailor_1_paste');
    });

    testWidgets('tailor 2: match results', (tester) async {
      final key = await openTailoring(tester, FakeAiCareerService());
      await tester.enterText(find.byType(TextField).first, jobPost);
      await tester.pumpAndSettle();
      await tapText(tester, AppStrings.tailorAnalyze);
      await expectCaptured(tester, key, '17_tailor_2_match');
    });

    testWidgets('tailor 3: your tailored CV', (tester) async {
      final key = await openTailoring(tester, FakeAiCareerService());
      await tester.enterText(find.byType(TextField).first, jobPost);
      await tester.pumpAndSettle();
      await tapText(tester, AppStrings.tailorAnalyze);
      await tapText(tester, AppStrings.tailorTailorMyCv);
      await expectCaptured(tester, key, '18_tailor_3_result');
    });

    testWidgets('cover letter', (tester) async {
      useScreenshotSurface(tester);
      final ai = FakeAiCareerService();
      final key = GlobalKey();
      final container = ProviderContainer(overrides: overrides(ai));
      addTearDown(container.dispose);
      final letters = container.read(coverLetterControllerProvider.notifier);
      await letters.initialize();
      letters
        ..selectCv('cv-frontend')
        ..updateTargetCompany('Acme')
        ..updateJobTitle('Frontend Developer')
        ..updateJobDetails(jobPost);
      await letters.generateContent();

      await pumpScreenshotScreen(
        tester,
        key,
        const CoverLetterScreen(),
        container: container,
      );
      await expectCaptured(tester, key, '19_cover_letter');
    });

    // The paywall's variants: opened from anywhere, from a blocked PDF
    // download, and when the AI uses ran out (its own title).
    for (final (source, name) in [
      ('screenshot', '20_paywall'),
      ('cv_preview', '20b_paywall_download_limit'),
      ('ai_quota', '20c_paywall_ai_limit'),
    ]) {
      testWidgets('paywall, source=$source', (tester) async {
        useScreenshotSurface(tester);
        final key = GlobalKey();
        await pumpScreenshotScreen(tester, key, PaywallScreen(source: source));
        await expectCaptured(tester, key, name);
      });
    }
  });

  group('ats, interview, tracker, profile', () {
    testWidgets('ats check', (tester) async {
      useScreenshotSurface(tester);
      final key = GlobalKey();
      await pumpScreenshotScreen(
        tester,
        key,
        const AtsCheckerScreen(),
        overrides: [
          cvRepositoryProvider.overrideWithValue(
            FakeCvRepository([designCv()]),
          ),
        ],
      );
      await expectCaptured(tester, key, '21_ats_check');
    });

    testWidgets('interview prep', (tester) async {
      useScreenshotSurface(tester);
      final key = GlobalKey();
      final container = ProviderContainer(
        overrides: [
          cvRepositoryProvider.overrideWithValue(
            FakeCvRepository([designCv()]),
          ),
          aiCareerServiceProvider.overrideWithValue(FakeAiCareerService()),
          interviewPrepSessionRepositoryProvider.overrideWithValue(
            FakeInterviewSessionRepository(),
          ),
        ],
      );
      addTearDown(container.dispose);
      final prep = container.read(interviewPrepControllerProvider.notifier);
      await prep.initialize();
      prep.updateCompanyName('Acme');
      await prep.generateQuestions();

      await pumpScreenshotScreen(
        tester,
        key,
        const InterviewPrepScreen(),
        container: container,
      );
      await expectCaptured(tester, key, '22_interview_prep');
    });

    testWidgets('interview prep setup', (tester) async {
      useScreenshotSurface(tester);
      final key = GlobalKey();
      await pumpScreenshotScreen(
        tester,
        key,
        const InterviewPrepScreen(),
        overrides: [
          cvRepositoryProvider.overrideWithValue(
            FakeCvRepository([designCv()]),
          ),
          aiCareerServiceProvider.overrideWithValue(FakeAiCareerService()),
          interviewPrepSessionRepositoryProvider.overrideWithValue(
            FakeInterviewSessionRepository(),
          ),
        ],
      );
      await expectCaptured(tester, key, '22b_interview_prep_setup');
    });

    testWidgets('job tracker', (tester) async {
      useScreenshotSurface(tester);
      final key = GlobalKey();
      await pumpScreenshotScreen(
        tester,
        key,
        const JobTrackerScreen(),
        overrides: [
          jobApplicationRepositoryProvider.overrideWithValue(
            FakeJobApplicationRepository(designApplications()),
          ),
        ],
      );
      await expectCaptured(tester, key, '23_job_tracker');
    });

    testWidgets('job application details', (tester) async {
      useScreenshotSurface(tester);
      final key = GlobalKey();
      await pumpScreenshotScreen(
        tester,
        key,
        const JobApplicationDetailsScreen(applicationId: 'job-applied'),
        overrides: [
          jobApplicationRepositoryProvider.overrideWithValue(
            FakeJobApplicationRepository(designApplications()),
          ),
          cvRepositoryProvider.overrideWithValue(FakeCvRepository()),
          coverLetterRepositoryProvider.overrideWithValue(
            FakeCoverLetterRepository(),
          ),
        ],
      );
      await expectCaptured(tester, key, '24b_job_details');
    });

    testWidgets('job application form', (tester) async {
      useScreenshotSurface(tester);
      final key = GlobalKey();
      await pumpScreenshotScreen(
        tester,
        key,
        const JobApplicationFormScreen(),
        overrides: [
          jobApplicationRepositoryProvider.overrideWithValue(
            FakeJobApplicationRepository(),
          ),
          cvRepositoryProvider.overrideWithValue(
            FakeCvRepository([designCv()]),
          ),
          coverLetterRepositoryProvider.overrideWithValue(
            FakeCoverLetterRepository(),
          ),
        ],
      );
      await expectCaptured(tester, key, '24c_job_form');
    });

    testWidgets('profile & settings', (tester) async {
      useScreenshotSurface(tester);
      final auth = FakeAuthRepository(displayName: 'Ayesha Rahman');
      addTearDown(auth.dispose);
      await auth.signInWithEmailAndPassword(
        email: 'ayesha@email.com',
        password: 'secret12',
      );
      final key = GlobalKey();
      await pumpScreenshotScreen(
        tester,
        key,
        const ProfileScreen(),
        overrides: [
          authRepositoryProvider.overrideWithValue(auth),
          entitlementStoreProvider.overrideWithValue(FakeEntitlementStore()),
          settingsRepositoryProvider.overrideWithValue(
            FakeSettingsRepository(),
          ),
          packageInfoLoaderProvider.overrideWithValue(
            () async => PackageInfo(
              appName: 'CvMate',
              packageName: 'com.khokan.careermatebd',
              version: '1.0.0',
              buildNumber: '1',
            ),
          ),
        ],
      );
      await expectCaptured(tester, key, '24_profile');
    });
  });

  group('import my CV', () {
    final overrides = [
      cvPdfSourceProvider.overrideWithValue(FakePdfSource(text: cvText)),
      aiCareerServiceProvider.overrideWithValue(
        FakeImportAi(result: importedCv()),
      ),
      cvRepositoryProvider.overrideWithValue(FakeCvRepository()),
      cvImportNeedsSignInProvider.overrideWithValue(false),
    ];

    testWidgets('import intro', (tester) async {
      useScreenshotSurface(tester);
      final key = GlobalKey();
      await pumpScreenshotScreen(
        tester,
        key,
        const CvImportScreen(entry: CvImportEntry.cvList),
        overrides: overrides,
      );
      await expectCaptured(tester, key, '25_import_intro');
    });

    testWidgets('import review', (tester) async {
      useScreenshotSurface(tester);
      final key = GlobalKey();
      await pumpScreenshotScreen(
        tester,
        key,
        const CvImportScreen(entry: CvImportEntry.cvList),
        overrides: overrides,
      );
      await tester.tap(find.text(AppStrings.importCvChoose));
      await tester.pumpAndSettle();
      await expectCaptured(tester, key, '26_import_review');
    });
  });
}
