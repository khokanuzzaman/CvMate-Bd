import 'package:careermatebd/shared/services/guidance/guidance_store.dart';

/// The builder's one-time coach marks.
enum BuilderTip {
  progress(GuidanceFlag.tipProgress),
  aiImprove(GuidanceFlag.tipAiImprove),
  preview(GuidanceFlag.tipPreview);

  const BuilderTip(this.flag);

  final GuidanceFlag flag;

  /// The one tip to show now, or null. Never two at once: the progress bar
  /// first, then AI improve on the Summary page, then Preview from the third
  /// page on (or on the last page).
  static BuilderTip? active({
    required bool available,
    required Set<GuidanceFlag> done,
    required bool onSummary,
    required int pageIndex,
    required bool isLastPage,
  }) {
    if (!available) {
      return null;
    }
    if (!done.contains(GuidanceFlag.tipProgress)) {
      return progress;
    }
    if (onSummary && !done.contains(GuidanceFlag.tipAiImprove)) {
      return aiImprove;
    }
    if ((pageIndex >= 2 || isLastPage) &&
        !done.contains(GuidanceFlag.tipPreview)) {
      return preview;
    }
    return null;
  }
}
