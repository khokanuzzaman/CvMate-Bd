import 'package:careermatebd/shared/services/review/review_prompt_store.dart';
import 'package:careermatebd/shared/services/review/review_prompter.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/core_flow_harness.dart';

class _FakeReviewPlatform implements ReviewPlatform {
  int requests = 0;
  int storeOpens = 0;

  @override
  Future<bool> isAvailable() async => true;

  @override
  Future<void> requestReview() async => requests++;

  @override
  Future<void> openStoreListing() async => storeOpens++;
}

void main() {
  late DateTime now;
  late MemoryReviewPromptStore store;
  late _FakeReviewPlatform platform;
  late RecordingAnalytics analytics;

  ReviewPrompter prompter() => ReviewPrompter(
    store: store,
    platform: platform,
    analytics: analytics,
    now: () => now,
  );

  setUp(() {
    now = DateTime(2026, 11, 16, 10);
    store = MemoryReviewPromptStore();
    platform = _FakeReviewPlatform();
    analytics = RecordingAnalytics();
  });

  test('never in the first launch; asks from the 2nd successful export, '
      'then not again for 60 days', () async {
    final first = prompter();
    await first.recordLaunch();
    await first.onExportSucceeded();
    await first.onExportSucceeded();
    expect(platform.requests, 0, reason: 'first launch');

    store.record = const ReviewPromptRecord(launches: 1);
    final second = prompter();
    await second.recordLaunch();
    await second.onExportSucceeded();
    expect(platform.requests, 0, reason: 'only the 1st export');
    await second.onExportSucceeded();
    expect(platform.requests, 1);
    expect(store.record.successfulExports, 2);
    expect(analytics.paramsFor('review_prompt_requested').single, {
      'trigger': 'export',
    });

    now = now.add(const Duration(days: 59));
    await second.onExportSucceeded();
    await second.onAiResultApplied();
    expect(platform.requests, 1, reason: 'within 60 days');

    now = now.add(const Duration(days: 2));
    await second.onExportSucceeded();
    expect(platform.requests, 2);
  });

  // Regression: Printing.sharePdf returns while the share sheet is still
  // open, so the rating request used to appear on top of it.
  test('an export that opened the share sheet never asks right then; '
      'applying an AI result asks', () async {
    store.record = const ReviewPromptRecord(launches: 3, successfulExports: 1);
    final review = prompter();

    await review.onExportSucceeded(openedShareSheet: true);
    expect(platform.requests, 0, reason: 'share sheet may still be open');

    await review.onAiResultApplied();
    expect(platform.requests, 1);
    expect(analytics.paramsFor('review_prompt_requested').single, {
      'trigger': 'export',
    });
  });

  test('applying an AI result asks; never in a launch with an error, and '
      'not right after the paywall', () async {
    store.record = const ReviewPromptRecord(launches: 3);
    var review = prompter();

    review.recordError();
    now = now.add(const Duration(hours: 5));
    await review.onAiResultApplied();
    await review.onExportSucceeded();
    await review.onExportSucceeded();
    expect(platform.requests, 0, reason: 'this launch had an error');

    review = prompter(); // the next launch
    review.recordSetback();
    now = now.add(const Duration(minutes: 2));
    await review.onAiResultApplied();
    expect(platform.requests, 0, reason: 'just after the paywall');

    now = now.add(const Duration(minutes: 15));
    await review.onAiResultApplied();
    expect(platform.requests, 1);
    expect(analytics.paramsFor('review_prompt_requested').single, {
      'trigger': 'ai_applied',
    });
  });

  test('Rate CvMate opens the store page without any rules', () async {
    await prompter().openStoreListing();
    expect(platform.storeOpens, 1);
    expect(platform.requests, 0);
  });
}
