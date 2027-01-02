import 'dart:typed_data';

import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/cv_profile.dart';
import 'package:careermatebd/features/design_studio/domain/entities/cv_layout.dart';
import 'package:careermatebd/shared/services/pdf/bangla_word_rasterizer.dart';
import 'package:careermatebd/shared/services/pdf/cv_pdf_market_blocks.dart';
import 'package:careermatebd/shared/services/pdf/cv_pdf_service.dart';
import 'package:careermatebd/shared/services/pdf/cv_pdf_studio_builder.dart';
import 'package:careermatebd/shared/services/pdf/cv_pdf_text.dart';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

final cvStudioPdfServiceProvider = Provider<CvStudioPdfService>((ref) {
  return const CvStudioPdfService();
});

/// A Design Studio export, with what the "check" needs to tell the user.
class StudioPdf {
  const StudioPdf({
    required this.bytes,
    required this.pages,
    required this.sidebarUsed,
  });

  final Uint8List bytes;
  final int pages;

  /// False when the layout asked for a sidebar but it could not be printed
  /// (its sections are taller than one page), so the CV is one column.
  final bool sidebarUsed;
}

/// Renders a [CvProfile] with a Design Studio [CvLayout].
///
/// Separate from `CvPdfService` on purpose: the six standard designs keep
/// their own, unchanged export path.
class CvStudioPdfService {
  const CvStudioPdfService();

  static final BanglaWordRasterizer _bangla = BanglaWordRasterizer();

  Future<StudioPdf> generate({
    required CvProfile profile,
    required CvLayout layout,
    PdfPageFormat? pageFormat,
    bool compress = true,
    DateTime? exportDate,
  }) async {
    final fonts = await _banglaFonts();
    final format = pageFormat ?? CvPdfService.pageFormatFor(profile.paperSize);

    Future<Uint8List> render(CvLayout layout, int beside) => _render(
      profile: profile,
      layout: layout,
      beside: beside,
      pageFormat: format,
      compress: compress,
      exportDate: exportDate,
      fonts: fonts,
    );

    StudioPdf done(Uint8List bytes, {required bool sidebarUsed}) => StudioPdf(
      bytes: bytes,
      pages: CvPdfService.pageCount(bytes),
      sidebarUsed: sidebarUsed,
    );

    final placement = layout.place(profile.visibleSections);
    if (placement.sidebar.isEmpty) {
      return done(await render(layout, 0), sidebarUsed: false);
    }

    // The sidebar and the widgets beside it are one block that cannot be
    // split across pages. A block taller than the page fails to lay out, so
    // find the most main-column widgets that still fit beside the sidebar.
    Future<Uint8List?> attempt(int beside) async {
      try {
        return await render(layout, beside);
      } on Exception {
        return null;
      }
    }

    final most = CvPdfStudioBuilder(
      const CvPdfContext(),
      layout,
    ).mainWidgetCount(profile);
    var best = await attempt(most);
    if (best == null) {
      var low = 0;
      var high = most - 1;
      while (low <= high) {
        final middle = (low + high) ~/ 2;
        final bytes = await attempt(middle);
        if (bytes == null) {
          high = middle - 1;
        } else {
          best = bytes;
          low = middle + 1;
        }
      }
    }
    if (best != null) {
      return done(best, sidebarUsed: true);
    }
    // Even alone, the sidebar is taller than a page: print one column.
    return done(
      await render(layout.copyWith(columns: StudioColumns.single), 0),
      sidebarUsed: false,
    );
  }

  Future<Uint8List> _render({
    required CvProfile profile,
    required CvLayout layout,
    required int beside,
    required PdfPageFormat pageFormat,
    required bool compress,
    required DateTime? exportDate,
    required _StudioFonts? fonts,
  }) async {
    pw.Document build(CvPdfText text) {
      final document = pw.Document(
        compress: compress,
        title: profile.displayTitle,
        author: AppStrings.brandName,
        creator: AppStrings.brandName,
        subject: 'My CV',
      );
      final extras = CvPdfContext(
        fallbackFonts: [?fonts?.regular],
        text: text,
        exportDate: exportDate,
      );
      document.addPage(
        CvPdfStudioBuilder(
          extras,
          layout,
        ).build(profile: profile, pageFormat: pageFormat, beside: beside),
      );
      return document;
    }

    if (fonts == null) {
      return build(CvPdfText.plain).save();
    }
    CvPdfText shaped() =>
        CvPdfText(rasterizer: _bangla, textLayerFont: fonts.regular);

    var text = shaped();
    var document = build(text);
    if (text.missing.isNotEmpty) {
      try {
        await _bangla.rasterize(
          text.missing,
          regular: fonts.regularData,
          bold: fonts.boldData,
        );
        text = shaped();
        document = build(text);
      } catch (error, stack) {
        // Keep the export working: the Bangla prints unshaped.
        debugPrint('Bangla shaping failed: $error\n$stack');
      }
    }
    return document.save();
  }

  Future<_StudioFonts?> _banglaFonts() async {
    try {
      final regular = await rootBundle.load(
        'assets/fonts/NotoSansBengali-Regular.ttf',
      );
      final bold = await rootBundle.load(
        'assets/fonts/NotoSansBengali-Bold.ttf',
      );
      return _StudioFonts(regular, bold);
    } catch (_) {
      return null;
    }
  }
}

class _StudioFonts {
  _StudioFonts(this.regularData, this.boldData)
    : regular = pw.Font.ttf(regularData);

  final ByteData regularData;
  final ByteData boldData;
  final pw.Font regular;
}
