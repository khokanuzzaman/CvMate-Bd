import 'package:careermatebd/features/feedback/domain/feature_item.dart';
import 'package:careermatebd/shared/services/ai/ai_server_client.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The server paths for feature voting (cvmate-api).
const String featuresPath = '/v1/features';
String featureVotePath(int id) => '$featuresPath/$id/vote';

final featureVotingRepositoryProvider = Provider<FeatureVotingRepository>((
  ref,
) {
  return FeatureVotingRepository(ref.watch(aiServerClientProvider));
});

/// Lists features and adds or removes the user's vote. Throws an
/// `AppException` with an [AiFailureCodes] code on failure.
class FeatureVotingRepository {
  const FeatureVotingRepository(this._client);

  final AiServerClient _client;

  Future<List<FeatureItem>> list() async {
    final data = await _client.getJson(featuresPath);
    final features = data['features'];
    if (features is! List) {
      return const [];
    }
    return [for (final item in features) ?FeatureItem.fromJson(item)];
  }

  /// Votes ([on]) or takes the vote back; returns the feature as stored.
  Future<FeatureItem?> setVote(int id, {required bool on}) async {
    final data = on
        ? await _client.postJson(featureVotePath(id), const {})
        : await _client.deleteJson(featureVotePath(id));
    return FeatureItem.fromJson(data['feature']);
  }
}
