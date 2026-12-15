import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// The app version the "What's new" rules last saw on this device.
abstract class WhatsNewStore {
  /// False where storage is not set up (widget tests): then nothing shows.
  bool get available;

  /// Null on a fresh install (nothing seen yet).
  String? get lastVersion;

  Future<void> saveVersion(String version);
}

final whatsNewStoreProvider = Provider<WhatsNewStore>((ref) {
  return const HiveWhatsNewStore();
});

/// Hive, opened in `main()` ([openBox]).
class HiveWhatsNewStore implements WhatsNewStore {
  const HiveWhatsNewStore();

  static const String boxName = 'whats_new_box';
  static const String _key = 'last_version';

  static Future<void> openBox() => Hive.openBox<String>(boxName);

  Box<String>? get _box =>
      Hive.isBoxOpen(boxName) ? Hive.box<String>(boxName) : null;

  @override
  bool get available => _box != null;

  @override
  String? get lastVersion => _box?.get(_key);

  @override
  Future<void> saveVersion(String version) async => _box?.put(_key, version);
}

/// In-memory store for tests.
class MemoryWhatsNewStore implements WhatsNewStore {
  MemoryWhatsNewStore([this.lastVersion]);

  @override
  bool get available => true;

  @override
  String? lastVersion;

  @override
  Future<void> saveVersion(String version) async => lastVersion = version;
}
