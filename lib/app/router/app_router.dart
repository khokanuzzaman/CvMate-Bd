import 'package:careermatebd/app/constants/app_constants.dart';
import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/app/router/app_route_observer.dart';
import 'package:careermatebd/app/router/route_names.dart';
import 'package:careermatebd/core/widgets/custom_error_view.dart';
import 'package:careermatebd/features/ats_checker/presentation/screens/ats_checker_screen.dart';
import 'package:careermatebd/features/auth/data/repositories/firebase_auth_repository_impl.dart';
import 'package:careermatebd/features/auth/presentation/controllers/auth_session_provider.dart';
import 'package:careermatebd/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:careermatebd/features/auth/presentation/screens/login_screen.dart';
import 'package:careermatebd/features/auth/presentation/screens/register_screen.dart';
import 'package:careermatebd/features/cover_letter/presentation/screens/cover_letter_screen.dart';
import 'package:careermatebd/features/dev/presentation/screens/component_gallery_screen.dart';
import 'package:careermatebd/features/cv_builder/presentation/screens/ai_improve_screen.dart';
import 'package:careermatebd/features/cv_builder/presentation/screens/cv_builder_screen.dart';
import 'package:careermatebd/features/cv_builder/presentation/screens/cv_list_screen.dart';
import 'package:careermatebd/features/cv_builder/presentation/screens/cv_preview_screen.dart';
import 'package:careermatebd/features/cv_builder/presentation/screens/cv_declaration_screen.dart';
import 'package:careermatebd/features/cv_builder/presentation/screens/cv_sections_screen.dart';
import 'package:careermatebd/features/cv_builder/presentation/screens/cv_style_screen.dart';
import 'package:careermatebd/features/cv_builder/presentation/screens/cv_template_screen.dart';
import 'package:careermatebd/features/design_studio/presentation/screens/studio_editor_screen.dart';
import 'package:careermatebd/features/design_studio/studio_gate.dart';
import 'package:careermatebd/features/guidance/presentation/screens/how_to_use_screen.dart';
import 'package:careermatebd/features/home/presentation/screens/home_screen.dart';
import 'package:careermatebd/features/interview_prep/presentation/screens/interview_prep_screen.dart';
import 'package:careermatebd/features/job_tracker/presentation/screens/job_application_details_screen.dart';
import 'package:careermatebd/features/job_tracker/presentation/screens/job_application_form_screen.dart';
import 'package:careermatebd/features/job_tracker/presentation/screens/job_tracker_screen.dart';
import 'package:careermatebd/features/onboarding/presentation/controllers/onboarding_seen_controller.dart';
import 'package:careermatebd/features/onboarding/presentation/screens/onboarding_personalize_screen.dart';
import 'package:careermatebd/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:careermatebd/features/onboarding/presentation/screens/onboarding_start_screen.dart';
import 'package:careermatebd/features/profile/presentation/screens/profile_screen.dart';
import 'package:careermatebd/features/settings/presentation/screens/settings_screen.dart';
import 'package:careermatebd/features/splash/presentation/screens/splash_screen.dart';
import 'package:careermatebd/features/subscription/presentation/screens/paywall_screen.dart';
import 'package:careermatebd/features/tailoring/presentation/screens/tailoring_screen.dart';
import 'package:careermatebd/features/feedback/presentation/screens/feature_voting_screen.dart';
import 'package:careermatebd/features/feedback/presentation/screens/feedback_screen.dart';
import 'package:careermatebd/features/feedback/presentation/screens/help_feedback_screen.dart';
import 'package:careermatebd/features/feedback/presentation/screens/user_voice_form_screen.dart';
import 'package:careermatebd/shared/services/analytics/analytics_route_observer.dart';
import 'package:careermatebd/shared/services/analytics/analytics_service.dart';
import 'package:flutter/foundation.dart';
import 'package:careermatebd/features/cv_import/presentation/screens/cv_import_screen.dart';
import 'package:careermatebd/shared/services/analytics/analytics_params.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

final _splashGateProvider = FutureProvider<void>((ref) async {
  final minimumSplash = Future<void>.delayed(AppConstants.splashDuration);
  // Resolve the first-run flag during the splash so the redirect below can read
  // it synchronously.
  await ref.read(onboardingSeenControllerProvider.future);
  await minimumSplash;
});

