import 'package:careermatebd/shared/services/ai/ai_input_limits.dart';

/// The text taken from a CV PDF, ready to send for import.
class PreparedCvText {
  const PreparedCvText({required this.text, required this.truncated});

  final String text;

  /// True when the CV was longer than [AiInputLimits.cvImportMaxChars] and
  /// only its first part is sent.
  final bool truncated;
}

/// Decides whether text extracted from a PDF is usable, and tidies it.
abstract final class CvTextCheck {
  /// Fewer letters than this and the PDF is treated as a picture.
  static const int minLetters = 80;

  /// Below this share of letters among the visible characters the text is
  /// garbage (a font without a text map), which also reads as a picture.
  static const double minLetterShare = 0.5;

  /// Null when the PDF has no usable text (a scan or photo of a CV).
  static PreparedCvText? prepare(String raw) {
    final text = normalize(raw);
    if (!isUsable(text)) {
      return null;
    }
    const max = AiInputLimits.cvImportMaxChars;
    if (text.length <= max) {
      return PreparedCvText(text: text, truncated: false);
    }
    return PreparedCvText(text: text.substring(0, max).trim(), truncated: true);
  }

  /// Spaces collapsed, trailing spaces dropped, at most one blank line.
  static String normalize(String raw) {
    final lines = raw
        .replaceAll('\r\n', '\n')
        .replaceAll('\r', '\n')
        .split('\n')
        .map((line) => line.replaceAll(RegExp(r'[ \t ]+'), ' ').trim());
    return lines.join('\n').replaceAll(RegExp(r'\n{3,}'), '\n\n').trim();
  }

  static bool isUsable(String text) {
    final visible = text.replaceAll(RegExp(r'\s'), '');
    if (visible.isEmpty) {
      return false;
    }
    // Marks count as letters: Bangla vowel signs are marks.
    final letters = RegExp(
      r'[\p{L}\p{M}]',
      unicode: true,
    ).allMatches(visible).length;
    return letters >= minLetters && letters / visible.length >= minLetterShare;
  }
}
