import 'package:careermatebd/features/cv_builder/domain/entities/cv_style.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/cv_template.dart';
import 'package:careermatebd/features/cv_builder/presentation/controllers/cv_builder_step.dart';
import 'package:careermatebd/features/guidance/domain/builder_tips.dart';
import 'package:careermatebd/features/guidance/domain/getting_started.dart';
import 'package:careermatebd/shared/services/analytics/analytics_params.dart';
import 'package:flutter/foundation.dart';

export 'package:careermatebd/shared/services/analytics/analytics_params.dart';

/// One analytics event: a fixed name and enum-only parameters.
///
/// Build events only through the factories below; each one is listed in
/// [AnalyticsSchema] and in docs/ANALYTICS_EVENTS.md.
class AnalyticsEvent {
  const AnalyticsEvent._(this.name, [this.params = const {}]);

  final String name;

  /// Values are enum wire strings or small ints, never free text.
  final Map<String, Object> params;

  /// Any name and parameters, for tests of [AnalyticsSchema] only.
  @visibleForTesting
  const AnalyticsEvent.raw(this.name, this.params);

  static const appOpen = AnalyticsEvent._('app_open');

  /// [card]: 1–3, the welcome card on screen.
  factory AnalyticsEvent.onboardingView(int card) =>
      AnalyticsEvent._('onboarding_view', {'card': card});

  factory AnalyticsEvent.onboardingSkip(int atCard) =>
      AnalyticsEvent._('onboarding_skip', {'at_card': atCard});

  factory AnalyticsEvent.onboardingGoal(GoalProperty goal) =>
      AnalyticsEvent._('onboarding_goal', {'goal': goal.wire});

  factory AnalyticsEvent.onboardingMarket(MarketProperty market) =>
      AnalyticsEvent._('onboarding_market', {'market': market.wire});

  factory AnalyticsEvent.onboardingComplete(OnboardingPath path) =>
      AnalyticsEvent._('onboarding_complete', {'path': path.wire});

  factory AnalyticsEvent.tipShown(BuilderTip tip) =>
      AnalyticsEvent._('tip_shown', {'tip_id': _snake(tip.name)});

  factory AnalyticsEvent.tipDismissed(BuilderTip tip) =>
      AnalyticsEvent._('tip_dismissed', {'tip_id': _snake(tip.name)});

  static const accountPromptShown = AnalyticsEvent._('account_prompt_shown');
  static const accountPromptAccepted = AnalyticsEvent._(
    'account_prompt_accepted',
  );
  static const accountPromptLater = AnalyticsEvent._('account_prompt_later');

  factory AnalyticsEvent.checklistItemDone(ChecklistItem item) =>
      AnalyticsEvent._('checklist_item_done', {'item': _snake(item.name)});

  static const checklistDismissed = AnalyticsEvent._('checklist_dismissed');
  static const firstCvCreated = AnalyticsEvent._('first_cv_created');
  static const firstAiUsed = AnalyticsEvent._('first_ai_used');
  static const firstExport = AnalyticsEvent._('first_export');

  factory AnalyticsEvent.signUp(AuthMethod method) =>
      AnalyticsEvent._('sign_up', {'method': method.wire});

  factory AnalyticsEvent.login(AuthMethod method) =>
      AnalyticsEvent._('login', {'method': method.wire});

  static const logout = AnalyticsEvent._('logout');

  factory AnalyticsEvent.cvCreated(CvStyle style) =>
      AnalyticsEvent._('cv_created', {'style': _snake(style.name)});

  /// The import screen opened; a guest sees the sign-in step.
  factory AnalyticsEvent.cvImportStart(
    CvImportEntry entry,
    AccountKind account,
  ) => AnalyticsEvent._('cv_import_start', {
    'entry': entry.wire,
    'account': account.wire,
  });

  factory AnalyticsEvent.cvImportFile(CvImportFileResult result) =>
      AnalyticsEvent._('cv_import_file', {'result': result.wire});

  /// The reviewed CV was saved as a new CV.
  factory AnalyticsEvent.cvImportSaved(CvImportEntry entry) =>
      AnalyticsEvent._('cv_import_saved', {'entry': entry.wire});

  factory AnalyticsEvent.cvSectionCompleted(CvBuilderStep section) =>
      AnalyticsEvent._('cv_section_completed', {
        'section': _snake(section.name),
      });

  factory AnalyticsEvent.templateSelected(CvTemplate template) =>
      AnalyticsEvent._('template_selected', {
        'template_id': _snake(template.name),
      });

  factory AnalyticsEvent.atsCheckRun(AtsCheckKind kind, int score) =>
      AnalyticsEvent._('ats_check_run', {
        'kind': kind.wire,
        'score_bucket': ScoreBucket.of(score).wire,
      });

