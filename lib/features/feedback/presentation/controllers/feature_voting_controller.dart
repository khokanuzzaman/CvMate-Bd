import 'dart:async';

import 'package:careermatebd/features/auth/presentation/controllers/auth_session_provider.dart';
import 'package:careermatebd/features/feedback/data/feature_voting_repository.dart';
import 'package:careermatebd/features/feedback/domain/feature_item.dart';
import 'package:careermatebd/shared/services/analytics/analytics_events.dart';
import 'package:careermatebd/shared/services/analytics/analytics_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Guests (and no user at all) can see the list but not vote.
final votingNeedsSignInProvider = Provider.autoDispose<bool>((ref) {
  final user = ref.watch(currentAuthUserProvider);
  return user == null || user.isAnonymous;
});

final featureVotingControllerProvider =
    AsyncNotifierProvider.autoDispose<
      FeatureVotingController,
      List<FeatureItem>
    >(FeatureVotingController.new);

/// Profile > Help & feedback > Vote on features.
class FeatureVotingController extends AsyncNotifier<List<FeatureItem>> {
  /// Feature ids with a vote on its way to the server (no double taps).
  final Set<int> _pending = {};

  @override
  Future<List<FeatureItem>> build() =>
      ref.read(featureVotingRepositoryProvider).list();

  Future<void> reload() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(featureVotingRepositoryProvider).list(),
    );
  }

  /// Votes for [feature] or takes the vote back, showing the change at
  /// once. False when it failed (the list is put back) or was not allowed.
  Future<bool> toggle(FeatureItem feature) async {
    final items = state.value;
    if (items == null ||
        ref.read(votingNeedsSignInProvider) ||
        !feature.canVote ||
        !_pending.add(feature.id)) {
      return false;
    }
    final on = !feature.myVote;
    _replace(feature.withVote(on: on));
    try {
      final stored = await ref
          .read(featureVotingRepositoryProvider)
          .setVote(feature.id, on: on);
      if (stored != null && ref.mounted) {
        _replace(stored);
      }
      unawaited(
        ref
            .read(analyticsServiceProvider)
            .log(AnalyticsEvent.featureVote(feature.id, on: on)),
      );
      return true;
    } catch (_) {
      if (ref.mounted) {
        _replace(feature);
      }
      return false;
    } finally {
      _pending.remove(feature.id);
    }
  }

  void _replace(FeatureItem feature) {
    final items = state.value;
    if (items == null) {
      return;
    }
    state = AsyncData([
      for (final item in items) item.id == feature.id ? feature : item,
    ]);
  }
}
