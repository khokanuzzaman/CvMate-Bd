import 'dart:async';

import 'package:careermatebd/shared/services/analytics/analytics_events.dart';
import 'package:careermatebd/shared/services/analytics/analytics_service.dart';
import 'package:careermatebd/shared/services/review/csat_store.dart';
import 'package:careermatebd/shared/services/review/prompt_session.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final csatPrompterProvider = Provider<CsatPrompter>((ref) {
  return CsatPrompter(
    store: ref.watch(csatStoreProvider),
    session: ref.watch(promptSessionProvider),
    analytics: ref.watch(analyticsServiceProvider),
  );
});

/// The one-question satisfaction prompt ("How satisfied are you with
/// CvMate?", 1-5). It becomes due after the 3rd and later successful
/// exports ([onExportSucceeded]) and is shown on Home when the user is back
/// there ([claimTurn]): at most once every [minGap], and never in a launch
/// where the rating request or another prompt appeared ([PromptSession]).
/// A score of 1-3 opens the feedback form; 4-5 says thank you. The score
/// never decides whether the store rating is asked for (no rating gating).
class CsatPrompter {
  CsatPrompter({
    required this.store,
    required this.session,
    required this.analytics,
    DateTime Function()? now,
    this.minGap = const Duration(days: 30),
  }) : _now = now ?? DateTime.now;

  static const int exportsBeforeAsking = 3;

  /// Scores at or below this open the feedback form.
  static const int lowScoreMax = 3;

  final CsatStore store;
  final PromptSession session;
  final AnalyticsService analytics;
  final DateTime Function() _now;
  final Duration minGap;

  /// Set by an export in this launch; shown at the next quiet moment.
  bool _due = false;

  Future<void> onExportSucceeded() async {
    try {
      final record = await store.load();
      final next = record.copyWith(
        successfulExports: record.successfulExports + 1,
      );
      await store.save(next);
      if (next.successfulExports >= exportsBeforeAsking &&
          !_askedRecently(next)) {
        _due = true;
      }
    } catch (_) {
      // Never in the user's way.
    }
  }

  /// True once when the prompt should show now; it is then recorded as
  /// asked (and this launch's prompt is used up).
  Future<bool> claimTurn() async {
    if (!_due || session.anyShown) {
      return false;
    }
    try {
      final record = await store.load();
      if (_askedRecently(record) || !session.claim(PromptKind.csat)) {
        return false;
      }
      _due = false;
      await store.save(record.copyWith(lastAskedAt: _now()));
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Logs the score. True when it is low enough to ask what went wrong.
  bool submit(int score) {
    unawaited(analytics.log(AnalyticsEvent.csatSubmitted(score)));
    return score <= lowScoreMax;
  }

  bool _askedRecently(CsatRecord record) {
    final last = record.lastAskedAt;
    return last != null && _now().difference(last) < minGap;
  }
}
