import 'package:careermatebd/features/cv_builder/domain/entities/cv_template.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/template_look.dart';
import '../../../../helpers/template_thumbnail_source.dart';

void main() {
  // Regression (QA 9 Dec): Modern showed a purple sidebar, Professional a dark
  // band, Minimal a left-aligned name. Each bundled thumbnail must have the
  // header and section-title traits of its own template (see TemplateLook).
  for (final template in CvTemplate.values) {
    test('the ${template.name} thumbnail looks like the ${template.name} '
        'PDF', () {
      final look = lookOf(
        bundledThumbnail(template).readAsBytesSync(),
        pageWidthPt: thumbnailPageWidthPt,
      );

      expect(look.template, template, reason: '$look');
    });
  }

  // The thumbnails are pictures of the PDF builder's output, so after a
  // layout change they must be regenerated. Needs macOS Quick Look (skipped
  // on CI).
  for (final template in CvTemplate.values) {
    test(
      'the ${template.name} thumbnail is up to date with the PDF builder',
      skip: !canRenderThumbnails,
      () async {
        final current = await renderThumbnail(template);
        final bundled = bundledThumbnail(template).readAsBytesSync();

        expect(
          differingPixels(bundled, current),
          lessThan(0.005),
          reason:
              'run UPDATE_TEMPLATE_THUMBNAILS=1 flutter test '
              'test/qa/template_thumbnails_test.dart',
        );
      },
    );
  }
}
