import 'dart:async';

import 'package:careermatebd/shared/services/guidance/guidance_store.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What guidance has already happened, and whether guidance is on at all.
class GuidanceState {
  const GuidanceState({required this.available, required this.done});

  final bool available;
  final Set<GuidanceFlag> done;

  bool has(GuidanceFlag flag) => done.contains(flag);
}

final guidanceControllerProvider =
    NotifierProvider<GuidanceController, GuidanceState>(GuidanceController.new);

class GuidanceController extends Notifier<GuidanceState> {
  @override
  GuidanceState build() {
    final store = ref.read(guidanceStoreProvider);
    try {
      return GuidanceState(available: store.available, done: store.load());
    } catch (_) {
      return const GuidanceState(available: false, done: {});
    }
  }

  /// Sets [flag] once. True only the first time, and only when guidance is
  /// available (so nothing "first" happens in widget tests without a store).
  bool markOnce(GuidanceFlag flag) {
    if (!state.available || state.has(flag)) {
      return false;
    }
    state = GuidanceState(available: true, done: {...state.done, flag});
    unawaited(_persist(flag));
    return true;
  }

  Future<void> _persist(GuidanceFlag flag) async {
    try {
      await ref.read(guidanceStoreProvider).mark(flag);
    } catch (_) {
      // Best-effort: worst case a tip shows once more next launch.
    }
  }
}
