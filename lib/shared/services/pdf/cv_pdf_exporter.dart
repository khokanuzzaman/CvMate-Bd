import 'dart:typed_data';

import 'package:careermatebd/features/cv_builder/domain/entities/cv_profile.dart';
import 'package:careermatebd/features/design_studio/data/repositories/hive_cv_layout_repository.dart';
import 'package:careermatebd/features/design_studio/domain/entities/cv_layout.dart';
import 'package:careermatebd/features/design_studio/studio_gate.dart';
import 'package:careermatebd/shared/services/pdf/cv_pdf_service.dart';
import 'package:careermatebd/shared/services/pdf/cv_studio_pdf_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdf/pdf.dart';

/// The Design Studio layout of a CV as stored now, or null when it uses its
/// standard design. Always null where Design Studio is off (release builds),
/// whatever is stored.
Future<CvLayout?> _storedLayout(Ref ref, String cvId) async {
  if (!ref.read(studioAvailableProvider)) {
    return null;
  }
  return ref.read(cvLayoutRepositoryProvider).getLayout(cvId);
}

/// [_storedLayout] for screens to watch (the preview, the design picker).
/// Invalidate it after saving or deleting a layout.
final cvLayoutProvider = FutureProvider.autoDispose.family<CvLayout?, String>((
  ref,
  cvId,
) {
  ref
    ..watch(studioAvailableProvider)
    ..watch(cvLayoutRepositoryProvider);
  return _storedLayout(ref, cvId);
});

final cvPdfExporterProvider = Provider<CvPdfExporter>((ref) {
  return CvPdfExporter(
    standard: ref.watch(cvPdfServiceProvider),
    studio: ref.watch(cvStudioPdfServiceProvider),
    // Read from storage each time, never from a provider's cached value: an
    // export must print the design as it is saved now.
    layoutFor: (cvId) => _storedLayout(ref, cvId),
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
    final pdf = await render(
      profile: profile,
      pageFormat: pageFormat,
      compress: compress,
    );
    return pdf.bytes;
  }

  /// [generate], plus what the preview tells the user about the result.
  Future<CvPdf> render({
    required CvProfile profile,
    PdfPageFormat? pageFormat,
    bool compress = true,
  }) async {
    final layout = await layoutFor(profile.id);
    if (layout == null) {
      final bytes = await standard.generateCvPdf(
        profile: profile,
        pageFormat: pageFormat,
        compress: compress,
      );
      return CvPdf(bytes: bytes);
    }
    final pdf = await studio.generate(
      profile: profile,
      layout: layout,
      pageFormat: pageFormat,
      compress: compress,
    );
    return CvPdf(
      bytes: pdf.bytes,
      sideColumnDropped:
          !pdf.sidebarUsed &&
          layout.place(profile.visibleSections).sidebar.isNotEmpty,
    );
  }
}

/// A printed CV.
class CvPdf {
  const CvPdf({required this.bytes, this.sideColumnDropped = false});

  final Uint8List bytes;

  /// True when the CV's own design has a side column that is too long for
  /// one page, so the CV was printed in one column instead.
  final bool sideColumnDropped;
}
