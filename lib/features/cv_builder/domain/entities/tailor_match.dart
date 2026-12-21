/// The job match of a tailored CV before and after tailoring, as whole
/// percentages. Saved with the tailored CV so its card can show the change
/// later without scoring again.
class TailorMatch {
  const TailorMatch({required this.before, required this.after});

  final int before;
  final int after;

  /// Only a real rise counts; equal or lower is not an improvement.
  bool get improved => after > before;

  int get change => after - before;

  @override
  bool operator ==(Object other) =>
      other is TailorMatch && other.before == before && other.after == after;

  @override
  int get hashCode => Object.hash(before, after);
}
