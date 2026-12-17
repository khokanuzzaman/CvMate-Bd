/// The current stage of the "Match my CV to a job" flow.
enum TailoringStage { idle, analyzing, tailoring, ready, error }

extension TailoringStageX on TailoringStage {
  bool get isBusy =>
      this == TailoringStage.analyzing || this == TailoringStage.tailoring;

  String get label => switch (this) {
    TailoringStage.idle => 'Ready to start',
    TailoringStage.analyzing => 'Reading the job post...',
    TailoringStage.tailoring => 'Matching your CV to the job...',
    TailoringStage.ready => 'Ready',
    TailoringStage.error => 'Something went wrong',
  };
}
