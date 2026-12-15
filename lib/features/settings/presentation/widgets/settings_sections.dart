import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/core/config/dev_labels.dart';
import 'package:careermatebd/core/config/env_config.dart';
import 'package:careermatebd/core/theme/app_colors.dart';
import 'package:careermatebd/core/theme/app_text_styles.dart';
import 'package:careermatebd/features/profile/presentation/widgets/settings_group.dart';
import 'package:careermatebd/features/settings/presentation/controllers/app_preferences_controller.dart';
import 'package:careermatebd/features/settings/presentation/controllers/settings_overview_controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// More settings > Account: who is signed in, the account actions and
/// Delete account (red, last).
class SettingsAccountGroup extends StatelessWidget {
  const SettingsAccountGroup({
    super.key,
    required this.userEmail,
    required this.isResettingPassword,
    required this.isLoggingOut,
    required this.isDeleting,
    required this.onLogin,
    required this.onRegister,
    required this.onResetPassword,
    required this.onLogout,
    required this.onDelete,
  });

  /// Null for a guest.
  final String? userEmail;
  final bool isResettingPassword;
  final bool isLoggingOut;
  final bool isDeleting;
  final VoidCallback onLogin;
  final VoidCallback onRegister;
  final VoidCallback onResetPassword;
  final VoidCallback onLogout;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final guest = userEmail == null;
    return SettingsGroup(
      children: [
        SettingsRow(
          leading: Icons.person_outline_rounded,
          label: guest
              ? AppStrings.settingsGuestMode
              : AppStrings.settingsSignedIn,
          subtitle: guest ? AppStrings.settingsGuestModeBody : userEmail,
        ),
        if (guest) ...[
          SettingsRow(
            leading: Icons.login_rounded,
            label: AppStrings.settingsLogin,
            trailing: SettingsRow.chevron,
            onTap: onLogin,
          ),
          SettingsRow(
            leading: Icons.app_registration_rounded,
            label: AppStrings.settingsRegister,
            trailing: SettingsRow.chevron,
            onTap: onRegister,
          ),
        ] else ...[
          SettingsRow(
            leading: Icons.lock_reset_rounded,
            label: isResettingPassword
                ? AppStrings.settingsResetSending
                : AppStrings.settingsResetPassword,
            enabled: !isResettingPassword,
            onTap: onResetPassword,
          ),
          SettingsRow(
            leading: Icons.logout_rounded,
            label: isLoggingOut
                ? AppStrings.settingsLoggingOut
                : AppStrings.settingsLogout,
            enabled: !isLoggingOut,
            onTap: onLogout,
          ),
        ],
        SettingsRow(
          leading: Icons.delete_forever_outlined,
          label: isDeleting
              ? AppStrings.deleteAccountDeleting
              : AppStrings.deleteAccount,
          destructive: true,
          enabled: !isDeleting,
          onTap: onDelete,
        ),
      ],
    );
  }
}

/// More settings > AI Settings: the AI consent switch (and the mock-AI note
/// in builds that use it).
class SettingsAiGroup extends ConsumerWidget {
  const SettingsAiGroup({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final aiConsent =
        ref.watch(appPreferencesControllerProvider).asData?.value.aiConsent ??
        false;
    Future<void> set(bool enabled) => _saveAndReport(
      context,
      ref
          .read(appPreferencesControllerProvider.notifier)
          .updateAiConsent(enabled: enabled),
    );

    return SettingsGroup(
      children: [
        SettingsRow(
          leading: Icons.auto_awesome_outlined,
          label: AppStrings.aiFeaturesSetting,
          subtitle: aiConsent
              ? AppStrings.aiFeaturesOnNote
              : AppStrings.aiFeaturesOffNote,
          trailing: Switch(value: aiConsent, onChanged: set),
          onTap: () => set(!aiConsent),
        ),
        if (EnvConfig.isMockAiActive)
          const SettingsRow(
            leading: Icons.science_outlined,
            label: DevLabels.mockAiTitle,
            subtitle: DevLabels.mockAiSubtitle,
          ),
      ],
    );
  }
}

/// More settings > Privacy > Share usage analytics. Takes effect at once: the
/// telemetry bootstrap listens to the preference.
class SettingsPrivacyGroup extends ConsumerWidget {
  const SettingsPrivacyGroup({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final share =
        ref
            .watch(appPreferencesControllerProvider)
            .asData
            ?.value
            .shareUsageAnalytics ??
        true;
    Future<void> set(bool enabled) => _saveAndReport(
      context,
      ref
          .read(appPreferencesControllerProvider.notifier)
          .updateShareUsageAnalytics(enabled: enabled),
    );

    return SettingsGroup(
      children: [
        SettingsRow(
          leading: Icons.insights_outlined,
          label: AppStrings.shareUsageAnalytics,
          subtitle: AppStrings.shareUsageAnalyticsNote,
          trailing: Switch(value: share, onChanged: set),
          onTap: () => set(!share),
        ),
      ],
    );
  }
}

/// More settings > Data Management: what is stored on this device and
/// "Clear all local data".
class SettingsDataGroup extends StatelessWidget {
  const SettingsDataGroup({
    super.key,
    required this.overview,
    required this.onClearData,
  });

