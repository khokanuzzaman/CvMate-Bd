import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// What the satisfaction prompt remembers between launches. No content,
/// not even the score.
class CsatRecord {
  const CsatRecord({this.successfulExports = 0, this.lastAskedAt});

  factory CsatRecord.fromMap(Map<String, dynamic> map) {
    final exports = map['successfulExports'];
    final last = map['lastAskedAt'];
    return CsatRecord(
      successfulExports: exports is int ? exports : 0,
      lastAskedAt: last is int
          ? DateTime.fromMillisecondsSinceEpoch(last)
          : null,
    );
  }

  final int successfulExports;
  final DateTime? lastAskedAt;

  CsatRecord copyWith({int? successfulExports, DateTime? lastAskedAt}) =>
      CsatRecord(
        successfulExports: successfulExports ?? this.successfulExports,
        lastAskedAt: lastAskedAt ?? this.lastAskedAt,
      );

  Map<String, dynamic> toMap() => {
    'successfulExports': successfulExports,
    'lastAskedAt': ?lastAskedAt?.millisecondsSinceEpoch,
  };
}

abstract class CsatStore {
  Future<CsatRecord> load();
  Future<void> save(CsatRecord record);
}

final csatStoreProvider = Provider<CsatStore>((ref) => const HiveCsatStore());

/// Hive, opened in `main()` ([openBox]); where it is not open (widget tests)
/// nothing is stored and the prompt never shows.
class HiveCsatStore implements CsatStore {
  const HiveCsatStore();

  static const String boxName = 'csat_prompt_box';
  static const String _key = 'csat_prompt';

  static Future<void> openBox() => Hive.openBox<String>(boxName);

  Box<String>? get _box =>
      Hive.isBoxOpen(boxName) ? Hive.box<String>(boxName) : null;

  @override
  Future<CsatRecord> load() async {
    final box = _box;
    if (box == null) {
      throw StateError('csat box not open');
    }
    final raw = box.get(_key);
    if (raw == null || raw.isEmpty) {
      return const CsatRecord();
    }
    try {
      return CsatRecord.fromMap(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return const CsatRecord();
    }
  }

  @override
  Future<void> save(CsatRecord record) async {
    await _box?.put(_key, jsonEncode(record.toMap()));
  }
}

/// In-memory store for tests.
class MemoryCsatStore implements CsatStore {
  MemoryCsatStore([this.record = const CsatRecord()]);

  CsatRecord record;

  @override
  Future<CsatRecord> load() async => record;

  @override
  Future<void> save(CsatRecord record) async => this.record = record;
}
