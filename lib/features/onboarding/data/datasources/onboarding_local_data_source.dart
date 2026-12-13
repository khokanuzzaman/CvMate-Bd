import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

final onboardingLocalDataSourceProvider = Provider<OnboardingLocalDataSource>((
  ref,
) {
  return const OnboardingLocalDataSource();
});

/// Hive-backed onboarding state: the `onboarding_completed` flag and the two
/// optional answers (goal, market). Enum names only, never free text.
class OnboardingLocalDataSource {
  const OnboardingLocalDataSource();

  static const String _boxName = 'onboarding_box';
  static const String _completedKey = 'onboarding_completed';

  /// Written by the v1 onboarding; still means "done" for existing users.
  static const String _legacySeenKey = 'onboarding_seen';

  static const String _answersBoxName = 'onboarding_answers_box';
  static const String _goalKey = 'goal';
  static const String _marketKey = 'market';

  Future<bool> isSeen() async {
    final box = await _openBox();
    return (box.get(_completedKey) ?? false) ||
        (box.get(_legacySeenKey) ?? false);
  }

  Future<void> markSeen() async {
    final box = await _openBox();
    await box.put(_completedKey, true);
  }

  Future<({String? goal, String? market})> readAnswers() async {
    final box = await _openAnswersBox();
    return (goal: box.get(_goalKey), market: box.get(_marketKey));
  }

  Future<void> writeAnswers({String? goal, String? market}) async {
    final box = await _openAnswersBox();
    await _putOrDelete(box, _goalKey, goal);
    await _putOrDelete(box, _marketKey, market);
  }

  Future<void> _putOrDelete(Box<String> box, String key, String? value) =>
      value == null ? box.delete(key) : box.put(key, value);

  Future<Box<bool>> _openBox() async {
    if (Hive.isBoxOpen(_boxName)) {
      return Hive.box<bool>(_boxName);
    }

    return Hive.openBox<bool>(_boxName);
  }

  Future<Box<String>> _openAnswersBox() async {
    if (Hive.isBoxOpen(_answersBoxName)) {
      return Hive.box<String>(_answersBoxName);
    }

    return Hive.openBox<String>(_answersBoxName);
  }
}
