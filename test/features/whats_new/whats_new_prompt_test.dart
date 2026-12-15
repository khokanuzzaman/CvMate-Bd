import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/features/settings/presentation/controllers/settings_overview_controller.dart';
import 'package:careermatebd/features/whats_new/presentation/widgets/whats_new_prompt.dart';
import 'package:careermatebd/shared/services/analytics/analytics_service.dart';
import 'package:careermatebd/shared/services/whats_new/release_notes.dart';
import 'package:careermatebd/shared/services/whats_new/whats_new_store.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../helpers/core_flow_harness.dart';

void main() {
  testWidgets('after an update the sheet shows the notes; Got it closes it', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          whatsNewStoreProvider.overrideWithValue(MemoryWhatsNewStore('1.0.0')),
          releaseNotesLoaderProvider.overrideWithValue(
            () async => {
              '1.1.0': ['Tailor from a job link', 'Faster PDF export'],
            },
          ),
          packageInfoLoaderProvider.overrideWithValue(
            () async => PackageInfo(
              appName: 'CvMate',
              packageName: 'com.khokan.careermatebd',
              version: '1.1.0',
              buildNumber: '3',
            ),
          ),
          analyticsServiceProvider.overrideWithValue(RecordingAnalytics()),
        ],
        child: const MaterialApp(home: Scaffold(body: WhatsNewPrompt())),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.whatsNewTitle), findsOneWidget);
    expect(find.text('Faster PDF export'), findsOneWidget);

    await tester.tap(find.text(AppStrings.whatsNewDone));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.whatsNewTitle), findsNothing);
  });
}
