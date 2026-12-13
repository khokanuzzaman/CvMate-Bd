import 'package:careermatebd/features/cv_builder/data/repositories/cv_repository_impl.dart';
import 'package:careermatebd/features/onboarding/data/repositories/onboarding_repository_impl.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Whether first-run onboarding is done. Resolved during the splash so the
/// router can decide between onboarding and login synchronously.
///
/// Someone who already has a CV on this device is an existing user: they
/// never see onboarding, even without the flag (it is then written).
final onboardingSeenControllerProvider =
    AsyncNotifierProvider<OnboardingSeenController, bool>(
      OnboardingSeenController.new,
    );

class OnboardingSeenController extends AsyncNotifier<bool> {
  @override
  Future<bool> build() async {
    try {
      if (await ref.read(onboardingRepositoryProvider).isOnboardingSeen()) {
        return true;
      }
    } catch (_) {
      // Storage unavailable: fall back to the CV check, then to showing
      // onboarding rather than blocking startup.
    }
    if (await _hasCvs()) {
      await _persistSeen();
      return true;
    }
    return false;
  }

  /// Marks onboarding as seen. State flips immediately; persistence is
  /// best-effort (worst case onboarding appears once more on the next launch).
  Future<void> markSeen() async {
    state = const AsyncData(true);
    await _persistSeen();
  }

  Future<bool> _hasCvs() async {
    try {
      final cvs = await ref.read(cvRepositoryProvider).getAllCvs();
      return cvs.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  Future<void> _persistSeen() async {
    try {
      await ref.read(onboardingRepositoryProvider).markOnboardingSeen();
    } catch (_) {
      // Intentionally ignored — see [markSeen].
    }
  }
}