  /// [before] / [after]: the job match percentage (0-100) of the CV before and
  /// after tailoring, from the same scorer. Never adjusted.
  factory AnalyticsEvent.tailorResult({
    required int before,
    required int after,
  }) => AnalyticsEvent._('tailor_result', {'before': before, 'after': after});

  static const aiConsentShown = AnalyticsEvent._('ai_consent_shown');

  factory AnalyticsEvent.aiConsentResult(ConsentResult result) =>
      AnalyticsEvent._('ai_consent_result', {'result': result.wire});

  factory AnalyticsEvent.aiActionStart(AiAction action) =>
      AnalyticsEvent._('ai_action_start', {'action': action.wire});

  factory AnalyticsEvent.aiActionResult(
    AiAction action,
    AiResult result,
    Duration latency,
  ) => AnalyticsEvent._('ai_action_result', {
    'action': action.wire,
    'result': result.wire,
    'latency_bucket': LatencyBucket.of(latency).wire,
  });

  factory AnalyticsEvent.quotaExhausted(AiAction action) =>
      AnalyticsEvent._('quota_exhausted', {'action': action.wire});

  factory AnalyticsEvent.paywallView(PaywallSource source) =>
      AnalyticsEvent._('paywall_view', {'source': source.wire});

  factory AnalyticsEvent.paywallExitReason(
    PaywallExitReason reason,
    PaywallSource source,
  ) => AnalyticsEvent._('paywall_exit_reason', {
    'reason': reason.wire,
    'source': source.wire,
  });

  factory AnalyticsEvent.purchaseStart(PurchasePackage package) =>
      AnalyticsEvent._('purchase_start', {'package': package.wire});

  factory AnalyticsEvent.purchaseResult(
    PurchaseResult result,
    PurchasePackage package,
  ) => AnalyticsEvent._('purchase_result', {
    'result': result.wire,
    'package': package.wire,
  });

  factory AnalyticsEvent.restoreResult(RestoreResult result) =>
      AnalyticsEvent._('restore_result', {'result': result.wire});

  factory AnalyticsEvent.exportStart(
    ExportSource source,
    ExportFormat format,
  ) => AnalyticsEvent._('export_start', {
    'source': source.wire,
    'format': format.wire,
  });

  /// [gate] only when [result] is [ExportResult.ok].
  factory AnalyticsEvent.exportResult(
    ExportSource source,
    ExportFormat format,
    ExportResult result, {
    ExportGate? gate,
  }) => AnalyticsEvent._('export_result', {
    'source': source.wire,
    'format': format.wire,
    'result': result.wire,
    'gate': ?gate?.wire,
  });

  factory AnalyticsEvent.reviewPromptRequested(ReviewTrigger trigger) =>
      AnalyticsEvent._('review_prompt_requested', {'trigger': trigger.wire});

  /// [entry] is null only when the form opens without one (a deep link).
  factory AnalyticsEvent.feedbackOpen(FeedbackEntry? entry) =>
      AnalyticsEvent._('feedback_open', {'entry': ?entry?.wire});

  factory AnalyticsEvent.nextFeatureVote(NextFeatureChoice choice) =>
      AnalyticsEvent._('next_feature_vote', {'choice': choice.wire});

  factory AnalyticsEvent.feedbackSent(
    FeedbackCategory type, {
    required bool diagnostics,
  }) => AnalyticsEvent._('feedback_sent', {
    'type': type.wire,
    'diagnostics': YesNo.of(diagnostics).wire,
  });

  /// [score]: 1-5, the one-question satisfaction prompt.
  factory AnalyticsEvent.csatSubmitted(int score) =>
      AnalyticsEvent._('csat_submitted', {'score': score});

  /// [featureId]: the server's id of a listed feature; [on]: voted (true)
  /// or took the vote back.
  factory AnalyticsEvent.featureVote(int featureId, {required bool on}) =>
      AnalyticsEvent._('feature_vote', {
        'feature_id': featureId,
        'on': YesNo.of(on).wire,
      });

  /// [version]: the app version as a number (`1.2.3` is 10203).
  factory AnalyticsEvent.whatsNewShown(int version) =>
      AnalyticsEvent._('whats_new_shown', {'version': version});

  factory AnalyticsEvent.accountDeleteStart(AccountKind account) =>
      AnalyticsEvent._('account_delete_start', {'account': account.wire});

  factory AnalyticsEvent.accountDeleteResult(
    AccountKind account,
    DeleteResult result,
  ) => AnalyticsEvent._('account_delete_result', {
    'account': account.wire,
    'result': result.wire,
  });

  @override
  String toString() => 'AnalyticsEvent($name, $params)';
}

/// The allowed parameters and values of every event. [AnalyticsService]
/// refuses anything else (an assert in debug and tests, dropped in release).
abstract final class AnalyticsSchema {
  static Set<String> _wires(List<AnalyticsValue> values) => {
    for (final value in values) value.wire,
  };

  static Set<String> _names(List<Enum> values) => {
    for (final value in values) _snake(value.name),
  };

