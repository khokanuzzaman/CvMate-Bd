import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// One-time guidance moments remembered on this device. No content.
enum GuidanceFlag {
  /// Set by onboarding v2: this user gets the Home "Getting started"
  /// checklist (people who installed before v2 do not).
  checklistEligible,
  checklistDismissed,

  // Builder coach marks, each shown once.
  tipProgress,
  tipAiImprove,
  tipPreview,

  /// The guest "create a free account" sheet.
  accountPrompt,

  // Firsts, for the checklist (and analytics).
  firstCvCreated,
  firstAiUsed,
  templatePicked,
  firstExport,

  /// The Home card after the first export ("What would make CvMate
  /// better?"), shown once ever.
  firstExportAsked,

  // A `checklist_item_done` already logged, one per checklist item.
  loggedCreateCv,
  loggedFillSections,
  loggedTryAi,
  loggedPickTemplate,
  loggedExportPdf,
}

abstract class GuidanceStore {
  /// False where storage is not set up (widget tests): then no guidance is
  /// shown at all.
  bool get available;

  Set<GuidanceFlag> load();

  Future<void> mark(GuidanceFlag flag);
}

final guidanceStoreProvider = Provider<GuidanceStore>((ref) {
  return const HiveGuidanceStore();
});

/// Hive, opened in `main()` ([openBox]). Where it is not open (widget
/// tests) the store is unavailable and does nothing.
class HiveGuidanceStore implements GuidanceStore {
  const HiveGuidanceStore();

  static const String boxName = 'guidance_box';

  static Future<void> openBox() => Hive.openBox<bool>(boxName);

  Box<bool>? get _box =>
      Hive.isBoxOpen(boxName) ? Hive.box<bool>(boxName) : null;

  @override
  bool get available => _box != null;

  @override
  Set<GuidanceFlag> load() {
    final box = _box;
    if (box == null) {
      return const {};
    }
    return {
      for (final flag in GuidanceFlag.values)
        if (box.get(flag.name) ?? false) flag,
    };
  }

  @override
  Future<void> mark(GuidanceFlag flag) async {
    await _box?.put(flag.name, true);
  }
}

/// In-memory store for tests.
class MemoryGuidanceStore implements GuidanceStore {
  MemoryGuidanceStore([Set<GuidanceFlag> initial = const {}])
    : flags = {...initial};

  final Set<GuidanceFlag> flags;

  @override
  bool get available => true;

  @override
  Set<GuidanceFlag> load() => {...flags};

  @override
  Future<void> mark(GuidanceFlag flag) async => flags.add(flag);
}
