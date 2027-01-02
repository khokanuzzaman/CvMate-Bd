import 'dart:typed_data';

import 'package:careermatebd/features/cv_builder/domain/entities/cv_profile.dart';
import 'package:careermatebd/features/design_studio/data/repositories/hive_cv_layout_repository.dart';
import 'package:careermatebd/features/design_studio/domain/entities/cv_layout.dart';
import 'package:careermatebd/features/design_studio/studio_gate.dart';
import 'package:careermatebd/shared/services/pdf/cv_pdf_service.dart';
import 'package:careermatebd/shared/services/pdf/cv_studio_pdf_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdf/pdf.dart';

/// The Design Studio layout a CV uses, or null when it uses its standard
/// design. Always null where Design Studio is off (release builds), whatever
/// is stored. Invalidate it after saving or deleting a layout.
final cvLayoutProvider = FutureProvider.autoDispose.family<CvLayout?, String>((
  ref,
  cvId,
) async {
  if (!ref.watch(studioAvailableProvider)) {
    return null;
  }
  return ref.watch(cvLayoutRepositoryProvider).getLayout(cvId);
});

final cvPdfExporterProvider = Provider<CvPdfExporter>((ref) {
  return CvPdfExporter(
    standard: ref.watch(cvPdfServiceProvider),
    studio: ref.watch(cvStudioPdfServiceProvider),
    layoutFor: (cvId) => ref.read(cvLayoutProvider(cvId).future),
  );
});

/// The one place that decides how a CV is printed, for the preview and for
/// every export: with its Design Studio layout when it has one, otherwise by
/// [CvPdfService], unchanged.
class CvPdfExporter {
  const CvPdfExporter({
    required this.standard,
    required this.studio,
    required this.layoutFor,
  });

  final CvPdfService standard;
  final CvStudioPdfService studio;

  /// The layout of the CV with this id, or null.
  final Future<CvLayout?> Function(String cvId) layoutFor;

  Future<Uint8List> generate({
    required CvProfile profile,
    PdfPageFormat? pageFormat,
    bool compress = true,
  }) async {
    final layout = await layoutFor(profile.id);
    if (layout == null) {
      return standard.generateCvPdf(
        profile: profile,
        pageFormat: pageFormat,
        compress: compress,
      );
    }
    final pdf = await studio.generate(
      profile: profile,
      layout: layout,
      pageFormat: pageFormat,
      compress: compress,
    );
    return pdf.bytes;
  }
}
