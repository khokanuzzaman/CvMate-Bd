import 'dart:async';

import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/app/router/route_names.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../helpers/core_flow_harness.dart';
import '../../../../helpers/design_cv.dart';
import '../../../../helpers/fake_cv_repository.dart';
import '../../../../helpers/screenshot_harness.dart';

/// Regression: the result page's main button read "Save & downloa…" on an
/// iPhone 17 Pro Max, and its title "Your CV for t…" on narrower phones. Uses
/// the real fonts, as text widths are the point.
void main() {
  setUpAll(loadTestFonts);

  for (final width in [360.0, 390.0, 440.0]) {
    for (final scale in [1.0, 1.3, 1.5]) {
      testWidgets('result title and buttons show their full text at '
          '${width}px, ${scale}x text', (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        final app = await pumpCoreFlow(
          tester,
          repository: FakeCvRepository([designCv()]),
          surface: Size(width, 1700),
        );
        unawaited(app.router.push(RouteNames.tailoringPath));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byType(TextField).first,
          'We are hiring a Frontend Developer with React, TypeScript, REST '
          'API and Git experience to build accessible interfaces.',
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text(AppStrings.tailorAnalyze));
        await tester.pumpAndSettle();
        await tester.tap(find.text(AppStrings.tailorTailorMyCv));
        await tester.pumpAndSettle();

        // The title may wrap, but never end in "…".
        final title = tester.renderObject<RenderParagraph>(
          find.text(AppStrings.tailorResultTitle),
        );
        expect(title.didExceedMaxLines, isFalse, reason: 'title is cut off');

        for (final label in [
          AppStrings.tailorSaveExport,
          AppStrings.tailorCoverLetter,
        ]) {
          final text = tester.renderObject<RenderParagraph>(find.text(label));
          expect(
            text.size.width,
            greaterThanOrEqualTo(text.getMaxIntrinsicWidth(double.infinity)),
            reason: '"$label" is cut off or wrapped',
          );
        }
        expect(tester.takeException(), isNull);
      });
    }
  }
}
