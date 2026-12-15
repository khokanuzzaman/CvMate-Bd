import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/app/router/route_names.dart';
import 'package:careermatebd/features/auth/domain/entities/auth_user.dart';
import 'package:careermatebd/features/auth/presentation/controllers/auth_session_provider.dart';
import 'package:careermatebd/features/feedback/data/feature_voting_repository.dart';
import 'package:careermatebd/features/feedback/domain/feature_item.dart';
import 'package:careermatebd/features/feedback/presentation/screens/feature_voting_screen.dart';
import 'package:careermatebd/features/feedback/presentation/screens/help_feedback_screen.dart';
import 'package:careermatebd/features/feedback/presentation/widgets/csat_prompt.dart';
import 'package:careermatebd/shared/services/analytics/analytics_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/core_flow_harness.dart';
import '../../helpers/routed_screen_harness.dart';

class _FakeVoting implements FeatureVotingRepository {
  @override
  Future<List<FeatureItem>> list() async => const [
    FeatureItem(
      id: 1,
      title: 'Dark mode',
      description: 'Easier at night',
      status: FeatureStatus.inProgress,
      votes: 12,
      myVote: false,
    ),
    FeatureItem(
      id: 2,
      title: 'Bangla PDF',
      description: '',
      status: FeatureStatus.shipped,
      votes: 30,
      myVote: false,
    ),
  ];

  @override
  Future<FeatureItem?> setVote(int id, {required bool on}) async => null;
}

void main() {
  testWidgets('Help & feedback lists the six ways in and opens each', (
    tester,
  ) async {
    final analytics = RecordingAnalytics();
    await pumpRoutedScreen(
      tester,
      path: RouteNames.helpFeedbackPath,
      screen: const HelpFeedbackScreen(),
      overrides: [analyticsServiceProvider.overrideWithValue(analytics)],
    );

    for (final label in [
      AppStrings.helpReportBug,
      AppStrings.helpRequestFeature,
      AppStrings.helpShareFeedback,
      AppStrings.helpVoteFeatures,
      AppStrings.rateCvMate,
      AppStrings.howToTitle,
    ]) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    expect(analytics.paramsFor('feedback_open').single, {'entry': 'hub'});

    await tester.tap(find.text(AppStrings.helpVoteFeatures));
    await tester.pumpAndSettle();
    expect(
      find.text(placeholderFor(RouteNames.voteFeaturesPath)),
      findsOneWidget,
    );
  });

  testWidgets('guests see the features with statuses and a sign-in prompt, '
      'and cannot vote', (tester) async {
    await pumpRoutedScreen(
      tester,
      path: RouteNames.voteFeaturesPath,
      screen: const FeatureVotingScreen(),
      overrides: [
        analyticsServiceProvider.overrideWithValue(RecordingAnalytics()),
        currentAuthUserProvider.overrideWithValue(
          const AuthUser(uid: 'g', email: '', isAnonymous: true),
        ),
        featureVotingRepositoryProvider.overrideWithValue(_FakeVoting()),
      ],
    );

    expect(find.text('Dark mode'), findsOneWidget);
    expect(find.text(AppStrings.votingStatusInProgress), findsOneWidget);
    expect(find.text(AppStrings.votingStatusShipped), findsOneWidget);
    expect(find.text(AppStrings.votingSignInTitle), findsOneWidget);
    final voteButtons = tester.widgetList<OutlinedButton>(
      find.byType(OutlinedButton),
    );
    expect(voteButtons.every((button) => button.onPressed == null), isTrue);

    await tester.tap(find.text(AppStrings.votingSignIn));
    await tester.pumpAndSettle();
    expect(find.text(placeholderFor(RouteNames.loginPath)), findsOneWidget);
  });

  testWidgets('the satisfaction sheet closes with a low score and thanks a '
      'high one', (tester) async {
    final scores = <int>[];
    int? result = -1;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async => result = await showModalBottomSheet<int>(
              context: context,
              builder: (_) => CsatSheet(
                onScore: (score) {
                  scores.add(score);
                  return score <= 3;
                },
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('5'));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.csatThanksTitle), findsOneWidget);
    await tester.tap(find.text(AppStrings.feedbackDone));
    await tester.pumpAndSettle();
    expect(result, isNull);

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('2'));
    await tester.pumpAndSettle();
    expect(result, 2);
    expect(scores, [5, 2]);
  });
}
