import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/app/router/main_tabs.dart';
import 'package:careermatebd/app/router/route_names.dart';
import 'package:careermatebd/core/theme/app_colors.dart';
import 'package:careermatebd/core/theme/app_spacing.dart';
import 'package:careermatebd/core/theme/app_text_styles.dart';
import 'package:careermatebd/core/widgets/bottom_nav_bar.dart';
import 'package:careermatebd/core/widgets/section_label.dart';
import 'package:careermatebd/features/auth/presentation/controllers/auth_session_provider.dart';
import 'package:careermatebd/features/auth/presentation/controllers/logout_controller.dart';
import 'package:careermatebd/features/cv_builder/data/cv_cloud_sync.dart';
import 'package:careermatebd/features/feedback/presentation/open_feedback.dart';
import 'package:careermatebd/features/profile/presentation/controllers/profile_providers.dart';
import 'package:careermatebd/features/profile/presentation/widgets/go_pro_banner.dart';
import 'package:careermatebd/features/profile/presentation/widgets/profile_account_card.dart';
import 'package:careermatebd/features/profile/presentation/widgets/profile_dialogs.dart';
import 'package:careermatebd/features/profile/presentation/widgets/settings_group.dart';
import 'package:careermatebd/features/subscription/presentation/widgets/ai_actions_left_label.dart';
import 'package:careermatebd/shared/services/analytics/analytics_params.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// The Profile tab: account and plan, Go Pro, preferences, backup status and
/// log out. Everything else from the old Settings screen stays reachable
/// through "More settings".
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentAuthUserProvider);
    final isPro = ref.watch(profileIsProProvider);
    final backup = ref.watch(cloudBackupStatusProvider);
    final version = ref.watch(appVersionLabelProvider).asData?.value;
    final loggingOut = ref.watch(logoutControllerProvider).isLoading;

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screen,
            AppSpacing.s16,
            AppSpacing.screen,
            AppSpacing.s22,
          ),
          children: [
            Text(AppStrings.profileTitle, style: AppTextStyles.h1),
            const SizedBox(height: AppSpacing.s16),
            ProfileAccountCard(user: user, isPro: isPro),
            const SizedBox(height: AppSpacing.s8),
            const AiActionsLeftLabel(),
            if (isPro == false) ...[
              const SizedBox(height: AppSpacing.s14),
              GoProBanner(
                onSeePlans: () =>
                    context.push('${RouteNames.paywallPath}?source=profile'),
              ),
            ],
            // Under Go Pro, or under the account card for Pro users.
            const SizedBox(height: AppSpacing.s14),
            SettingsGroup(
              children: [
                SettingsRow(
                  leading: Icons.forum_outlined,
                  label: AppStrings.messageDeveloper,
                  subtitle: AppStrings.messageDeveloperNote,
                  trailing: SettingsRow.chevron,
                  onTap: () => openFeedback(context, FeedbackEntry.profile),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s20),
            const SectionLabel(AppStrings.profileAccount),
            const SizedBox(height: AppSpacing.s8),
            SettingsGroup(
              children: [
                SettingsRow(
                  label: AppStrings.profileCloudBackup,
                  subtitle: backup == CloudBackupStatus.on
                      ? AppStrings.profileCloudOnNote
                      : AppStrings.profileCloudOffNote,
                  trailing: _BackupPill(on: backup == CloudBackupStatus.on),
                ),
                // Restore lives on the paywall (with the store terms).
                SettingsRow(
                  label: AppStrings.paywallRestore,
                  trailing: SettingsRow.chevron,
                  onTap: () =>
                      context.push('${RouteNames.paywallPath}?source=restore'),
                ),
                SettingsRow(
                  label: AppStrings.privacyPolicyTitle,
                  trailing: SettingsRow.external,
                  onTap: () => openPrivacyPolicy(context, ref),
                ),
                SettingsRow(
                  label: AppStrings.termsTitle,
                  trailing: SettingsRow.external,
                  onTap: () => openTermsOfUse(context, ref),
                ),
                SettingsRow(
                  label: AppStrings.profileMoreSettings,
                  trailing: SettingsRow.chevron,
                  onTap: () => context.push(RouteNames.settingsPath),
                ),
                if (user == null) ...[
                  SettingsRow(
                    label: AppStrings.profileLogIn,
                    trailing: SettingsRow.chevron,
                    onTap: () => context.push(RouteNames.loginPath),
                  ),
                  SettingsRow(
                    label: AppStrings.profileCreateAccount,
                    trailing: SettingsRow.chevron,
                    onTap: () => context.push(RouteNames.registerPath),
                  ),
                ] else
                  SettingsRow(
                    label: AppStrings.profileLogOut,
                    destructive: true,
                    enabled: !loggingOut,
                    onTap: () => confirmAndLogOut(context, ref),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.s20),
            const SectionLabel(AppStrings.profileHelp),
            const SizedBox(height: AppSpacing.s8),
            SettingsGroup(
              children: [
                SettingsRow(
                  label: AppStrings.helpFeedbackTitle,
                  subtitle: AppStrings.helpFeedbackNote,
                  trailing: SettingsRow.chevron,
                  onTap: () => context.push(RouteNames.helpFeedbackPath),
                ),
                SettingsRow(
                  label: AppStrings.howToTitle,
                  trailing: SettingsRow.chevron,
                  onTap: () => context.push(RouteNames.howToUsePath),
                ),
              ],
            ),
            if (version != null) ...[
              const SizedBox(height: AppSpacing.s20),
              Center(
                child: Text(
                  AppStrings.profileVersion(version),
                  style: AppTextStyles.bodySm.copyWith(color: AppColors.muted2),
                ),
              ),
            ],
          ],
        ),
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: MainTabs.profile,
        onTap: (index) =>
            MainTabs.open(context, index, current: MainTabs.profile),
      ),
    );
  }
}

class _BackupPill extends StatelessWidget {
  const _BackupPill({required this.on});

  final bool on;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s14,
        vertical: AppSpacing.s6,
      ),
      decoration: BoxDecoration(
        color: on ? AppColors.successSoft : AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(999),
        border: on ? null : Border.all(color: AppColors.lineStrong),
      ),
      child: Text(
        on ? AppStrings.profileCloudOn : AppStrings.profileCloudOff,
        style: AppTextStyles.bodySm.copyWith(
          color: on ? AppColors.successText : AppColors.muted,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
