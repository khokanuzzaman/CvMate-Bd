import 'package:flutter_riverpod/flutter_riverpod.dart';

final promptSessionProvider = Provider<PromptSession>((ref) {
  return PromptSession();
});

/// The prompts that ask something of the user, apart from onboarding.
enum PromptKind {
  rating,
  csat,
  paywallExit,
  nextFeatureSurvey,
  firstExport,

  /// The Home card asking what would make CvMate better, after the first
  /// export.
  feedbackAsk,

  /// The "What's new" sheet after an update.
  whatsNew,

  /// A CV builder coach mark.
  coachMark,
}

/// Which prompts appeared in this app launch, in memory on purpose. Each
/// records itself ([recordShown]) so the satisfaction prompt never shows in
/// the same launch as any other, and the rating request never follows it.
class PromptSession {
  final Set<PromptKind> _shown = {};

  bool get anyShown => _shown.isNotEmpty;

  bool has(PromptKind kind) => _shown.contains(kind);

  void recordShown(PromptKind kind) => _shown.add(kind);

  /// True (and recorded) only when nothing was shown yet this launch.
  bool claim(PromptKind kind) {
    if (_shown.isNotEmpty) {
      return false;
    }
    _shown.add(kind);
    return true;
  }
}
