import 'package:careermatebd/shared/services/entitlement/entitlement_service.dart';

/// The plan limits, for copy that states them (the guest account sheet, the
/// paywall). One place to read every number from:
/// - [exports] is the export gate's own [kFreeExportLimit].
/// - The AI numbers are display only: the AI server enforces the real ones
///   (cvmate-api `src/quota/aiQuota.ts` and the `cvmate_one_cv` product in
///   `src/apps/cvmate/index.ts`); keep them in step.
abstract final class FreeTier {
  /// AI actions a free user gets in total (`FREE_LIFETIME_AI_ACTIONS`).
  static const int aiActions = 5;
  static const int exports = kFreeExportLimit;

  /// AI actions a Pro user gets each calendar month (`PRO_MONTHLY_AI_ACTIONS`).
  static const int proMonthlyAiActions = 100;

  /// AI actions one "Just this CV" purchase adds (`cvmate_one_cv.aiCredits`).
  static const int oneCvAiActions = 5;
}