  final SettingsOverviewState overview;
  final VoidCallback? onClearData;

  @override
  Widget build(BuildContext context) {
    return SettingsGroup(
      children: [
        _count(
          Icons.description_outlined,
          AppStrings.settingsSavedCvs,
          overview.cvCount,
        ),
        _count(
          Icons.mail_outline_rounded,
          AppStrings.settingsCoverLetters,
          overview.coverLetterCount,
        ),
        _count(
          Icons.work_outline_rounded,
          AppStrings.settingsJobApplications,
          overview.jobApplicationCount,
        ),
        _count(
          Icons.record_voice_over_outlined,
          AppStrings.settingsInterviewSessions,
          overview.interviewPrepSessionCount,
        ),
        SettingsRow(
          leading: Icons.delete_sweep_outlined,
          label: overview.isClearingLocalData
              ? AppStrings.settingsClearing
              : AppStrings.clearDataTitle,
          subtitle: AppStrings.settingsClearDataNote,
          destructive: true,
          enabled: onClearData != null,
          onTap: onClearData,
        ),
      ],
    );
  }

  static SettingsRow _count(IconData icon, String label, int value) {
    return SettingsRow(
      leading: icon,
      label: label,
      trailing: Text(
        '$value',
        style: AppTextStyles.body.copyWith(color: AppColors.muted),
      ),
    );
  }
}

/// More settings > About App: name, tagline and version.
class SettingsAboutGroup extends StatelessWidget {
  const SettingsAboutGroup({super.key, required this.versionLabel});

  final String versionLabel;

  @override
  Widget build(BuildContext context) {
    return SettingsGroup(
      children: [
        const SettingsRow(
          leading: Icons.info_outline_rounded,
          label: AppStrings.brandName,
          subtitle: '${AppStrings.aboutTagline}\n${AppStrings.aboutBody}',
        ),
        SettingsRow(
          leading: Icons.tag_rounded,
          label: AppStrings.settingsVersion,
          trailing: Text(
            versionLabel,
            style: AppTextStyles.body.copyWith(color: AppColors.muted),
          ),
        ),
      ],
    );
  }
}

/// More settings > Legal / Safety.
class SettingsLegalGroup extends StatelessWidget {
  const SettingsLegalGroup({
    super.key,
    required this.onOpenPrivacy,
    required this.onOpenTerms,
    required this.onOpenAiDisclaimer,
    required this.onOpenAtsDisclaimer,
  });

  final VoidCallback onOpenPrivacy;
  final VoidCallback onOpenTerms;
  final VoidCallback onOpenAiDisclaimer;
  final VoidCallback onOpenAtsDisclaimer;

  @override
  Widget build(BuildContext context) {
    return SettingsGroup(
      children: [
        SettingsRow(
          leading: Icons.privacy_tip_outlined,
          label: AppStrings.privacyPolicyTitle,
          trailing: SettingsRow.external,
          onTap: onOpenPrivacy,
        ),
        SettingsRow(
          leading: Icons.gavel_outlined,
          label: AppStrings.termsTitle,
          trailing: SettingsRow.external,
          onTap: onOpenTerms,
        ),
        SettingsRow(
          leading: Icons.warning_amber_rounded,
          label: AppStrings.settingsAiDisclaimer,
          trailing: SettingsRow.chevron,
          onTap: onOpenAiDisclaimer,
        ),
        SettingsRow(
          leading: Icons.fact_check_outlined,
          label: AppStrings.settingsAtsDisclaimer,
          trailing: SettingsRow.chevron,
          onTap: onOpenAtsDisclaimer,
        ),
      ],
    );
  }
}

/// More settings > Support / Feedback.
class SettingsSupportGroup extends StatelessWidget {
  const SettingsSupportGroup({
    super.key,
    required this.onSupport,
    required this.onFeedback,
    required this.onRate,
  });

  final VoidCallback onSupport;
  final VoidCallback onFeedback;
  final VoidCallback onRate;

  @override
  Widget build(BuildContext context) {
    return SettingsGroup(
      children: [
        SettingsRow(
          leading: Icons.support_agent_outlined,
          label: AppStrings.settingsSupportContact,
          trailing: SettingsRow.chevron,
          onTap: onSupport,
        ),
        SettingsRow(
          leading: Icons.forum_outlined,
          label: AppStrings.messageDeveloper,
          subtitle: AppStrings.messageDeveloperNote,
          trailing: SettingsRow.chevron,
          onTap: onFeedback,
        ),
        SettingsRow(
          leading: Icons.star_outline_rounded,
          label: AppStrings.rateCvMate,
          trailing: SettingsRow.external,
          onTap: onRate,
        ),
      ],
    );
  }
}

/// Saves a preference and shows the controller's message, if any.
Future<void> _saveAndReport(BuildContext context, Future<String?> save) async {
  final message = await save;
  if (!context.mounted || message == null) {
    return;
  }
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}
