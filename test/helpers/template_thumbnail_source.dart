import 'dart:io';
import 'dart:typed_data';

import 'package:careermatebd/features/cv_builder/domain/entities/cv_template.dart';
import 'package:careermatebd/features/cv_builder/presentation/widgets/template_thumbnail.dart';
import 'package:careermatebd/shared/services/pdf/cv_pdf_service.dart';
import 'package:image/image.dart' as img;
import 'package:pdf/pdf.dart';

import 'design_cv.dart';
import 'template_look.dart';

// How the template picker thumbnails in assets/templates/ are made: page 1
// of the real PDF (`generateCvPdf`) of the design-mock CV, drawn by macOS
// Quick Look (Apple's own Helvetica, as on iOS), top part only.

/// Resolution of the thumbnails: 1240 px across an A4 page, the preview's
/// resolution, which TemplateLook's thresholds are tuned for.
const double thumbnailDpi = 150;

/// How much of the page, from the top, a thumbnail shows (pt): the header and
/// the first few section titles, which is what tells the templates apart.
const double thumbnailPageHeightPt = 660;

/// Width of the page the thumbnails are cut from (A4).
final double thumbnailPageWidthPt = PdfPageFormat.a4.width;

/// The bundled thumbnail of [template].
File bundledThumbnail(CvTemplate template) =>
    File(TemplateThumbnail.assetFor(template));

/// The PDF the thumbnail of [template] is drawn from.
Future<Uint8List> thumbnailPdf(CvTemplate template) =>
    const CvPdfService().generateCvPdf(
      profile: designCv(template: template),
      pageFormat: PdfPageFormat.a4,
      exportDate: DateTime(2026, 12, 1),
    );

/// Whether this machine can draw thumbnails (macOS Quick Look).
final bool canRenderThumbnails =
    Platform.isMacOS && File('/usr/bin/qlmanage').existsSync();

/// The thumbnail of [template] as the current PDF builder draws it.
Future<Uint8List> renderThumbnail(CvTemplate template) async =>
    cropThumbnail(_quickLook(await thumbnailPdf(template), template.name));

/// Page 1 of [pdf] drawn by Quick Look at [thumbnailDpi].
Uint8List _quickLook(Uint8List pdf, String name) {
  final dir = Directory.systemTemp.createTempSync('cv_thumbnail');
  try {
    final file = File('${dir.path}/$name.pdf')..writeAsBytesSync(pdf);
    // -s is the longer side: the A4 page height at thumbnailDpi.
    final height = (PdfPageFormat.a4.height * thumbnailDpi / 72).round();
    final result = Process.runSync('qlmanage', [
      '-t',
      '-s',
      '$height',
      '-o',
      dir.path,
      file.path,
    ]);
    final png = File('${file.path}.png');
    if (!png.existsSync()) {
      throw StateError('qlmanage did not render $name: ${result.stderr}');
    }
    return png.readAsBytesSync();
  } finally {
    dir.deleteSync(recursive: true);
  }
}

/// The top [thumbnailPageHeightPt] of a rendered page 1, on white, in
/// greyscale (every template is greyscale), as a PNG.
Uint8List cropThumbnail(Uint8List pagePng) {
  final page = decodePage(pagePng);
  final height = (thumbnailPageHeightPt * page.width / thumbnailPageWidthPt)
      .round();
  final top = img.copyCrop(page, x: 0, y: 0, width: page.width, height: height);
  return img.encodePng(img.grayscale(top).convert(numChannels: 1), level: 9);
}
