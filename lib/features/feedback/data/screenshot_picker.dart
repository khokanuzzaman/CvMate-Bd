import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

/// Picks one screenshot from the photo library for a bug report and
/// returns its bytes (null when cancelled). Scaled and re-encoded as JPEG
/// so it usually stays well under the server's 2 MB. Behind an interface so
/// tests need no gallery.
abstract interface class ScreenshotPicker {
  Future<Uint8List?> pick();
}

class ImagePickerScreenshotPicker implements ScreenshotPicker {
  const ImagePickerScreenshotPicker();

  @override
  Future<Uint8List?> pick() async {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1600,
      maxHeight: 3200,
      imageQuality: 80,
    );
    return file?.readAsBytes();
  }
}

final screenshotPickerProvider = Provider<ScreenshotPicker>(
  (ref) => const ImagePickerScreenshotPicker(),
);
