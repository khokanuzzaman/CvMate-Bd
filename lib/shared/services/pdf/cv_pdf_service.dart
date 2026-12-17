import 'dart:convert' show latin1;
import 'dart:typed_data';

import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/cv_profile.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/cv_style.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/cv_template.dart';
import 'package:careermatebd/shared/services/pdf/bangla_word_rasterizer.dart';
import 'package:careermatebd/shared/services/pdf/cv_pdf_europe_builder.dart';
import 'package:careermatebd/shared/services/pdf/cv_pdf_market_blocks.dart';
import 'package:careermatebd/shared/services/pdf/cv_pdf_template_builders.dart';
import 'package:careermatebd/shared/services/pdf/cv_pdf_text.dart';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

final cvPdfServiceProvider = Provider<CvPdfService>((ref) {
  return const CvPdfService();
});

/// Renders a [CvProfile] to an ATS-friendly, single-column, selectable PDF.
///
/// TODO(docx): DOCX export is intentionally not implemented here. Dart-side
/// .docx generators are fragile for rich CV layouts; the cleaner path is a
/// server-side conversion (render this PDF, or the structured profile, to DOCX
/// via a backend/Cloud Function) so formatting stays consistent. PDF is the
/// priority export for now.
class CvPdfService {
  const CvPdfService();

  /// Bangla words drawn so far, shared by every export so the preview does
  /// not redraw them on each change.
  static final BanglaWordRasterizer _bangla = BanglaWordRasterizer();

  /// [compress] exists so tests can read the page text straight out of the
  /// bytes; the app always leaves it on.
  Future<Uint8List> generateCvPdf({
    required CvProfile profile,
    PdfPageFormat? pageFormat,
    bool compress = true,
    DateTime? exportDate,
  }) async {
    final fonts = await _banglaFonts();

    pw.Document build(CvPdfText text, {required bool compact}) {
      final document = pw.Document(
        compress: compress,
        title: profile.displayTitle,
        author: AppStrings.brandName,
        creator: AppStrings.brandName,
        subject: 'ATS-friendly CV export',
      );
      final extras = CvPdfContext(
        fallbackFonts: [?fonts?.regular],
        text: text,
        exportDate: exportDate,
        compact: compact,
      );
      document.addPage(
        _buildPage(
          profile: profile,
          // The CV's own paper size, unless a caller asks for a specific one.
          pageFormat: pageFormat ?? pageFormatFor(profile.paperSize),
          extras: extras,
        ),
      );
      return document;
    }

    Future<Uint8List> render({required bool compact}) async {
      if (fonts == null) {
        return build(CvPdfText.plain, compact: compact).save();
      }
      CvPdfText shaped() =>
          CvPdfText(rasterizer: _bangla, textLayerFont: fonts.regular);

      var text = shaped();
      var document = build(text, compact: compact);
      // A CV without Bangla (or whose words are all drawn already) is done in
      // one pass. Otherwise draw the new words and lay the CV out again.
      if (text.missing.isNotEmpty) {
        try {
          await _bangla.rasterize(
            text.missing,
            regular: fonts.regularData,
            bold: fonts.boldData,
          );
          text = shaped();
          document = build(text, compact: compact);
        } catch (error, stack) {
          // Keep the export working: the Bangla prints unshaped, as before.
          debugPrint('Bangla shaping failed: $error\n$stack');
        }
      }
      return document.save();
    }

    final bytes = await render(compact: false);
    // The Europe design promises one or two pages: a CV that runs longer is
    // laid out again with tighter margins, type and spacing.
    if (profile.template == CvTemplate.europe &&
        pageCount(bytes) > europeMaxPages) {
      return render(compact: true);
    }
    return bytes;
  }

  /// The most pages the Europe design aims for.
  static const int europeMaxPages = 2;

  /// Pages in a saved PDF: the page objects (not the page tree, `/Pages`) are
  /// written uncompressed.
  static int pageCount(Uint8List pdf) =>
      RegExp(r'/Type\s*/Page\b').allMatches(latin1.decode(pdf)).length;

  static PdfPageFormat pageFormatFor(PaperSize size) =>
      size == PaperSize.letter ? PdfPageFormat.letter : PdfPageFormat.a4;

  /// Noto Sans Bengali, bundled with the app. Without it (a test without
  /// assets) the PDF still renders, just without Bangla glyphs.
  Future<_BanglaFonts?> _banglaFonts() async {
    try {
      final regular = await rootBundle.load(
        'assets/fonts/NotoSansBengali-Regular.ttf',
      );
      final bold = await rootBundle.load(
        'assets/fonts/NotoSansBengali-Bold.ttf',
      );
      return _BanglaFonts(regular, bold);
    } catch (_) {
      return null;
    }
  }

  pw.MultiPage _buildPage({
    required CvProfile profile,
    required PdfPageFormat pageFormat,
    required CvPdfContext extras,
  }) {
    final builders = CvPdfTemplateBuilders(extras);
    return switch (profile.template) {
      CvTemplate.classic => builders.buildClassic(
        profile: profile,
        pageFormat: pageFormat,
      ),
      CvTemplate.modern => builders.buildModern(
        profile: profile,
        pageFormat: pageFormat,
      ),
      CvTemplate.minimal => builders.buildMinimal(
        profile: profile,
        pageFormat: pageFormat,
      ),
      CvTemplate.professional => builders.buildProfessional(
        profile: profile,
        pageFormat: pageFormat,
      ),
      CvTemplate.fresher => builders.buildFresher(
        profile: profile,
        pageFormat: pageFormat,
      ),
      CvTemplate.europe => CvPdfEuropeBuilder(
        extras,
      ).build(profile: profile, pageFormat: pageFormat),
    };
  }

  String buildFileName(CvProfile profile) {
    final baseName = profile.displayTitle
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');

    final safeName = baseName.isEmpty ? 'cv_export' : baseName;
    // "Staff Nurse CV" is already a CV: don't append a second "_cv".
    final alreadyNamedCv = RegExp(r'(^|_)cv(_|$)').hasMatch(safeName);
    return alreadyNamedCv ? '$safeName.pdf' : '${safeName}_cv.pdf';
  }
}

class _BanglaFonts {
  _BanglaFonts(this.regularData, this.boldData)
    : regular = pw.Font.ttf(regularData);

  final ByteData regularData;
  final ByteData boldData;
  final pw.Font regular;
}
