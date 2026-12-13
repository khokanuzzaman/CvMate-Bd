import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// When the "why are you leaving?" sheet was last shown. No content.
abstract class PaywallExitStore {
  /// Null when nothing can be stored (then the sheet is never shown).
  Future<DateTime?> lastAskedAt();

  /// Whether the store can remember anything at all.
  bool get isAvailable;

  Future<void> setLastAskedAt(DateTime at);
}

final paywallExitStoreProvider = Provider<PaywallExitStore>((ref) {
  return const HivePaywallExitStore();
});

/// Hive, opened in `main()` ([openBox]); where it is not open (widget tests)
/// nothing is stored and the sheet is never shown.
class HivePaywallExitStore implements PaywallExitStore {
  const HivePaywallExitStore();

  static const String boxName = 'paywall_exit_box';
  static const String _key = 'last_asked_at';

  static Future<void> openBox() => Hive.openBox<int>(boxName);

  Box<int>? get _box => Hive.isBoxOpen(boxName) ? Hive.box<int>(boxName) : null;

  @override
  bool get isAvailable => _box != null;

  @override
  Future<DateTime?> lastAskedAt() async {
    final ms = _box?.get(_key);
    return ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms);
  }

  @override
  Future<void> setLastAskedAt(DateTime at) async {
    await _box?.put(_key, at.millisecondsSinceEpoch);
  }
}

/// In-memory store for tests.
class MemoryPaywallExitStore implements PaywallExitStore {
  MemoryPaywallExitStore([this.lastAsked]);

  DateTime? lastAsked;

  @override
  bool get isAvailable => true;

  @override
  Future<DateTime?> lastAskedAt() async => lastAsked;

  @override
  Future<void> setLastAskedAt(DateTime at) async => lastAsked = at;
}
