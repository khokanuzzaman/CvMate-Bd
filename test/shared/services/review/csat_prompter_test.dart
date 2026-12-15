import 'package:careermatebd/shared/services/review/csat_prompter.dart';
import 'package:careermatebd/shared/services/review/csat_store.dart';
import 'package:careermatebd/shared/services/review/prompt_session.dart';
import 'package:careermatebd/shared/services/review/review_prompt_store.dart';
import 'package:careermatebd/shared/services/review/review_prompter.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/core_flow_harness.dart';

class _AlwaysReviewPlatform implements ReviewPlatform {
  int requests = 0;

  @override
  Future<bool> isAvailable() async => true;

  @override
  Future<void> requestReview() async => requests++;

  @override
  Future<void> openStoreListing() async {}
}

void main() {
  late DateTime now;
  late MemoryCsatStore store;
  late RecordingAnalytics analytics;

  CsatPrompter prompter(PromptSession session) => CsatPrompter(
    store: store,
    session: session,
    analytics: analytics,
    now: () => now,
  );

  setUp(() {
    now = DateTime(2026, 12, 15, 10);
    store = MemoryCsatStore();
    analytics = RecordingAnalytics();
  });

  test('due from the 3rd export, then at most once every 30 days', () async {
    var csat = prompter(PromptSession());
    await csat.onExportSucceeded();
    await csat.onExportSucceeded();
    expect(await csat.claimTurn(), isFalse, reason: '2 exports');
    await csat.onExportSucceeded();
    expect(await csat.claimTurn(), isTrue);
    expect(await csat.claimTurn(), isFalse, reason: 'once');

    now = now.add(const Duration(days: 29));
    csat = prompter(PromptSession());
    await csat.onExportSucceeded();
    expect(await csat.claimTurn(), isFalse, reason: 'within 30 days');

    now = now.add(const Duration(days: 2));
    csat = prompter(PromptSession());
    await csat.onExportSucceeded();
    expect(await csat.claimTurn(), isTrue);
  });

  test('never in a launch with another prompt, and the rating request '
      'never follows it', () async {
    store.record = const CsatRecord(successfulExports: 5);
    final session = PromptSession()..recordShown(PromptKind.paywallExit);
    final csat = prompter(session);
    await csat.onExportSucceeded();
    expect(await csat.claimTurn(), isFalse);

    final fresh = PromptSession();
    final next = prompter(fresh);
    await next.onExportSucceeded();
    expect(await next.claimTurn(), isTrue);
    final platform = _AlwaysReviewPlatform();
    final review = ReviewPrompter(
      store: MemoryReviewPromptStore(
        const ReviewPromptRecord(launches: 3, successfulExports: 4),
      ),
      platform: platform,
      analytics: analytics,
      session: fresh,
      now: () => now,
    );
    await review.onExportSucceeded();
    expect(platform.requests, 0);
  });

  test('1-3 asks for feedback, 4-5 does not; the score is logged either '
      'way', () {
    final csat = prompter(PromptSession());
    expect(csat.submit(3), isTrue);
    expect(csat.submit(4), isFalse);
    expect(analytics.paramsFor('csat_submitted').toList(), [
      {'score': 3},
      {'score': 4},
    ]);
  });
}
