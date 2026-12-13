import 'dart:io';

import 'package:careermatebd/features/cv_builder/domain/entities/cv_template.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/template_thumbnail_source.dart';

/// Writes the template picker thumbnails (assets/templates/*.png) from the real
/// PDF builder (see template_thumbnail_source.dart). Runs only when asked, on
/// a Mac:
///
///   UPDATE_TEMPLATE_THUMBNAILS=1 flutter test test/qa/template_thumbnails_test.dart
void main() {
  final update = Platform.environment['UPDATE_TEMPLATE_THUMBNAILS'] == '1';

  for (final template in CvTemplate.values) {
    test(
      'writes the ${template.name} thumbnail',
      skip: !update || !canRenderThumbnails,
      () async {
        final thumbnail = await renderThumbnail(template);
        bundledThumbnail(template)
          ..parent.createSync(recursive: true)
          ..writeAsBytesSync(thumbnail);
      },
    );
  }
}
