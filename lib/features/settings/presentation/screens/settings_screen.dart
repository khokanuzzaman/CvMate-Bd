import 'package:careermatebd/app/constants/app_constants.dart';
import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/app/router/route_names.dart';
import 'package:careermatebd/core/theme/app_colors.dart';
import 'package:careermatebd/core/theme/app_spacing.dart';
import 'package:careermatebd/core/widgets/custom_app_bar.dart';
import 'package:careermatebd/core/widgets/custom_error_view.dart';
import 'package:careermatebd/core/widgets/section_label.dart';
import 'package:careermatebd/features/account_deletion/data/account_deletion_service.dart';
import 'package:careermatebd/features/account_deletion/presentation/controllers/account_deletion_controller.dart';
import 'package:careermatebd/features/account_deletion/presentation/widgets/delete_account_dialogs.dart';
import 'package:careermatebd/features/auth/presentation/controllers/auth_session_provider.dart';
import 'package:careermatebd/features/auth/presentation/controllers/forgot_password_controller.dart';
import 'package:careermatebd/features/auth/presentation/controllers/logout_controller.dart';
import 'package:careermatebd/features/cv_builder/data/cv_cloud_sync.dart';
import 'package:careermatebd/features/feedback/presentation/open_feedback.dart';
import 'package:careermatebd/features/profile/presentation/widgets/profile_dialogs.dart';
import 'package:careermatebd/features/profile/presentation/widgets/settings_group.dart';
import 'package:careermatebd/features/settings/presentation/controllers/settings_overview_controller.dart';
import 'package:careermatebd/features/settings/presentation/widgets/clear_data_dialog.dart';
import 'package:careermatebd/features/settings/presentation/widgets/settings_sections.dart';
import 'package:careermatebd/shared/services/analytics/analytics_params.dart';
import 'package:careermatebd/shared/services/review/review_prompter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// True while Settings > Delete account is running (dialogs included).
bool _deleteFlowOpen = false;

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentAuthUserProvider);
    final overview = ref.watch(settingsOverviewControllerProvider);
    final logoutState = ref.watch(logoutControllerProvider);
    final forgotPasswordState = ref.watch(forgotPasswordControllerProvider);
    final deletionState = ref.watch(accountDeletionControllerProvider);

    final versionLabel =
        overview.asData?.value.versionLabel ??
        AppStrings.settingsUnknownVersion;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: const CustomAppBar(title: AppStrings.settings),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screen,
            AppSpacing.s16,
            AppSpacing.screen,
            AppSpacing.s22,
          ),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppConstants.contentMaxWidth,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ..._section(
                      AppStrings.profileAccount,
                      SettingsAccountGroup(
                        userEmail: user?.email,
                        isResettingPassword: forgotPasswordState.isLoading,
                        isLoggingOut: logoutState.isLoading,
                        isDeleting: deletionState.isDeleting,
                        onLogin: () => context.push(RouteNames.loginPath),
                        onRegister: () => context.push(RouteNames.registerPath),
                        onResetPassword: () => _handleResetPassword(
                          context,
                          ref,
                          user?.email ?? '',
                        ),
                        onLogout: () => _confirmLogout(context, ref),
                        onDelete: () => _deleteAccount(context, ref),
                      ),
                      first: true,
                    ),
                    for (final error in [
                      logoutState.errorMessage,
                      forgotPasswordState.errorMessage,
                      deletionState.errorMessage,
                    ])
                      if (error != null) ...[
                        const SizedBox(height: AppSpacing.s12),
                        _InlineMessage(message: error, isError: true),
                      ],
                    ..._section(
                      AppStrings.settingsSectionAi,
                      const SettingsAiGroup(),
                    ),
                    ..._section(
                      AppStrings.privacySection,
                      const SettingsPrivacyGroup(),
                    ),
                    ..._section(
                      AppStrings.settingsSectionData,
                      overview.when(
                        loading: () => const SettingsGroup(
                          children: [
                            Padding(
                              padding: EdgeInsets.symmetric(
                                vertical: AppSpacing.s20,
                              ),
                              child: LinearProgressIndicator(minHeight: 8),
                            ),
                          ],
                        ),
                        error: (error, stackTrace) => CustomErrorView(
                          title: AppStrings.settingsSummaryError,
                          message: AppStrings.settingsSummaryErrorBody,
                          onRetry: () => ref
                              .read(settingsOverviewControllerProvider.notifier)
                              .reload(),
                        ),
                        data: (data) => SettingsDataGroup(
                          overview: data,
                          onClearData: data.isClearingLocalData
                              ? null
                              : () => _confirmClearData(context, ref),
                        ),
                      ),
                    ),
                    ..._section(
                      AppStrings.settingsSectionAbout,
                      SettingsAboutGroup(versionLabel: versionLabel),
                    ),
                    ..._section(
                      AppStrings.settingsSectionLegal,
                      SettingsLegalGroup(
                        onOpenPrivacy: () => openPrivacyPolicy(context, ref),
                        onOpenTerms: () => openTermsOfUse(context, ref),
                        onOpenAiDisclaimer: () => _showInfoDialog(
                          context,
                          title: AppStrings.settingsAiDisclaimerTitle,
                          body: AppStrings.settingsAiDisclaimerBody,
                        ),
                        onOpenAtsDisclaimer: () => _showInfoDialog(
                          context,
                          title: AppStrings.settingsAtsDisclaimerTitle,
                          body: AppStrings.settingsAtsDisclaimerBody,
                        ),
                      ),
                    ),
                    ..._section(
                      AppStrings.settingsSectionSupport,
                      SettingsSupportGroup(
                        onSupport: () => _showInfoDialog(
                          context,
                          title: AppStrings.supportTitle,
                          body: AppStrings.supportBody,
                        ),
                        onFeedback: () =>
                            openFeedback(context, FeedbackEntry.settings),
                        onRate: () => _rateApp(context, ref),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// A section as on Profile: label, s8, the group; s20 above all but the
  /// first.
  static List<Widget> _section(
    String title,
    Widget group, {
    bool first = false,
  }) {
    return [
      if (!first) const SizedBox(height: AppSpacing.s20),
      SectionLabel(title),
      const SizedBox(height: AppSpacing.s8),
      group,
    ];
  }

  /// Confirm → delete (asking for the password if the server wants a recent
  /// sign-in) → back to onboarding. The steps live in
  /// [AccountDeletionController]; this only drives the dialogs.
  Future<void> _deleteAccount(BuildContext context, WidgetRef ref) async {
    // One flow at a time: a double tap must not open a second dialog (the
    // button is only disabled once the server call starts).
    if (_deleteFlowOpen) {
      return;
    }
    _deleteFlowOpen = true;
    try {
      await _runDeleteFlow(context, ref);
    } finally {
      _deleteFlowOpen = false;
    }
  }

  Future<void> _runDeleteFlow(BuildContext context, WidgetRef ref) async {
    final hasAccount = ref.read(currentAuthUserProvider) != null;
    if (!await confirmAccountDeletion(context, hasAccount: hasAccount) ||
        !context.mounted) {
      return;
    }
    final controller = ref.read(accountDeletionControllerProvider.notifier);
    var outcome = await controller.delete();
    if (outcome == AccountDeletionOutcome.needsPassword && context.mounted) {
      final password = await askPasswordForDeletion(context);
      if (password == null || !context.mounted) {
        return;
      }
      outcome = await controller.delete(password: password);
    }
    if (outcome != AccountDeletionOutcome.deleted || !context.mounted) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            hasAccount
                ? AppStrings.deleteAccountDone
                : AppStrings.deleteLocalDataDone,
          ),
        ),
      );
    context.go(RouteNames.onboardingPath);
  }

  /// Opens CvMate's App Store page (the user's own tap, so no rating rules).
  Future<void> _rateApp(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(reviewPrompterProvider).openStoreListing();
    } catch (_) {
      if (!context.mounted) {
        return;
      }
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text(AppStrings.rateCvMateFailed)),
        );
    }
  }

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text(AppStrings.settingsLogout),
          content: const Text(AppStrings.settingsLogOutBody),
          actions: [
            OutlinedButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text(AppStrings.logOutCancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text(AppStrings.settingsLogout),
            ),
          ],
        );
      },
    );

    if (shouldLogout != true) {
      return;
    }

    final success = await ref.read(logoutControllerProvider.notifier).signOut();
    if (!context.mounted) {
      return;
    }

    final state = ref.read(logoutControllerProvider);
    final message = success
        ? (state.successMessage ?? AppStrings.settingsLoggedOut)
        : (state.errorMessage ?? AppStrings.settingsLogoutFailed);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));

    if (success) {
      context.go(RouteNames.onboardingPath);
    }
  }

  Future<void> _handleResetPassword(
    BuildContext context,
    WidgetRef ref,
    String email,
  ) async {
    final success = await ref
        .read(forgotPasswordControllerProvider.notifier)
        .sendResetLink(email: email);
    if (!context.mounted) {
      return;
    }

    final state = ref.read(forgotPasswordControllerProvider);
    final message = success
        ? (state.successMessage ?? AppStrings.settingsResetSent)
        : (state.errorMessage ?? AppStrings.settingsResetFailed);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _confirmClearData(BuildContext context, WidgetRef ref) async {
    final choice = await showClearDataDialog(
      context,
      hasCloudBackup:
          ref.read(cloudBackupStatusProvider) == CloudBackupStatus.on,
    );
    if (choice == null || !context.mounted) {
      return;
    }

    final message = await ref
        .read(settingsOverviewControllerProvider.notifier)
        .clearAllLocalCareerData(includeCloudBackup: choice.includeCloudBackup);
    if (!context.mounted || message == null) {
      return;
    }

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _showInfoDialog(
    BuildContext context, {
    required String title,
    required String body,
  }) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(title),
          content: SingleChildScrollView(child: Text(body)),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text(AppStrings.legalClose),
            ),
          ],
        );
      },
    );
  }
}

class _InlineMessage extends StatelessWidget {
  const _InlineMessage({required this.message, required this.isError});

  final String message;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final foreground = isError ? colorScheme.error : const Color(0xFF0D6B44);
    final background = isError
        ? colorScheme.error.withValues(alpha: 0.08)
        : const Color(0xFFDFF7EA);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        message,
        style: Theme.of(
          context,
        ).textTheme.bodyMedium?.copyWith(color: foreground),
      ),
    );
  }
}
