import 'dart:async';

import 'package:careermatebd/shared/services/analytics/analytics_events.dart';
import 'package:careermatebd/shared/services/analytics/analytics_service.dart';
import 'package:careermatebd/shared/services/review/prompt_session.dart';
import 'package:careermatebd/shared/services/whats_new/release_notes.dart';
import 'package:careermatebd/shared/services/whats_new/whats_new_store.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final whatsNewPrompterProvider = Provider<WhatsNewPrompter>((ref) {
  return WhatsNewPrompter(
    store: ref.watch(whatsNewStoreProvider),
    loadNotes: ref.watch(releaseNotesLoaderProvider),
    session: ref.watch(promptSessionProvider),
    analytics: ref.watch(analyticsServiceProvider),
  );
});

/// Release notes to show for [version].
class WhatsNew {
  const WhatsNew({required this.version, required this.bullets});

  final String version;
  final List<String> bullets;
}

/// "You asked, we built": once after an update to a version that has
/// release notes. Never on a fresh install, never twice for a version, and
/// not in a launch that already showed another prompt (it stays due).
class WhatsNewPrompter {
  WhatsNewPrompter({
    required this.store,
    required this.loadNotes,
    required this.session,
    required this.analytics,
  });

  final WhatsNewStore store;
  final Future<Map<String, List<String>>> Function() loadNotes;
  final PromptSession session;
  final AnalyticsService analytics;

  /// The notes to show now for [version], or null. Never throws.
  Future<WhatsNew?> due(String version) async {
    try {
      if (!store.available) {
        return null;
      }
      final last = store.lastVersion;
      if (last == version) {
        return null;
      }
      if (last == null) {
        // Fresh install: nothing is new yet.
        await store.saveVersion(version);
        return null;
      }
      final bullets = (await loadNotes())[version];
      if (bullets == null) {
        await store.saveVersion(version);
        return null;
      }
      if (!session.claim(PromptKind.whatsNew)) {
        return null;
      }
      await store.saveVersion(version);
      unawaited(
        analytics.log(AnalyticsEvent.whatsNewShown(versionCode(version))),
      );
      return WhatsNew(version: version, bullets: bullets);
    } catch (_) {
      return null;
    }
  }
}

/// `1.2.3` as 10203, for analytics (a number, never free text); 0 when it
/// cannot be read.
int versionCode(String version) {
  final parts = version.split('.').map(int.tryParse).toList();
  if (parts.length != 3 ||
      parts.any((part) => part == null || part < 0 || part > 99)) {
    return 0;
  }
  return parts[0]! * 10000 + parts[1]! * 100 + parts[2]!;
}
