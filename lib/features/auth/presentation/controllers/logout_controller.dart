import 'dart:async';

import 'package:careermatebd/features/auth/data/repositories/firebase_auth_repository_impl.dart';
import 'package:careermatebd/features/auth/presentation/controllers/auth_form_state.dart';
import 'package:careermatebd/features/cv_builder/data/repositories/cv_repository_impl.dart';
import 'package:careermatebd/shared/services/analytics/analytics_events.dart';
import 'package:careermatebd/shared/services/analytics/analytics_service.dart';
import 'package:careermatebd/shared/services/crash/crash_reporter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final logoutControllerProvider =
    NotifierProvider<LogoutController, AuthFormState>(LogoutController.new);

class LogoutController extends Notifier<AuthFormState> {
  @override
  AuthFormState build() => AuthFormState.initial();

  Future<bool> signOut() async {
    state = state.copyWith(
      isLoading: true,
      clearErrorMessage: true,
      clearSuccessMessage: true,
    );

    await _keepCvsWithAccount();
    final result = await ref.read(authRepositoryProvider).signOut();
    return result.when(
      success: (_) {
        unawaited(
          ref.read(analyticsServiceProvider).log(AnalyticsEvent.logout),
        );
        state = state.copyWith(
          isLoading: false,
          successMessage: 'Logged out successfully.',
          clearErrorMessage: true,
        );
        return true;
      },
      failure: (failure) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: failure.message,
          clearSuccessMessage: true,
        );
        return false;
      },
    );
  }

  /// Stamps CVs still unowned (e.g. saved before CVs had an owner and never
  /// synced) with the account logging out, so the guest and the next account
  /// cannot see or adopt them. Best-effort: logout goes ahead if this fails.
  Future<void> _keepCvsWithAccount() async {
    try {
      await ref.read(cvRepositoryImplProvider).adoptGuestCvs();
    } catch (_) {
      unawaited(
        ref
            .read(crashReporterProvider)
            .recordNonFatal(CrashArea.account, 'cv_owner_stamp_failed'),
      );
    }
  }
}
