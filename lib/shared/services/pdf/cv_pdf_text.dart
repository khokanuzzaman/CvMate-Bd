import 'dart:typed_data';

import 'package:careermatebd/shared/services/pdf/bangla_word_rasterizer.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

/// Draws the CV's text. Text without Bangla is a plain `pw.Text`, exactly as
/// before. In text with Bangla, each word that contains Bangla is drawn as an
/// image shaped by Flutter's text engine, because the `pdf` package does not
/// shape Bangla (it would print vowel signs after their consonant and
/// conjuncts as letter + hasant). An invisible copy of the word in Noto Sans
/// Bengali sits on top of the image, so the Bangla can still be selected,
/// searched, copied and read by an ATS.
///
/// A word that is not drawn yet prints unshaped and lands in [missing]; the
/// service draws those and builds the document again.
class CvPdfText {
  CvPdfText({this.rasterizer, this.textLayerFont});

  /// Plain `pw.Text` everywhere (no Bangla font available).
  static final plain = CvPdfText();

  /// The Bengali Unicode block.
  static final RegExp _bangla = RegExp(r'[\u0980-\u09FF]');
  static final RegExp _tokens = RegExp(r'\s+|\S+');

  final BanglaWordRasterizer? rasterizer;
  final pw.Font? textLayerFont;

  /// Bangla words this document asked for that were not drawn yet.
  final Set<BanglaWordKey> missing = {};

  final _images = <(BanglaWordKey, int), pw.ImageProvider>{};

  static bool hasBangla(String value) => _bangla.hasMatch(value);

  pw.Widget call(
    String value, {
    pw.TextStyle style = const pw.TextStyle(),
    pw.TextAlign? textAlign,
  }) {
    if (rasterizer == null || !hasBangla(value)) {
      return pw.Text(value, style: style, textAlign: textAlign);
    }
    return pw.RichText(
      text: span(value, style: style),
      textAlign: textAlign,
    );
  }

  /// [value] as one span, for a `pw.RichText` that mixes styles.
  pw.InlineSpan span(
    String value, {
    pw.TextStyle style = const pw.TextStyle(),
  }) {
    if (rasterizer == null || !hasBangla(value)) {
      return pw.TextSpan(text: value, style: style);
    }
    final children = <pw.InlineSpan>[];
    final latin = StringBuffer();
    void flushLatin() {
      if (latin.isNotEmpty) {
        children.add(pw.TextSpan(text: latin.toString()));
        latin.clear();
      }
    }

    for (final match in _tokens.allMatches(value)) {
      final token = match.group(0)!;
      final word = hasBangla(token) ? _word(token, style) : null;
      if (word == null) {
        latin.write(token);
      } else {
        flushLatin();
        children.add(word);
      }
    }
    flushLatin();
    return pw.TextSpan(style: style, children: children);
  }

  pw.InlineSpan? _word(String token, pw.TextStyle style) {
    final key = (word: token, bold: _isBold(style));
    final raster = rasterizer!.lookup(key);
    if (raster == null) {
      missing.add(key);
      return null;
    }
    final fontSize = style.fontSize ?? _defaultFontSize;
    final scale = fontSize / BanglaWordRasterizer.pixelsPerEm;
    final width = raster.width * scale;
    final height = raster.height * scale;
    final color = style.color ?? PdfColors.black;
    return pw.WidgetSpan(
      // The image's bottom sits this far below the text baseline.
      baseline: -(raster.height - raster.baseline) * scale,
      child: pw.SizedBox(
        width: width,
        height: height,
        child: pw.Stack(
          children: [
            pw.Image(
              _image(key, raster, color),
              width: width,
              height: height,
              fit: pw.BoxFit.fill,
            ),
            pw.Positioned.fill(
              child: pw.FittedBox(
                fit: pw.BoxFit.fill,
                child: pw.Text(
                  token,
                  style: pw.TextStyle(
                    font: textLayerFont,
                    fontSize: fontSize,
                    renderingMode: PdfTextRenderingMode.invisible,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// The word in [color]: the raster is its alpha. One image per word and
  /// color, shared by every place the word appears.
  pw.ImageProvider _image(
    BanglaWordKey key,
    BanglaWordRaster raster,
    PdfColor color,
  ) {
    return _images.putIfAbsent((key, color.toInt()), () {
      final rgba = Uint8List(raster.width * raster.height * 4);
      final r = (color.red * 255).round();
      final g = (color.green * 255).round();
      final b = (color.blue * 255).round();
      for (var i = 0; i < raster.alpha.length; i++) {
        rgba[i * 4] = r;
        rgba[i * 4 + 1] = g;
        rgba[i * 4 + 2] = b;
        rgba[i * 4 + 3] = raster.alpha[i];
      }
      return pw.RawImage(
        bytes: rgba,
        width: raster.width,
        height: raster.height,
      );
    });
  }

  static const double _defaultFontSize = 12;

  static bool _isBold(pw.TextStyle style) =>
      style.fontWeight == pw.FontWeight.bold ||
      (style.font?.fontName.contains('Bold') ?? false);
}
