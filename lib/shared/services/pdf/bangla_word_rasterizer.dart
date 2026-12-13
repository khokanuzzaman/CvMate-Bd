import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/services.dart' show FontLoader;

/// One Bangla word, drawn by Flutter's text engine (which shapes Bangla with
/// HarfBuzz: vowel signs before their consonant, conjuncts, reph) as an
/// alpha-only bitmap at [BanglaWordRasterizer.pixelsPerEm] pixels per em.
class BanglaWordRaster {
  const BanglaWordRaster({
    required this.alpha,
    required this.width,
    required this.height,
    required this.baseline,
  });

  /// Coverage 0-255, row by row, [width] x [height].
  final Uint8List alpha;
  final int width;
  final int height;

  /// Pixels from the top of the bitmap down to the text baseline.
  final double baseline;
}

/// A word and the weight it is drawn in.
typedef BanglaWordKey = ({String word, bool bold});

/// Draws Bangla words with the bundled Noto Sans Bengali through `dart:ui`,
/// because the `pdf` package cannot shape Bangla itself. Words are cached for
/// the life of the app, so the preview re-renders without redrawing them.
class BanglaWordRasterizer {
  BanglaWordRasterizer({this.maxCachedWords = 800});

  /// Big enough to stay sharp in print: 10 pt text gets about 460 dpi.
  static const double pixelsPerEm = 64;
  static const String _family = 'CvPdfNotoSansBengali';
  static const int _padding = 16;

  final int maxCachedWords;
  // Insertion-ordered, so the oldest word is dropped first.
  final _cache = <BanglaWordKey, BanglaWordRaster>{};
  Future<void>? _fontLoad;

  BanglaWordRaster? lookup(BanglaWordKey key) => _cache[key];

  /// Draws every word in [keys] that is not cached yet, with [regular] and
  /// [bold] (the Noto Sans Bengali font files).
  Future<void> rasterize(
    Iterable<BanglaWordKey> keys, {
    required ByteData regular,
    required ByteData bold,
  }) async {
    await (_fontLoad ??= _loadFonts(regular, bold));
    for (final key in keys) {
      if (_cache.containsKey(key)) {
        continue;
      }
      _cache[key] = await _draw(key);
      if (_cache.length > maxCachedWords) {
        _cache.remove(_cache.keys.first);
      }
    }
  }

  Future<void> _loadFonts(ByteData regular, ByteData bold) {
    return (FontLoader(_family)
          ..addFont(Future.value(regular))
          ..addFont(Future.value(bold)))
        .load();
  }

  Future<BanglaWordRaster> _draw(BanglaWordKey key) async {
    final builder =
        ui.ParagraphBuilder(
            ui.ParagraphStyle(
              fontFamily: _family,
              fontSize: pixelsPerEm,
              fontWeight: key.bold ? ui.FontWeight.w700 : ui.FontWeight.w400,
            ),
          )
          ..pushStyle(ui.TextStyle(color: const ui.Color(0xFF000000)))
          ..addText(key.word);
    final paragraph = builder.build()
      ..layout(const ui.ParagraphConstraints(width: double.infinity));

    final advance = paragraph.maxIntrinsicWidth.ceil();
    final baseline = _padding + paragraph.alphabeticBaseline;
    final width = advance + _padding * 2;
    final height = paragraph.height.ceil() + _padding * 2;
    final recorder = ui.PictureRecorder();
    ui.Canvas(recorder).drawParagraph(
      paragraph,
      ui.Offset(_padding.toDouble(), _padding.toDouble()),
    );
    paragraph.dispose();
    final picture = recorder.endRecording();
    final image = await picture.toImage(width, height);
    picture.dispose();
    final rgba = await image.toByteData();
    image.dispose();

    return _crop(
      rgba!.buffer.asUint8List(),
      width: width,
      height: height,
      // Keep the word's own line box (its spacing and line height, the same
      // as unshaped Noto text had), plus any ink outside it.
      minLeft: _padding,
      minRight: _padding + advance,
      minTop: _padding,
      minBottom: height - _padding,
      baseline: baseline,
    );
  }

  /// The alpha channel of [rgba], cut to the ink but at least
  /// [minLeft]..[minRight] across and [minTop]..[minBottom] down.
  static BanglaWordRaster _crop(
    Uint8List rgba, {
    required int width,
    required int height,
    required int minLeft,
    required int minRight,
    required int minTop,
    required int minBottom,
    required double baseline,
  }) {
    var top = minTop, bottom = minBottom, left = minLeft, right = minRight;
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        if (rgba[(y * width + x) * 4 + 3] != 0) {
          top = math.min(top, y);
          bottom = math.max(bottom, y + 1);
          left = math.min(left, x);
          right = math.max(right, x + 1);
        }
      }
    }
    final cropWidth = right - left;
    final cropHeight = bottom - top;
    final alpha = Uint8List(cropWidth * cropHeight);
    for (var y = 0; y < cropHeight; y++) {
      for (var x = 0; x < cropWidth; x++) {
        alpha[y * cropWidth + x] = rgba[((y + top) * width + x + left) * 4 + 3];
      }
    }
    return BanglaWordRaster(
      alpha: alpha,
      width: cropWidth,
      height: cropHeight,
      baseline: baseline - top,
    );
  }
}
