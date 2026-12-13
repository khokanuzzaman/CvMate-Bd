import 'package:careermatebd/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:careermatebd/features/settings/domain/entities/app_preferences.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final appPreferencesControllerProvider =
    AsyncNotifierProvider<AppPreferencesController, AppPreferences>(
      AppPreferencesController.new,
    );

class AppPreferencesController extends AsyncNotifier<AppPreferences> {
  @override
  Future<AppPreferences> build() {
    return ref.read(settingsRepositoryProvider).loadPreferences();
  }

  Future<String?> updateThemeMode(ThemeMode themeMode) async {
    final current = state.asData?.value ?? const AppPreferences.defaults();
    final next = current.copyWith(themeMode: themeMode);
    state = AsyncData(next);

    try {
      final saved = await ref
          .read(settingsRepositoryProvider)
          .savePreferences(next);
      state = AsyncData(saved);
      return 'Theme preference saved.';
    } catch (_) {
      state = AsyncData(current);
      return 'Could not save theme preference.';
    }
  }

  Future<String?> updateLanguagePreference(
    AppLanguagePreference languagePreference,
  ) async {
    final current = state.asData?.value ?? const AppPreferences.defaults();
    final next = current.copyWith(languagePreference: languagePreference);
    state = AsyncData(next);

    try {
      final saved = await ref
          .read(settingsRepositoryProvider)
          .savePreferences(next);
      state = AsyncData(saved);
      return 'Language preference saved.';
    } catch (_) {
      state = AsyncData(current);
      return 'Could not save language preference.';
    }
  }

  /// Turns AI features on or off (the consent sheet and the Settings switch).
  Future<String?> updateAiConsent({required bool enabled}) async {
    final current = state.asData?.value ?? await future;
    final next = current.copyWith(aiConsent: enabled);
    state = AsyncData(next);

    try {
      final saved = await ref
          .read(settingsRepositoryProvider)
          .savePreferences(next);
      state = AsyncData(saved);
      return enabled ? 'AI features turned on.' : 'AI features turned off.';
    } catch (_) {
      state = AsyncData(current);
      return 'Could not save the AI setting.';
    }
  }

  /// Settings > Privacy > Share usage analytics. Applied at once by the
  /// telemetry bootstrap, which listens to this provider.
  Future<String?> updateShareUsageAnalytics({required bool enabled}) async {
    final current = state.asData?.value ?? await future;
    final next = current.copyWith(shareUsageAnalytics: enabled);
    state = AsyncData(next);

    try {
      final saved = await ref
          .read(settingsRepositoryProvider)
          .savePreferences(next);
      state = AsyncData(saved);
      return null;
    } catch (_) {
      state = AsyncData(current);
      return 'Could not save the analytics setting.';
    }
  }
}
