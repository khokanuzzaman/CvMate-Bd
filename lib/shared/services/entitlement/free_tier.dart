import 'package:careermatebd/shared/services/entitlement/entitlement_service.dart';

/// The free plan's limits, for copy that states them (the guest account
/// sheet). One place to read both numbers from:
/// - [exports] is the export gate's own [kFreeExportLimit].
/// - [aiActions] is display only: the AI server enforces the real number
///   (`FREE_LIFETIME_AI_ACTIONS` in cvmate-api); keep the two in step.
abstract final class FreeTier {
  static const int aiActions = 5;
  static const int exports = kFreeExportLimit;
}
