import 'dart:convert';

import 'package:careermatebd/features/design_studio/domain/entities/cv_layout.dart';
import 'package:careermatebd/features/design_studio/domain/repositories/cv_layout_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

final cvLayoutRepositoryProvider = Provider<CvLayoutRepository>((ref) {
  return const HiveCvLayoutRepository();
});

/// Layouts on this device only: key = CV id, value = the layout's JSON.
///
/// The box is opened in `main()` ([openBox]), and only where Design Studio is
/// available. Where it is not open (release builds, widget tests) nothing is
/// stored or read, and the box is never created.
class HiveCvLayoutRepository implements CvLayoutRepository {
  const HiveCvLayoutRepository();

  static const String boxName = 'cv_layouts_box';

  static Future<void> openBox() => Hive.openBox<String>(boxName);

  Box<String>? get _box =>
      Hive.isBoxOpen(boxName) ? Hive.box<String>(boxName) : null;

  @override
  Future<CvLayout?> getLayout(String cvId) async {
    final raw = _box?.get(cvId);
    if (raw == null) {
      return null;
    }
    try {
      return CvLayout.tryParse(jsonDecode(raw));
    } on FormatException {
      return null;
    }
  }

  @override
  Future<void> saveLayout(String cvId, CvLayout layout) async {
    await _box?.put(cvId, jsonEncode(layout.toJson()));
  }

  @override
  Future<void> deleteLayout(String cvId) async {
    await _box?.delete(cvId);
  }

  @override
  Future<void> copyLayout({required String from, required String to}) async {
    final raw = _box?.get(from);
    if (raw != null) {
      await _box?.put(to, raw);
    }
  }

  @override
  Future<void> clearAll() async {
    await _box?.clear();
  }
}
