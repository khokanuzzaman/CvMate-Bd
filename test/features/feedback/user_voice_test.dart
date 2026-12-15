import 'dart:convert';
import 'dart:typed_data';

import 'package:careermatebd/core/errors/app_exception.dart';
import 'package:careermatebd/features/auth/domain/entities/auth_user.dart';
import 'package:careermatebd/features/auth/presentation/controllers/auth_session_provider.dart';
import 'package:careermatebd/features/feedback/data/feature_voting_repository.dart';
import 'package:careermatebd/features/feedback/data/feedback_repository.dart';
import 'package:careermatebd/features/feedback/data/screenshot_picker.dart';
import 'package:careermatebd/features/feedback/domain/feature_item.dart';
import 'package:careermatebd/features/feedback/presentation/controllers/feature_voting_controller.dart';
import 'package:careermatebd/features/feedback/presentation/controllers/feedback_controller.dart';
import 'package:careermatebd/features/feedback/presentation/feedback_prefill.dart';
import 'package:careermatebd/shared/services/analytics/analytics_params.dart';
import 'package:careermatebd/shared/services/analytics/analytics_service.dart';
import 'package:careermatebd/shared/services/feedback/app_failure_report.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/core_flow_harness.dart';

class _FakeFeedbackRepository implements FeedbackRepository {
  final List<Map<String, Object>> sent = [];

  @override
  Future<void> send(FeedbackSubmission submission) async =>
      sent.add(submission.toJson());
}

class _FakePicker implements ScreenshotPicker {
  _FakePicker(this.bytes);

  final Uint8List? bytes;

  @override
  Future<Uint8List?> pick() async => bytes;
}

class _FakeVoting implements FeatureVotingRepository {
  _FakeVoting(this.features);

  List<FeatureItem> features;
  bool fail = false;

  @override
  Future<List<FeatureItem>> list() async => features;

  @override
  Future<FeatureItem?> setVote(int id, {required bool on}) async {
    if (fail) {
      throw const AppException('nope', code: 'ai_failed');
    }
    return features.firstWhere((f) => f.id == id).withVote(on: on);
  }
}

const _dark = FeatureItem(
  id: 7,
  title: 'Dark mode',
  description: '',
  status: FeatureStatus.planned,
  votes: 3,
  myVote: false,
);

void main() {
  late _FakeFeedbackRepository repository;
  late RecordingAnalytics analytics;

  ProviderContainer container({
    AuthUser? user = const AuthUser(uid: 'u1', email: 'rahim@example.com'),
    Uint8List? picked,
    FeatureVotingRepository? voting,
  }) {
    final app = ProviderContainer(
      overrides: [
        feedbackRepositoryProvider.overrideWithValue(repository),
        analyticsServiceProvider.overrideWithValue(analytics),
        currentAuthUserProvider.overrideWithValue(user),
        screenshotPickerProvider.overrideWithValue(_FakePicker(picked)),
        if (voting != null)
          featureVotingRepositoryProvider.overrideWithValue(voting),
      ],
    );
    addTearDown(app.dispose);
    app.listen(feedbackControllerProvider, (_, _) {});
    return app;
  }

  setUp(() {
    repository = _FakeFeedbackRepository();
    analytics = RecordingAnalytics();
  });

  test('a bug report sends what happened, the steps and the screenshot as '
      'type bug', () async {
    final shot = Uint8List.fromList([0xff, 0xd8, 0xff, 1, 2, 3]);
    final app = container(picked: shot);
    final form = app.read(feedbackControllerProvider.notifier)
      ..opened(FeedbackEntry.bug, category: FeedbackCategory.bug)
      ..updateMessage('PDF was blank')
      ..updateSteps('1. Share');
    await form.pickScreenshot();
    await form.send();

    expect(repository.sent.single, {
      'category': 'bug',
      'message': 'PDF was blank\n\nSteps:\n1. Share',
      'allowReply': false,
      'screenshot': base64Encode(shot),
    });
    expect(analytics.paramsFor('feedback_open').single, {'entry': 'bug'});
    expect(analytics.paramsFor('feedback_sent').single, {
      'type': 'bug',
      'diagnostics': 'no',
    });
  });

  test('a screenshot over 2 MB is refused', () async {
    final app = container(picked: Uint8List(feedbackScreenshotMaxBytes + 1));
    final form = app.read(feedbackControllerProvider.notifier);
    await form.pickScreenshot();
    expect(app.read(feedbackControllerProvider).screenshot, isNull);
    expect(app.read(feedbackControllerProvider).errorMessage, isNotNull);
  });

  test(
    'feedback needs a score (words optional); a low score prefills it',
    () async {
      final app = container();
      final form = app.read(feedbackControllerProvider.notifier)
        ..opened(
          FeedbackEntry.csat,
          prefill: FeedbackPrefill.lowScore(2),
          category: FeedbackCategory.feedback,
        );
      expect(app.read(feedbackControllerProvider).canSend, isTrue);
      await form.send();
      expect(repository.sent.single, {
        'category': 'feedback',
        'message': 'No comment.',
        'allowReply': false,
        'score': 2,
      });
      expect(analytics.paramsFor('feedback_open').single, {'entry': 'csat'});

      final fresh = container();
      fresh
          .read(feedbackControllerProvider.notifier)
          .opened(FeedbackEntry.feedback, category: FeedbackCategory.feedback);
      expect(fresh.read(feedbackControllerProvider).canSend, isFalse);
    },
  );

  test('an Idea on "Message the developer" is sent as a feature request; a '
      'failure link prefills a bug with screen and code only', () async {
    final app = container();
    final form = app.read(feedbackControllerProvider.notifier)
      ..opened(FeedbackEntry.profile)
      ..selectCategory(feedbackChoices[1])
      ..updateMessage('Gulf template');
    await form.send();
    expect(repository.sent.single['category'], 'feature_request');

    final prefill = FeedbackPrefill.appFailure(
      const AppFailureReport(
        screen: FailureScreen.cvPreview,
        code: AppFailureCodes.pdfShareFailed,
      ),
    );
    expect(prefill.category, FeedbackCategory.bug);
    expect(prefill.entry, FeedbackEntry.appError);
    expect(prefill.message, startsWith('Screen: cv_preview\n'));
    expect(prefill.message, contains('Error code: pdf_share_failed'));
  });

  test('voting shows at once, is put back on failure, and is logged; guests '
      'cannot vote', () async {
    final voting = _FakeVoting([_dark]);
    final app = container(voting: voting);
    app.listen(featureVotingControllerProvider, (_, _) {});
    await app.read(featureVotingControllerProvider.future);
    final votes = app.read(featureVotingControllerProvider.notifier);

    expect(await votes.toggle(_dark), isTrue);
    expect(app.read(featureVotingControllerProvider).value!.single.votes, 4);
    expect(analytics.paramsFor('feature_vote').single, {
      'feature_id': 7,
      'on': 'yes',
    });

    voting.fail = true;
    final voted = app.read(featureVotingControllerProvider).value!.single;
    expect(await votes.toggle(voted), isFalse);
    expect(
      app.read(featureVotingControllerProvider).value!.single.myVote,
      isTrue,
    );

    final guest = container(
      user: const AuthUser(uid: 'g', email: '', isAnonymous: true),
      voting: _FakeVoting([_dark]),
    );
    guest.listen(featureVotingControllerProvider, (_, _) {});
    await guest.read(featureVotingControllerProvider.future);
    expect(
      await guest.read(featureVotingControllerProvider.notifier).toggle(_dark),
      isFalse,
    );
  });
}