/// The app's single [GoRouter]. It is built once: sign-in, sign-out and the
/// end of the splash only re-run [GoRouter.redirect] (through
/// `refreshListenable`). Rebuilding the router on every auth change used to
/// throw away the whole navigation stack mid-flow, so a screen that was
/// still awaiting (e.g. Settings > Delete account) lost its context and
/// never showed its result.
final appRouterProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref
    ..listen(authSessionProvider, (_, _) => refresh.value++)
    ..listen(_splashGateProvider, (_, _) => refresh.value++);

  final router = GoRouter(
    initialLocation: RouteNames.splashPath,
    refreshListenable: refresh,
    observers: [
      AnalyticsRouteObserver(ref.read(analyticsServiceProvider)),
      ref.read(appRouteObserverProvider),
    ],
    redirect: (context, state) {
      final authSession = ref.read(authSessionProvider);
      final currentUser =
          authSession.asData?.value ??
          ref.read(authRepositoryProvider).currentUser;
      final isLoggedIn = currentUser != null;
      final isAuthLoading = authSession.isLoading && currentUser == null;
      final isSplashReady = ref.read(_splashGateProvider).hasValue;
      final isOnboardingSeen =
          ref.read(onboardingSeenControllerProvider).asData?.value ?? false;
      final location = state.matchedLocation;
      final isSplashRoute = location == RouteNames.splashPath;
      final isPublicAuthRoute =
          location.startsWith(RouteNames.onboardingPath) ||
          location == RouteNames.loginPath ||
          location == RouteNames.registerPath ||
          location == RouteNames.forgotPasswordPath;

      if (isSplashRoute) {
        if (!isSplashReady || isAuthLoading) {
          return null;
        }
        if (isLoggedIn) {
          return RouteNames.homePath;
        }
        return isOnboardingSeen
            ? RouteNames.loginPath
            : RouteNames.onboardingPath;
      }

      if (isLoggedIn && isPublicAuthRoute) {
        return RouteNames.homePath;
      }

      return null;
    },
    routes: [
      GoRoute(
        path: RouteNames.splashPath,
        name: RouteNames.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: RouteNames.onboardingPath,
        name: RouteNames.onboarding,
        builder: (context, state) => const OnboardingScreen(),
        routes: [
          GoRoute(
            path: 'personalize',
            name: RouteNames.onboardingPersonalize,
            builder: (context, state) => const OnboardingPersonalizeScreen(),
          ),
          GoRoute(
            path: 'start',
            name: RouteNames.onboardingStart,
            builder: (context, state) => const OnboardingStartScreen(),
          ),
        ],
      ),
      GoRoute(
        path: RouteNames.introReplayPath,
        name: RouteNames.introReplay,
        builder: (context, state) => const OnboardingScreen(replay: true),
      ),
      GoRoute(
        path: RouteNames.howToUsePath,
        name: RouteNames.howToUse,
        builder: (context, state) => const HowToUseScreen(),
      ),
      GoRoute(
        path: RouteNames.homePath,
        name: RouteNames.home,
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: RouteNames.settingsPath,
        name: RouteNames.settings,
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: RouteNames.loginPath,
        name: RouteNames.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: RouteNames.registerPath,
        name: RouteNames.register,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: RouteNames.forgotPasswordPath,
        name: RouteNames.forgotPassword,
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: RouteNames.profilePath,
        name: RouteNames.profile,
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: RouteNames.cvListPath,
        name: RouteNames.cvList,
        builder: (context, state) => const CvListScreen(),
      ),
      GoRoute(
        path: RouteNames.cvBuilderPath,
        name: RouteNames.cvBuilder,
        builder: (context, state) => const CvBuilderScreen(),
      ),
      GoRoute(
        path: RouteNames.cvPreviewPath,
        name: RouteNames.cvPreview,
        builder: (context, state) => const CvPreviewScreen(),
      ),
      GoRoute(
        path: RouteNames.cvImportPath,
        name: RouteNames.cvImport,
        builder: (context, state) => CvImportScreen(
          entry: CvImportEntry.parse(state.uri.queryParameters['entry']),
        ),
      ),
      GoRoute(
        path: RouteNames.cvTemplatePath,
        name: RouteNames.cvTemplate,
        builder: (context, state) => const CvTemplateScreen(),
      ),
      GoRoute(
        path: RouteNames.cvSectionsPath,
        name: RouteNames.cvSections,
        builder: (context, state) => CvSectionsScreen(
          openedFromBuilder: state.uri.queryParameters['from'] == 'builder',
        ),
      ),
      GoRoute(
        path: RouteNames.cvStylePath,
        name: RouteNames.cvStyle,
        builder: (context, state) => CvStyleScreen(
          openBuilderAfter: state.uri.queryParameters['from'] == 'new',
        ),
      ),
      GoRoute(
        path: RouteNames.cvDeclarationPath,
        name: RouteNames.cvDeclaration,
        builder: (context, state) => const CvDeclarationScreen(),
      ),
      GoRoute(
        path: RouteNames.aiImprovePath,
        name: RouteNames.aiImprove,
        builder: (context, state) => const AiImproveScreen(),
      ),
      GoRoute(
        path: RouteNames.coverLetterPath,
        name: RouteNames.coverLetter,
        builder: (context, state) => const CoverLetterScreen(),
      ),
      GoRoute(
        path: RouteNames.jobTrackerPath,
        name: RouteNames.jobTracker,
        builder: (context, state) => const JobTrackerScreen(),
      ),
      GoRoute(
        path: RouteNames.jobApplicationFormPath,
        name: RouteNames.jobApplicationForm,
        builder: (context, state) => JobApplicationFormScreen(
          applicationId: state.uri.queryParameters['id'],
        ),
      ),
      GoRoute(
        path: RouteNames.jobApplicationDetailsPath,
        name: RouteNames.jobApplicationDetails,
        builder: (context, state) => JobApplicationDetailsScreen(
          applicationId: state.uri.queryParameters['id'],
        ),
      ),
      GoRoute(
        path: RouteNames.interviewPrepPath,
        name: RouteNames.interviewPrep,
        builder: (context, state) => const InterviewPrepScreen(),
      ),
      GoRoute(
        path: RouteNames.atsCheckerPath,
        name: RouteNames.atsChecker,
        builder: (context, state) => const AtsCheckerScreen(),
      ),
      GoRoute(
        path: RouteNames.tailoringPath,
        name: RouteNames.tailoring,
        builder: (context, state) => const TailoringScreen(),
      ),
      // Dev-only: component gallery, registered only in debug builds.
      if (kDebugMode)
        GoRoute(
          path: RouteNames.componentGalleryPath,
          name: RouteNames.componentGallery,
          builder: (context, state) => const ComponentGalleryScreen(),
        ),
      // Design Studio's editor: debug builds only until it is released.
      if (kStudioAvailable)
        GoRoute(
          path: RouteNames.studioEditorPath,
          name: RouteNames.studioEditor,
          builder: (context, state) => const StudioEditorScreen(),
        ),
      GoRoute(
        path: RouteNames.feedbackPath,
        name: RouteNames.feedback,
        builder: (context, state) => FeedbackScreen.fromExtra(state.extra),
      ),
      GoRoute(
        path: RouteNames.helpFeedbackPath,
        name: RouteNames.helpFeedback,
        builder: (context, state) => const HelpFeedbackScreen(),
      ),
      GoRoute(
        path: RouteNames.reportBugPath,
        name: RouteNames.reportBug,
        builder: (context, state) =>
            UserVoiceFormScreen.fromExtra(UserVoiceForm.bug, state.extra),
      ),
      GoRoute(
        path: RouteNames.requestFeaturePath,
        name: RouteNames.requestFeature,
        builder: (context, state) => UserVoiceFormScreen.fromExtra(
          UserVoiceForm.featureRequest,
          state.extra,
        ),
      ),
      GoRoute(
        path: RouteNames.shareFeedbackPath,
        name: RouteNames.shareFeedback,
        builder: (context, state) =>
            UserVoiceFormScreen.fromExtra(UserVoiceForm.feedback, state.extra),
      ),
      GoRoute(
        path: RouteNames.voteFeaturesPath,
        name: RouteNames.voteFeatures,
        builder: (context, state) => const FeatureVotingScreen(),
      ),
      GoRoute(
        path: RouteNames.paywallPath,
        name: RouteNames.paywall,
        builder: (context, state) =>
            PaywallScreen(source: state.uri.queryParameters['source']),
      ),
    ],
    errorBuilder: (context, state) {
      return Scaffold(
        body: SafeArea(
          child: CustomErrorView(
            title: AppStrings.routeErrorTitle,
            message: '${AppStrings.routeErrorMessage}\n${state.uri}',
          ),
        ),
      );
    },
  );
  ref.onDispose(() {
    router.dispose();
    refresh.dispose();
  });
  return router;
});
