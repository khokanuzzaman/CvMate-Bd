import 'package:careermatebd/features/design_studio/domain/entities/cv_layout.dart';

/// Design Studio layouts, one per CV, kept apart from the CV itself: an older
/// app version drops CV fields it does not know when it saves a CV.
///
/// A CV that has a layout is printed with it; a CV without one uses its
/// standard design.
abstract class CvLayoutRepository {
  /// Null when the CV has no layout, or its layout cannot be read (corrupt,
  /// or written by a newer app).
  Future<CvLayout?> getLayout(String cvId);

  Future<void> saveLayout(String cvId, CvLayout layout);

  Future<void> deleteLayout(String cvId);

  /// Gives [to] the same design as [from]. Does nothing when [from] has none.
  Future<void> copyLayout({required String from, required String to});

  Future<void> clearAll();
}
