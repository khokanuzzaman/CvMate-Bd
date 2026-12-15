import 'dart:async';

import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/app/router/route_names.dart';
import 'package:careermatebd/core/theme/app_colors.dart';
import 'package:careermatebd/core/theme/app_spacing.dart';
import 'package:careermatebd/core/theme/app_text_styles.dart';
import 'package:careermatebd/core/widgets/app_top_bar.dart';
import 'package:careermatebd/features/profile/presentation/widgets/settings_group.dart';
import 'package:careermatebd/shared/services/analytics/analytics_events.dart';
import 'package:careermatebd/shared/services/analytics/analytics_service.dart';
import 'package:careermatebd/shared/services/review/review_prompter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Profile > Help & feedback: Report a bug, Request a feature, Share
/// feedback, Vote on features, Rate CvMate and How to use CvMate.
class HelpFeedbackScreen extends ConsumerStatefulWidget {
  const HelpFeedbackScreen({super.key});

  @override
  ConsumerState<HelpFeedbackScreen> createState() => _HelpFeedbackScreenState();
}

class _HelpFeedbackScreenState extends ConsumerState<HelpFeedbackScreen> {
  @override
  void initState() {
    super.initState();
    unawaited(
      ref
          .read(analyticsServiceProvider)
          .log(AnalyticsEvent.feedbackOpen(FeedbackEntry.hub)),
    );
  }

  /// The store page (the user's own tap, so no rating rules apply).
  Future<void> _rate() async {
    try {
      await ref.read(reviewPrompterProvider).openStoreListing();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(content: Text(AppStrings.rateCvMateFailed)),
          );
      }
    }
  }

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
                title: AppStrings.helpFeedbackTitle,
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
                  Text(
                    AppStrings.helpFeedbackIntro,
                    style: AppTextStyles.bodySm.copyWith(
                      color: AppColors.muted,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s14),
                  SettingsGroup(
                    children: [
                      SettingsRow(
                        leading: Icons.bug_report_outlined,
                        label: AppStrings.helpReportBug,
                        subtitle: AppStrings.helpReportBugNote,
                        trailing: SettingsRow.chevron,
                        onTap: () => context.push(RouteNames.reportBugPath),
                      ),
                      SettingsRow(
                        leading: Icons.lightbulb_outline_rounded,
                        label: AppStrings.helpRequestFeature,
                        subtitle: AppStrings.helpRequestFeatureNote,
                        trailing: SettingsRow.chevron,
                        onTap: () =>
                            context.push(RouteNames.requestFeaturePath),
                      ),
                      SettingsRow(
                        leading: Icons.sentiment_satisfied_alt_outlined,
                        label: AppStrings.helpShareFeedback,
                        subtitle: AppStrings.helpShareFeedbackNote,
                        trailing: SettingsRow.chevron,
                        onTap: () => context.push(RouteNames.shareFeedbackPath),
                      ),
                      SettingsRow(
                        leading: Icons.how_to_vote_outlined,
                        label: AppStrings.helpVoteFeatures,
                        subtitle: AppStrings.helpVoteFeaturesNote,
                        trailing: SettingsRow.chevron,
                        onTap: () => context.push(RouteNames.voteFeaturesPath),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.s14),
                  SettingsGroup(
                    children: [
                      SettingsRow(
                        leading: Icons.star_outline_rounded,
                        label: AppStrings.rateCvMate,
                        subtitle: AppStrings.helpRateNote,
                        trailing: SettingsRow.external,
                        onTap: _rate,
                      ),
                      SettingsRow(
                        leading: Icons.menu_book_outlined,
                        label: AppStrings.howToTitle,
                        subtitle: AppStrings.helpHowToNote,
                        trailing: SettingsRow.chevron,
                        onTap: () => context.push(RouteNames.howToUsePath),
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
