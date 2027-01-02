import 'package:careermatebd/app/app.dart';
import 'package:careermatebd/core/config/env_config.dart';
import 'package:careermatebd/features/design_studio/data/repositories/hive_cv_layout_repository.dart';
import 'package:careermatebd/features/design_studio/studio_gate.dart';
import 'package:careermatebd/features/subscription/data/paywall_exit_store.dart';
import 'package:careermatebd/firebase_options.dart';
import 'package:careermatebd/shared/services/app_check/app_check_service.dart';
import 'package:careermatebd/shared/services/crash/crash_reporter.dart';
import 'package:careermatebd/shared/services/entitlement/ai_entitlement_repository.dart';
import 'package:careermatebd/shared/services/guidance/guidance_store.dart';
import 'package:careermatebd/shared/services/review/csat_store.dart';
import 'package:careermatebd/shared/services/review/review_prompt_store.dart';
import 'package:careermatebd/shared/services/survey/next_feature_survey_store.dart';
import 'package:careermatebd/shared/services/whats_new/whats_new_store.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // `.env` holds debug-only switches (USE_MOCK_AI, USE_FAKE_BILLING) and the
  // public RevenueCat SDK key; never secret keys.
  await dotenv.load(fileName: '.env', isOptional: true);

  // Fail loudly rather than ship a release build with no HTTPS AI server.
  // (Release ignores USE_MOCK_AI, and the release builds refuse it anyway.)
  final aiProblem = EnvConfig.aiConfigurationProblem();
  if (aiProblem != null) {
    throw StateError(aiProblem);
  }
  // Nor a release build that cannot sell anything, or sells fake packages.
  final billingProblem = EnvConfig.billingConfigurationProblem();
  if (billingProblem != null) {
    throw StateError(billingProblem);
  }
  await Hive.initFlutter();
  await HiveNextFeatureSurveyStore.openBox();
  await HiveAiEntitlementCache.openBox();
  await HiveReviewPromptStore.openBox();
  await HiveCsatStore.openBox();
  await HivePaywallExitStore.openBox();
  await HiveGuidanceStore.openBox();
  await HiveWhatsNewStore.openBox();
  // Design Studio is debug-only for now: a release build never opens this.
  if (kStudioAvailable) {
    await HiveCvLayoutRepository.openBox();
  }

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await activateAppCheck();

  // Off until the telemetry bootstrap reads "Share usage analytics" (and
  // always off in debug builds unless ANALYTICS_DEBUG=true).
  final crashReporter = CrashReporter(sink: const FirebaseCrashSink());
  installCrashHandlers(crashReporter);

  runApp(
    ProviderScope(
      overrides: [crashReporterProvider.overrideWithValue(crashReporter)],
      child: const CareerMateApp(),
    ),
  );
}
