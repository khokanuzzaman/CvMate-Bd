import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/features/auth/presentation/controllers/auth_session_provider.dart';
import 'package:careermatebd/features/auth/presentation/controllers/new_account_session_provider.dart';
import 'package:careermatebd/features/onboarding/presentation/controllers/first_session_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Home's greeting: "Welcome" in the first session (onboarding just
/// finished, or an account created in this session), afterwards
/// "Welcome back, Sara" (first name), or "Welcome back" without a name (guests).
final homeGreetingProvider = Provider<String>((ref) {
  final firstSession =
      ref.watch(isNewAccountSessionProvider) || ref.watch(firstSessionProvider);
  if (firstSession) {
    return AppStrings.homeWelcomeEyebrowNew;
  }
  final displayName = ref.watch(currentAuthUserProvider)?.displayName;
  final name = displayName?.trim().split(RegExp(r'\s+')).first ?? '';
  return name.isEmpty
      ? AppStrings.homeWelcomeEyebrow
      : AppStrings.homeWelcomeBackNamed(name);
});
