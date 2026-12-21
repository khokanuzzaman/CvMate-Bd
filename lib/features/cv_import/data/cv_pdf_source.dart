import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdfrx/pdfrx.dart';

/// A PDF the user picked. Its bytes are read only after the size check.
class PickedPdf {
  const PickedPdf({required this.sizeBytes, required this.readBytes});

  final int sizeBytes;
  final Future<Uint8List> Function() readBytes;
}

/// Thrown when a PDF cannot be opened (damaged, or locked with a password).
class PdfUnreadableException implements Exception {
  const PdfUnreadableException();
}

/// Where an imported CV comes from: the system file picker and on-device
/// text extraction. Nothing here leaves the device.
abstract class CvPdfSource {
  /// The picked PDF, or null when the user cancelled.
  Future<PickedPdf?> pick();

  /// Every page's text, in order. Throws [PdfUnreadableException].
  Future<String> extractText(Uint8List bytes);
}

final cvPdfSourceProvider = Provider<CvPdfSource>((ref) {
  return const DeviceCvPdfSource();
});

/// [CvPdfSource] on iOS and Android: `file_selector` to pick, `pdfrx`
/// (PDFium) to read the text.
class DeviceCvPdfSource implements CvPdfSource {
  const DeviceCvPdfSource();

  static const XTypeGroup _pdf = XTypeGroup(
    label: 'PDF',
    extensions: ['pdf'],
    mimeTypes: ['application/pdf'],
    uniformTypeIdentifiers: ['com.adobe.pdf'],
  );

  @override
  Future<PickedPdf?> pick() async {
    final file = await openFile(acceptedTypeGroups: const [_pdf]);
    if (file == null) {
      return null;
    }
    return PickedPdf(
      sizeBytes: await file.length(),
      readBytes: file.readAsBytes,
    );
  }

  @override
  Future<String> extractText(Uint8List bytes) async {
    await pdfrxFlutterInitialize();
    final PdfDocument document;
    try {
      document = await PdfDocument.openData(
        bytes,
        sourceName: 'cv-import-${DateTime.now().microsecondsSinceEpoch}',
      );
    } catch (_) {
      throw const PdfUnreadableException();
    }
    try {
      final pages = <String>[];
      for (final page in document.pages) {
        final text = await page.loadText();
        pages.add(text?.fullText ?? '');
      }
      return pages.join('\n\n');
    } catch (_) {
      throw const PdfUnreadableException();
    } finally {
      await document.dispose();
    }
  }
}
