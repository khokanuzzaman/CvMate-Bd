import 'dart:async';

import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/app/router/route_names.dart';
import 'package:careermatebd/core/widgets/app_buttons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/core_flow_harness.dart';
import '../../../../helpers/design_cv.dart';
import '../../../../helpers/fake_cv_repository.dart';

const _screen = Size(390, 844);
const _keyboard = 336.0;

Future<void> _openWithKeyboard(WidgetTester tester) async {
  final app = await pumpCoreFlow(
    tester,
    repository: FakeCvRepository([designCv()]),
    surface: _screen,
  );
  unawaited(app.router.push(RouteNames.tailoringPath));
  await tester.pumpAndSettle();

  await tester.tap(find.byType(TextField).first);
  await tester.enterText(find.byType(TextField).first, 'Flutter developer');
  // The system keyboard reports itself as a bottom view inset.
  tester.view.viewInsets = const FakeViewPadding(bottom: _keyboard);
  addTearDown(tester.view.resetViewInsets);
  await tester.pumpAndSettle();
}

bool _jobPostFocused(WidgetTester tester) => tester
    .widget<EditableText>(find.byType(EditableText).first)
    .focusNode
    .hasFocus;

void main() {
  testWidgets(
    'Analyze match stays above the keyboard and Done closes the keyboard',
    (tester) async {
      await _openWithKeyboard(tester);

      final analyze = find.widgetWithText(
        PrimaryButton,
        AppStrings.tailorAnalyze,
      );
      expect(analyze.hitTestable(), findsOneWidget);
      expect(
        tester.getRect(analyze).bottom,
        lessThanOrEqualTo(_screen.height - _keyboard),
        reason: 'the footer must not sit under the keyboard',
      );
      expect(_jobPostFocused(tester), isTrue);

      await tester.tap(find.text(AppStrings.keyboardDone));
      await tester.pump();

      expect(_jobPostFocused(tester), isFalse);
    },
  );

  testWidgets('tapping outside the job post closes the keyboard', (
    tester,
  ) async {
    await _openWithKeyboard(tester);
    expect(_jobPostFocused(tester), isTrue);

    await tester.tap(find.text(AppStrings.tailorStepPill(1)));
    await tester.pump();

    expect(_jobPostFocused(tester), isFalse);
  });
}
