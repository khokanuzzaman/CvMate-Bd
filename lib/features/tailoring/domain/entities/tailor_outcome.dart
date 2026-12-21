import 'package:careermatebd/features/ats_checker/domain/entities/ats_job_match_report.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/tailor_match.dart';

/// What tailoring did to the job match: the two scores, the keywords it
/// brought in, and the ones still missing. Built from two reports of the same
/// scorer against the same job post, so the numbers are never adjusted.
class TailorOutcome {
  const TailorOutcome({
    required this.match,
    required this.gainedKeywords,
    required this.stillMissing,
  });

  /// Null when the job post cannot be scored (mostly non-Latin script): there
  /// is no honest number to compare, so nothing is shown.
  static TailorOutcome? compare({
    required AtsJobMatchReport before,
    required AtsJobMatchReport after,
  }) {
    if (!before.keywordMatchSupported || !after.keywordMatchSupported) {
      return null;
    }
    final matchedBefore = {for (final k in before.matchedKeywords) _key(k)};
    return TailorOutcome(
      match: TailorMatch(
        before: before.matchPercentage,
        after: after.matchPercentage,
      ),
      gainedKeywords: [
        for (final keyword in after.matchedKeywords)
          if (!matchedBefore.contains(_key(keyword))) keyword,
      ],
      stillMissing: after.missingKeywords,
    );
  }

  final TailorMatch match;
  final List<String> gainedKeywords;
  final List<String> stillMissing;

  bool get improved => match.improved;

  static String _key(String keyword) => keyword.trim().toLowerCase();
}
