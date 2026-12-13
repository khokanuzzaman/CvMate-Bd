import 'dart:convert';

import 'package:careermatebd/features/cv_builder/data/dtos/cv_profile_dto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

final cvLocalDataSourceProvider = Provider<CvLocalDataSource>((ref) {
  return const CvLocalDataSource();
});

/// A CV as stored on this device, with the account it belongs to.
///
/// [ownerUid] is null for a guest CV that no account has adopted yet.
typedef LocalCv = ({CvProfileDto dto, String? ownerUid});

class CvLocalDataSource {
  const CvLocalDataSource();

  static const String _boxName = 'cv_profiles_box';

  /// Device-only key kept next to the CV fields in the Hive record. It is not
  /// part of [CvProfileDto], so it never reaches Firestore.
  static const String _ownerKey = 'localOwnerUid';

  Future<List<LocalCv>> getAllCvs() async {
    final box = await _openBox();
    return box.values.map(_decode).toList();
  }

  Future<LocalCv?> getCvById(String id) async {
    final box = await _openBox();
    final raw = box.get(id);
    if (raw == null) {
      return null;
    }

    return _decode(raw);
  }

  Future<void> saveCv(CvProfileDto dto, {String? ownerUid}) async {
    final box = await _openBox();
    await box.put(
      dto.profile.id,
      jsonEncode({...dto.toMap(), _ownerKey: ?ownerUid}),
    );
  }

  Future<void> deleteCv(String id) async {
    final box = await _openBox();
    await box.delete(id);
  }

  Future<void> clearAllCvs() async {
    final box = await _openBox();
    await box.clear();
  }

  static LocalCv _decode(String raw) {
    final map = jsonDecode(raw) as Map<String, dynamic>;
    final owner = map[_ownerKey];
    return (
      dto: CvProfileDto.fromMap(map),
      ownerUid: owner is String && owner.isNotEmpty ? owner : null,
    );
  }

  Future<Box<String>> _openBox() async {
    if (Hive.isBoxOpen(_boxName)) {
      return Hive.box<String>(_boxName);
    }

    return Hive.openBox<String>(_boxName);
  }
}
