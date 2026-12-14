import 'package:careermatebd/features/profile/presentation/widgets/settings_group.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _pump(
  WidgetTester tester,
  List<Widget> rows, {
  double textScale = 1,
}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(
          size: const Size(390, 844),
          textScaler: TextScaler.linear(textScale),
        ),
        child: Scaffold(body: SettingsGroup(children: rows)),
      ),
    ),
  );
}

double _centerY(WidgetTester tester, Finder finder) =>
    tester.getCenter(finder).dy;

void main() {
  testWidgets('default text: label, icon and trailing share the row centre', (
    tester,
  ) async {
    await _pump(tester, [
      const SettingsRow(
        key: Key('row'),
        leading: Icons.lock_outline,
        label: 'Privacy Policy',
        trailing: SettingsRow.external,
      ),
    ]);

    final rowCenter = _centerY(tester, find.byKey(const Key('row')));
    expect(_centerY(tester, find.text('Privacy Policy')), rowCenter);
    expect(_centerY(tester, find.byIcon(Icons.lock_outline)), rowCenter);
    expect(_centerY(tester, find.byIcon(Icons.open_in_new_rounded)), rowCenter);
  });

  testWidgets('rows are the same height with or without a trailing or icon; '
      'a subtitle row keeps the same padding', (tester) async {
    await _pump(tester, [
      const SettingsRow(key: Key('none'), label: 'Restore purchases'),
      const SettingsRow(
        key: Key('chevron'),
        label: 'More settings',
        trailing: SettingsRow.chevron,
      ),
      const SettingsRow(
        key: Key('icon'),
        leading: Icons.gavel_outlined,
        label: 'Terms of Use',
        trailing: SettingsRow.external,
      ),
      const SettingsRow(
        key: Key('subtitle'),
        label: 'Cloud backup',
        subtitle: 'CVs backed up',
      ),
    ]);

    double height(String key) => tester.getSize(find.byKey(Key(key))).height;
    double labelTop(String key, String label) =>
        tester.getTopLeft(find.text(label)).dy -
        tester.getTopLeft(find.byKey(Key(key))).dy;

    expect(height('none'), SettingsRow.minHeight);
    expect(height('chevron'), SettingsRow.minHeight);
    expect(height('icon'), SettingsRow.minHeight);
    // Label centred in the plain row; the subtitle row grows by its own line
    // and keeps the same 12 px above and below.
    expect(
      _centerY(tester, find.text('Restore purchases')),
      _centerY(tester, find.byKey(const Key('none'))),
    );
    expect(labelTop('subtitle', 'Cloud backup'), 12);
    final subtitleBottom = tester.getBottomLeft(find.text('CVs backed up')).dy;
    expect(
      tester.getBottomLeft(find.byKey(const Key('subtitle'))).dy,
      subtitleBottom + 12,
    );
  });

  testWidgets('large text: trailing drops below the label, lined up with it', (
    tester,
  ) async {
    await _pump(tester, [
      SettingsRow(
        leading: Icons.auto_awesome_outlined,
        label: 'AI features',
        trailing: Switch(value: true, onChanged: (_) {}),
      ),
    ], textScale: 2);

    final label = tester.getRect(find.text('AI features'));
    final toggle = tester.getRect(find.byType(Switch));
    expect(toggle.top, greaterThanOrEqualTo(label.bottom));
    expect(toggle.left, label.left);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the hairline under a row with an icon starts at its text', (
    tester,
  ) async {
    await _pump(tester, [
      const SettingsRow(leading: Icons.person_outline, label: 'Signed in'),
      const SettingsRow(label: 'Plain'),
      const SettingsRow(label: 'Last'),
    ]);

    final dividers = tester.widgetList<Divider>(find.byType(Divider)).toList();
    expect(dividers.map((d) => d.indent), [SettingsRow.textIndent, 0]);
  });
}
