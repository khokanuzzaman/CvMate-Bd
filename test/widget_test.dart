import 'dart:async';

import 'package:careermatebd/app/app.dart';
import 'package:careermatebd/app/constants/app_constants.dart';
import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/core/utils/result.dart';
import 'package:careermatebd/features/auth/data/repositories/firebase_auth_repository_impl.dart';
import 'package:careermatebd/features/auth/domain/entities/auth_user.dart';
import 'package:careermatebd/features/auth/domain/repositories/auth_repository.dart';
import 'package:careermatebd/features/onboarding/data/repositories/onboarding_repository_impl.dart';
import 'package:careermatebd/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:careermatebd/features/settings/domain/entities/app_preferences.dart';
import 'package:careermatebd/features/settings/domain/repositories/settings_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_onboarding_repository.dart';

void main() {
  testWidgets('first run: splash → welcome cards → Look around first → home', (
    WidgetTester tester,
  ) async {
    final onboarding = FakeOnboardingRepository();
    await _pumpApp(tester, onboardingRepository: onboarding);

    // Splash brand screen.
    expect(find.text(AppStrings.brandName), findsOneWidget);
    expect(find.text(AppStrings.splashTagline), findsOneWidget);

    await tester.pump(AppConstants.splashDuration);
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.onboardingBuildTitle), findsOneWidget);

    await tester.tap(find.text(AppStrings.onboardingSkip));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.onboardingSkip));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.onboardingLookAround));
    await tester.pumpAndSettle();

    expect(onboarding.seen, isTrue);
    expect(find.text(AppStrings.homeTitle), findsOneWidget);
    expect(find.text(AppStrings.homeHeroCardTitle), findsOneWidget);
  });

  testWidgets('returning user (onboarding seen) lands on login', (
    WidgetTester tester,
  ) async {
    await _pumpApp(
      tester,
      onboardingRepository: FakeOnboardingRepository(seen: true),
    );

    await tester.pump(AppConstants.splashDuration);
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.loginTitle), findsOneWidget);
    expect(find.text(AppStrings.onboardingBuildTitle), findsNothing);
  });
}

Future<void> _pumpApp(
  WidgetTester tester, {
  required FakeOnboardingRepository onboardingRepository,
}) async {
  final repository = _FakeAuthRepository();
  final settingsRepository = _FakeSettingsRepository();
  addTearDown(repository.dispose);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(repository),
        settingsRepositoryProvider.overrideWithValue(settingsRepository),
        onboardingRepositoryProvider.overrideWithValue(onboardingRepository),
      ],
      child: const CareerMateApp(),
    ),
  );
}

class _FakeAuthRepository implements AuthRepository {
  _FakeAuthRepository();

  final StreamController<AuthUser?> _controller =
      StreamController<AuthUser?>.broadcast();

  @override
  AuthUser? get currentUser => null;

  @override
  Stream<AuthUser?> authStateChanges() async* {
    yield currentUser;
    yield* _controller.stream;
  }

  @override
  Future<Result<AuthUser>> createUserWithEmailAndPassword({
    required String email,
    required String password,
    String? displayName,
  }) async {
    return Success(AuthUser(uid: 'test-user', email: email));
  }

  @override
  Future<Result<void>> sendPasswordResetEmail({required String email}) async {
    return const Success<void>(null);
  }

  @override
  Future<Result<AuthUser>> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    return Success(AuthUser(uid: 'test-user', email: email));
  }

  @override
  Future<Result<AuthUser>> signInAnonymously() async {
    return const Success(
      AuthUser(uid: 'guest-user', email: '', isAnonymous: true),
    );
  }

  @override
  Future<Result<AuthUser>> linkEmailAndPassword({
    required String email,
    required String password,
  }) async {
    return Success(AuthUser(uid: 'test-user', email: email));
  }

  @override
  Future<Result<void>> signOut() async {
    return const Success<void>(null);
  }

  @override
  Future<Result<void>> reauthenticateWithPassword(String password) async =>
      const Success<void>(null);

  Future<void> dispose() async {
    await _controller.close();
  }
}

class _FakeSettingsRepository implements SettingsRepository {
  AppPreferences _preferences = const AppPreferences.defaults();

  @override
  Future<AppPreferences> loadPreferences() async {
    return _preferences;
  }

  @override
  Future<AppPreferences> savePreferences(AppPreferences preferences) async {
    _preferences = preferences;
    return _preferences;
  }
}
