/// Where a listed feature stands (server `status`).
enum FeatureStatus {
  planned,
  inProgress,
  shipped;

  static FeatureStatus parse(Object? wire) => switch (wire) {
    'in_progress' => FeatureStatus.inProgress,
    'shipped' => FeatureStatus.shipped,
    _ => FeatureStatus.planned,
  };
}

/// A feature users can vote on (`GET /v1/features`).
class FeatureItem {
  const FeatureItem({
    required this.id,
    required this.title,
    required this.description,
    required this.status,
    required this.votes,
    required this.myVote,
  });

  /// Null when [json] is not a feature (missing id or title).
  static FeatureItem? fromJson(Object? json) {
    if (json is! Map) {
      return null;
    }
    final id = json['id'];
    final title = json['title'];
    if (id is! int || title is! String) {
      return null;
    }
    final votes = json['votes'];
    final description = json['description'];
    return FeatureItem(
      id: id,
      title: title,
      description: description is String ? description : '',
      status: FeatureStatus.parse(json['status']),
      votes: votes is int ? votes : 0,
      myVote: json['myVote'] == true,
    );
  }

  final int id;
  final String title;
  final String description;
  final FeatureStatus status;
  final int votes;

  /// Whether the signed-in user voted for it.
  final bool myVote;

  /// A shipped feature takes no new votes (a vote already given can be
  /// taken back).
  bool get canVote => status != FeatureStatus.shipped || myVote;

  FeatureItem withVote({required bool on}) => FeatureItem(
    id: id,
    title: title,
    description: description,
    status: status,
    votes: on == myVote ? votes : votes + (on ? 1 : -1),
    myVote: on,
  );
}
