import 'dart:io';

import 'package:careermatebd/shared/services/review/prompt_session.dart';
import 'package:careermatebd/shared/services/whats_new/release_notes.dart';
import 'package:careermatebd/shared/services/whats_new/whats_new_prompter.dart';
import 'package:careermatebd/shared/services/whats_new/whats_new_store.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/core_flow_harness.dart';

void main() {
  late MemoryWhatsNewStore store;
  late RecordingAnalytics analytics;
  const notes = {
    '1.1.0': ['Tailor from a job link', 'Faster PDF export'],
  };

  WhatsNewPrompter prompter({PromptSession? session}) => WhatsNewPrompter(
    store: store,
    loadNotes: () async => notes,
    session: session ?? PromptSession(),
    analytics: analytics,
  );

  setUp(() {
    analytics = RecordingAnalytics();
  });

  test('never on a fresh install', () async {
    store = MemoryWhatsNewStore();

    expect(await prompter().due('1.1.0'), isNull);
    expect(store.lastVersion, '1.1.0');
    expect(await prompter().due('1.1.0'), isNull);
  });

  test('once after an update to a version with notes', () async {
    store = MemoryWhatsNewStore('1.0.0');

    final shown = await prompter().due('1.1.0');
    expect(shown?.bullets, notes['1.1.0']);
    expect(analytics.paramsFor('whats_new_shown').single, {'version': 10100});

    expect(await prompter().due('1.1.0'), isNull);
    expect(analytics.paramsFor('whats_new_shown'), hasLength(1));
  });

  test('nothing for a version without notes; after another prompt it '
      'waits for the next launch', () async {
    store = MemoryWhatsNewStore('1.0.0');
    expect(await prompter().due('1.0.1'), isNull);
    expect(store.lastVersion, '1.0.1');

    store = MemoryWhatsNewStore('1.0.0');
    final busy = PromptSession()..recordShown(PromptKind.feedbackAsk);
    expect(await prompter(session: busy).due('1.1.0'), isNull);
    expect(store.lastVersion, '1.0.0');
    expect(await prompter().due('1.1.0'), isNotNull);
  });

  test('only 2-4 bullets count; the shipped notes file parses', () {
    expect(
      parseReleaseNotes(
        '{"1.0.1": ["one"], "1.0.2": ["a", "b"], '
        '"1.0.3": ["a", "b", "c", "d", "e"], "1.0.4": "x"}',
      ),
      {
        '1.0.2': ['a', 'b'],
      },
    );
    expect(
      () => parseReleaseNotes(File(releaseNotesAsset).readAsStringSync()),
      returnsNormally,
    );
    expect(versionCode('1.2.3'), 10203);
    expect(versionCode('1.2'), 0);
  });
}
