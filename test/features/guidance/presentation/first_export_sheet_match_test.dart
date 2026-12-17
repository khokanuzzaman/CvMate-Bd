import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/tailor_match.dart';
import 'package:careermatebd/features/guidance/presentation/widgets/first_export_sheet.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _open(WidgetTester tester, {TailorMatch? match}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () => showFirstExportSheet(context, tailorMatch: match),
          child: const Text('open'),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the sheet shows the job match of a tailored CV, as stored', (
    tester,
  ) async {
    await _open(tester, match: const TailorMatch(before: 70, after: 66));

    expect(find.text(AppStrings.firstExportTitle), findsOneWidget);
    expect(find.text('70% → 66%'), findsOneWidget);
  });

  testWidgets('an ordinary CV has no job match line', (tester) async {
    await _open(tester);

    expect(find.text(AppStrings.firstExportTitle), findsOneWidget);
    expect(find.textContaining('→'), findsNothing);
  });
}
