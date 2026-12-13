import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// What the one-time "What should CvMate do next?" survey remembers.
class NextFeatureSurveyRecord {
  const NextFeatureSurveyRecord({
    this.firstSeenAt,
    this.exports = 0,
    this.shown = false,
  });

  factory NextFeatureSurveyRecord.fromMap(Map<String, dynamic> map) {
    final first = map['firstSeenAt'];
    return NextFeatureSurveyRecord(
      firstSeenAt: first is int
          ? DateTime.fromMillisecondsSinceEpoch(first)
          : null,
      exports: map['exports'] is int ? map['exports'] as int : 0,
      shown: map['shown'] == true,
    );
  }

  /// When this device first checked the survey (counts the 7 days).
  final DateTime? firstSeenAt;

  /// Successful exports (share or print).
  final int exports;

  /// Shown once already (answered or not): never again.
  final bool shown;

  NextFeatureSurveyRecord copyWith({
    DateTime? firstSeenAt,
    int? exports,
    bool? shown,
  }) => NextFeatureSurveyRecord(
    firstSeenAt: firstSeenAt ?? this.firstSeenAt,
    exports: exports ?? this.exports,
    shown: shown ?? this.shown,
  );

  Map<String, dynamic> toMap() => {
    'firstSeenAt': ?firstSeenAt?.millisecondsSinceEpoch,
    'exports': exports,
    'shown': shown,
  };
}

abstract class NextFeatureSurveyStore {
  /// Null when nothing can be stored (then the survey never shows).
  Future<NextFeatureSurveyRecord?> load();

  Future<void> save(NextFeatureSurveyRecord record);
}

final nextFeatureSurveyStoreProvider = Provider<NextFeatureSurveyStore>((ref) {
  return const HiveNextFeatureSurveyStore();
});

/// Counts one successful export. Never throws.
Future<void> recordExportForNextFeatureSurvey(
  NextFeatureSurveyStore store,
) async {
  try {
    final record = await store.load();
    if (record != null && !record.shown) {
      await store.save(record.copyWith(exports: record.exports + 1));
    }
  } catch (_) {
    // Optional; must never affect an export.
  }
}

/// Hive, opened in `main()` ([openBox]); where it is not open (widget tests)
/// nothing is stored and the survey never shows.
class HiveNextFeatureSurveyStore implements NextFeatureSurveyStore {
  const HiveNextFeatureSurveyStore();

  static const String boxName = 'next_feature_survey_box';
  static const String _key = 'survey';

  static Future<void> openBox() => Hive.openBox<String>(boxName);

  Box<String>? get _box =>
      Hive.isBoxOpen(boxName) ? Hive.box<String>(boxName) : null;

  @override
  Future<NextFeatureSurveyRecord?> load() async {
    final box = _box;
    if (box == null) {
      return null;
    }
    final raw = box.get(_key);
    if (raw == null || raw.isEmpty) {
      return const NextFeatureSurveyRecord();
    }
    try {
      return NextFeatureSurveyRecord.fromMap(
        jsonDecode(raw) as Map<String, dynamic>,
      );
    } catch (_) {
      return const NextFeatureSurveyRecord();
    }
  }

  @override
  Future<void> save(NextFeatureSurveyRecord record) async {
    await _box?.put(_key, jsonEncode(record.toMap()));
  }
}

/// In-memory store for tests.
class MemoryNextFeatureSurveyStore implements NextFeatureSurveyStore {
  MemoryNextFeatureSurveyStore([this.record = const NextFeatureSurveyRecord()]);

  NextFeatureSurveyRecord record;

  @override
  Future<NextFeatureSurveyRecord?> load() async => record;

  @override
  Future<void> save(NextFeatureSurveyRecord record) async =>
      this.record = record;
}