  /// Allowed values per parameter: a set of strings, or an inclusive int
  /// range as `(min, max)`.
  static final Map<String, Map<String, Object>> events = {
    'app_open': {},
    'onboarding_view': {'card': (1, 3)},
    'onboarding_skip': {'at_card': (1, 3)},
    'onboarding_goal': {'goal': _wires(GoalProperty.values)},
    'onboarding_market': {'market': _wires(MarketProperty.values)},
    'onboarding_complete': {'path': _wires(OnboardingPath.values)},
    'tip_shown': {'tip_id': _names(BuilderTip.values)},
    'tip_dismissed': {'tip_id': _names(BuilderTip.values)},
    'account_prompt_shown': {},
    'account_prompt_accepted': {},
    'account_prompt_later': {},
    'checklist_item_done': {'item': _names(ChecklistItem.values)},
    'checklist_dismissed': {},
    'first_cv_created': {},
    'first_ai_used': {},
    'first_export': {},
    'sign_up': {'method': _wires(AuthMethod.values)},
    'login': {'method': _wires(AuthMethod.values)},
    'logout': {},
    'cv_created': {'style': _names(CvStyle.values)},
    'cv_import_start': {
      'entry': _wires(CvImportEntry.values),
      'account': _wires(AccountKind.values),
    },
    'cv_import_file': {'result': _wires(CvImportFileResult.values)},
    'cv_import_saved': {'entry': _wires(CvImportEntry.values)},
    'cv_section_completed': {'section': _names(CvBuilderStep.values)},
    'template_selected': {'template_id': _names(CvTemplate.values)},
    'ats_check_run': {
      'kind': _wires(AtsCheckKind.values),
      'score_bucket': _wires(ScoreBucket.values),
    },
    'tailor_result': {'before': (0, 100), 'after': (0, 100)},
    'ai_consent_shown': {},
    'ai_consent_result': {'result': _wires(ConsentResult.values)},
    'ai_action_start': {'action': _wires(AiAction.values)},
    'ai_action_result': {
      'action': _wires(AiAction.values),
      'result': _wires(AiResult.values),
      'latency_bucket': _wires(LatencyBucket.values),
    },
    'quota_exhausted': {'action': _wires(AiAction.values)},
    'paywall_view': {'source': _wires(PaywallSource.values)},
    'paywall_exit_reason': {
      'reason': _wires(PaywallExitReason.values),
      'source': _wires(PaywallSource.values),
    },
    'purchase_start': {'package': _wires(PurchasePackage.values)},
    'purchase_result': {
      'result': _wires(PurchaseResult.values),
      'package': _wires(PurchasePackage.values),
    },
    'restore_result': {'result': _wires(RestoreResult.values)},
    'export_start': {
      'source': _wires(ExportSource.values),
      'format': _wires(ExportFormat.values),
    },
    'export_result': {
      'source': _wires(ExportSource.values),
      'format': _wires(ExportFormat.values),
      'result': _wires(ExportResult.values),
      'gate': _wires(ExportGate.values),
    },
    'review_prompt_requested': {'trigger': _wires(ReviewTrigger.values)},
    'feedback_open': {'entry': _wires(FeedbackEntry.values)},
    'next_feature_vote': {'choice': _wires(NextFeatureChoice.values)},
    'feedback_sent': {
      'type': _wires(FeedbackCategory.values),
      'diagnostics': _wires(YesNo.values),
    },
    'csat_submitted': {'score': (1, 5)},
    'feature_vote': {'feature_id': (1, 1000000), 'on': _wires(YesNo.values)},
    'whats_new_shown': {'version': (0, 999999)},
    'account_delete_start': {'account': _wires(AccountKind.values)},
    'account_delete_result': {
      'account': _wires(AccountKind.values),
      'result': _wires(DeleteResult.values),
    },
  };

  /// Screen names logged as `screen_view` (GoRoute names).
  static final RegExp screenName = RegExp(r'^[a-z][a-z0-9-]{1,39}$');

  /// What is wrong with [event], or an empty list when it is allowed.
  static List<String> violations(AnalyticsEvent event) {
    final rules = events[event.name];
    if (rules == null) {
      return ['unknown event ${event.name}'];
    }
    return [
      for (final MapEntry(:key, :value) in event.params.entries)
        if (_problem(rules[key], value) case final problem?)
          '${event.name}.$key: $problem',
    ];
  }

  static String? _problem(Object? rule, Object value) {
    return switch (rule) {
      null => 'parameter not allowed',
      final Set<String> allowed when value is String =>
        allowed.contains(value) ? null : 'value not in the allowed set',
      (final int min, final int max) when value is int =>
        value >= min && value <= max ? null : 'number out of range',
      _ => 'wrong value type',
    };
  }
}

String _snake(String name) => name.replaceAllMapped(
  RegExp('[A-Z]'),
  (match) => '_${match[0]!.toLowerCase()}',
);
