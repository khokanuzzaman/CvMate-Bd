import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/app/router/route_names.dart';
import 'package:careermatebd/core/theme/app_colors.dart';
import 'package:careermatebd/core/theme/app_radii.dart';
import 'package:careermatebd/core/theme/app_spacing.dart';
import 'package:careermatebd/core/theme/app_text_styles.dart';
import 'package:careermatebd/core/widgets/app_card.dart';
import 'package:careermatebd/core/widgets/app_top_bar.dart';
import 'package:careermatebd/core/widgets/section_label.dart';
import 'package:careermatebd/features/profile/presentation/widgets/settings_group.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

/// Profile > How to use CvMate: six short cards (each opens its feature),
/// then Replay intro and Send feedback.
class HowToUseScreen extends StatelessWidget {
  const HowToUseScreen({super.key});

  static const List<_HowTo> _cards = [
    _HowTo(
      icon: Icons.note_add_outlined,
      title: AppStrings.howToBuildTitle,
      body: AppStrings.howToBuildBody,
      route: RouteNames.cvListPath,
    ),
    _HowTo(
      icon: Icons.dashboard_customize_outlined,
      title: AppStrings.howToTemplatesTitle,
      body: AppStrings.howToTemplatesBody,
      route: RouteNames.cvListPath,
    ),
    _HowTo(
      icon: Icons.auto_awesome_outlined,
      title: AppStrings.howToAiTitle,
      body: AppStrings.howToAiBody,
      route: RouteNames.aiImprovePath,
    ),
    _HowTo(
      icon: Icons.gps_fixed,
      title: AppStrings.howToTailorTitle,
      body: AppStrings.howToTailorBody,
      route: RouteNames.tailoringPath,
    ),
    _HowTo(
      icon: Icons.verified_user_outlined,
      title: AppStrings.howToAtsTitle,
      body: AppStrings.howToAtsBody,
      route: RouteNames.atsCheckerPath,
    ),
    _HowTo(
      icon: Icons.ios_share_rounded,
      title: AppStrings.howToExportTitle,
      body: AppStrings.howToExportBody,
      route: RouteNames.cvListPath,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screen,
                AppSpacing.s12,
                AppSpacing.screen,
                AppSpacing.s4,
              ),
              child: AppTopBar(
                title: AppStrings.howToTitle,
                onBack: () => Navigator.of(context).maybePop(),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screen,
                  AppSpacing.s8,
                  AppSpacing.screen,
                  AppSpacing.s22,
                ),
                children: [
                  for (final card in _cards) ...[
                    _HowToCard(card: card),
                    const SizedBox(height: AppSpacing.s10),
                  ],
                  const SizedBox(height: AppSpacing.s10),
                  const SectionLabel(AppStrings.howToMore),
                  const SizedBox(height: AppSpacing.s8),
                  SettingsGroup(
                    children: [
                      SettingsRow(
                        label: AppStrings.profileReplayIntro,
                        trailing: const Icon(
                          Icons.chevron_right_rounded,
                          color: AppColors.muted2,
                        ),
                        onTap: () => context.push(RouteNames.introReplayPath),
                      ),
                      SettingsRow(
                        label: AppStrings.howToSendFeedback,
                        trailing: const Icon(
                          Icons.chevron_right_rounded,
                          color: AppColors.muted2,
                        ),
                        onTap: () => context.push(RouteNames.feedbackPath),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HowTo {
  const _HowTo({
    required this.icon,
    required this.title,
    required this.body,
    required this.route,
  });

  final IconData icon;
  final String title;
  final String body;
  final String route;
}

class _HowToCard extends StatelessWidget {
  const _HowToCard({required this.card});

  final _HowTo card;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '${card.title}. ${card.body}',
      excludeSemantics: true,
      child: AppCard(
        onTap: () => context.push(card.route),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: const BoxDecoration(
                color: AppColors.primarySoft,
                borderRadius: AppRadii.iconTileRadius,
              ),
              child: Icon(card.icon, color: AppColors.primary, size: 22),
            ),
            const SizedBox(width: AppSpacing.s14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(card.title, style: AppTextStyles.itemTitle),
                  const SizedBox(height: AppSpacing.s4),
                  Text(card.body, style: AppTextStyles.bodySm),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
