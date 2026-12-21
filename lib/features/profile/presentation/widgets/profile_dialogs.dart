import 'package:careermatebd/app/constants/app_links.dart';
import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/app/router/route_names.dart';
import 'package:careermatebd/features/auth/presentation/controllers/logout_controller.dart';
import 'package:careermatebd/shared/services/links/url_opener.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Opens the published Terms of Use.
Future<void> openTermsOfUse(BuildContext context, WidgetRef ref) =>
    _openLegalPage(context, ref, AppLinks.termsOfUse);

/// Opens the published Privacy Policy.
Future<void> openPrivacyPolicy(BuildContext context, WidgetRef ref) =>
    _openLegalPage(context, ref, AppLinks.privacyPolicy);

/// Opens [url] in the browser. With no URL configured, or when it cannot be
/// opened (no browser, offline), the in-app text is shown instead.
Future<void> _openLegalPage(
  BuildContext context,
  WidgetRef ref,
  String url,
) async {
  final uri = Uri.tryParse(url.trim());
  final opened =
      uri != null && uri.hasScheme && await ref.read(urlOpenerProvider)(uri);
  if (!opened && context.mounted) {
    await showPrivacyTermsDialog(context);
  }
}

/// Shows the privacy policy and terms (the same texts Settings shows).
Future<void> showPrivacyTermsDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text(AppStrings.profilePrivacyTerms),
      content: const SingleChildScrollView(
        child: Text(
          '${AppStrings.privacyPolicyBody}\n\n${AppStrings.termsBody}',
        ),
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: const Text(AppStrings.legalClose),
        ),
      ],
    ),
  );
}

/// Confirms, signs out through [LogoutController] and returns to onboarding.
Future<void> confirmAndLogOut(BuildContext context, WidgetRef ref) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text(AppStrings.logOutTitle),
      content: const Text(AppStrings.logOutBody),
      actions: [
        OutlinedButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text(AppStrings.logOutCancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: const Text(AppStrings.profileLogOut),
        ),
      ],
    ),
  );
  if (confirmed != true) {
    return;
  }

  final success = await ref.read(logoutControllerProvider.notifier).signOut();
  if (!context.mounted) {
    return;
  }

  final state = ref.read(logoutControllerProvider);
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        success
            ? (state.successMessage ?? 'Logged out successfully.')
            : (state.errorMessage ?? 'Could not log out right now.'),
      ),
    ),
  );

  if (success) {
    context.go(RouteNames.onboardingPath);
  }
}
