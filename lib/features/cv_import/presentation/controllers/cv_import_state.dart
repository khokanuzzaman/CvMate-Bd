import 'package:careermatebd/features/cv_builder/domain/entities/cv_profile.dart';

/// Where the import flow is.
enum CvImportStage {
  /// "Choose PDF".
  intro,
  reading,
  tooLarge,

  /// No usable text: a scan or photo of a CV.
  picture,

  /// The PDF could not be opened.
  unreadable,

  /// The AI is reading the text.
  importing,
  failed,
  review,
  saving,
}

class CvImportState {
  const CvImportState({
    this.stage = CvImportStage.intro,
    this.draft,
    this.flags = const {},
    this.truncated = false,
    this.errorMessage,
  });

  final CvImportStage stage;

  /// The imported CV being reviewed (from [CvImportStage.review]).
  final CvProfile? draft;

  /// Field paths still to check (see `CvImportFields`).
  final Set<String> flags;

  /// Only the first part of a long CV was read.
  final bool truncated;

  /// The AI failure ([CvImportStage.failed]) or a failed save.
  final String? errorMessage;

  bool get isBusy => switch (stage) {
    CvImportStage.reading ||
    CvImportStage.importing ||
    CvImportStage.saving => true,
    _ => false,
  };

  CvImportState copyWith({
    CvImportStage? stage,
    CvProfile? draft,
    Set<String>? flags,
    bool? truncated,
    String? errorMessage,
    bool clearError = false,
  }) {
    return CvImportState(
      stage: stage ?? this.stage,
      draft: draft ?? this.draft,
      flags: flags ?? this.flags,
      truncated: truncated ?? this.truncated,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}
