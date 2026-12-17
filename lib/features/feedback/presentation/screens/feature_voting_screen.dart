import 'dart:async';

import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/app/router/route_names.dart';
import 'package:careermatebd/core/theme/app_colors.dart';
import 'package:careermatebd/core/theme/app_radii.dart';
import 'package:careermatebd/core/theme/app_spacing.dart';
import 'package:careermatebd/core/theme/app_text_styles.dart';
import 'package:careermatebd/core/widgets/app_buttons.dart';
import 'package:careermatebd/core/widgets/app_top_bar.dart';
import 'package:careermatebd/core/widgets/custom_empty_state.dart';
import 'package:careermatebd/core/widgets/custom_error_view.dart';
import 'package:careermatebd/core/widgets/custom_loading_view.dart';
import 'package:careermatebd/features/feedback/domain/feature_item.dart';
import 'package:careermatebd/features/feedback/presentation/controllers/feature_voting_controller.dart';
import 'package:careermatebd/shared/services/analytics/analytics_events.dart';
import 'package:careermatebd/shared/services/analytics/analytics_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Profile > Help & feedback > Vote on features: the listed features with
/// their status and votes. Signed-in users vote and take votes back; guests
/// see the list and a sign-in prompt.
class FeatureVotingScreen extends ConsumerStatefulWidget {
  const FeatureVotingScreen({super.key});

  @override
  ConsumerState<FeatureVotingScreen> createState() =>
      _FeatureVotingScreenState();
}

class _FeatureVotingScreenState extends ConsumerState<FeatureVotingScreen> {
  @override
  void initState() {
    super.initState();
    unawaited(
      ref
          .read(analyticsServiceProvider)
          .log(AnalyticsEvent.feedbackOpen(FeedbackEntry.voting)),
    );
  }

  Future<void> _toggle(FeatureItem feature) async {
    final ok = await ref
        .read(featureVotingControllerProvider.notifier)
        .toggle(feature);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text(AppStrings.votingFailed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final features = ref.watch(featureVotingControllerProvider);
    final needsSignIn = ref.watch(votingNeedsSignInProvider);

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
                title: AppStrings.helpVoteFeatures,
                onBack: () => Navigator.of(context).maybePop(),
              ),
            ),
            Expanded(
              child: switch (features) {
                AsyncData(:final value) when value.isEmpty => CustomEmptyState(
                  icon: Icons.how_to_vote_outlined,
                  title: AppStrings.votingEmptyTitle,
                  message: AppStrings.votingEmptyBody,
                  actionLabel: AppStrings.helpRequestFeature,
                  onAction: () => context.push(RouteNames.requestFeaturePath),
                ),
                AsyncData(:final value) => _List(
                  features: value,
                  needsSignIn: needsSignIn,
                  onToggle: _toggle,
                ),
                AsyncError() => CustomErrorView(
                  message: AppStrings.votingLoadFailed,
                  onRetry: () => ref
                      .read(featureVotingControllerProvider.notifier)
                      .reload(),
                ),
                _ => const CustomLoadingView(),
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _List extends StatelessWidget {
  const _List({
    required this.features,
    required this.needsSignIn,
    required this.onToggle,
  });

  final List<FeatureItem> features;
  final bool needsSignIn;
  final ValueChanged<FeatureItem> onToggle;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screen,
        AppSpacing.s8,
        AppSpacing.screen,
        AppSpacing.s22,
      ),
      children: [
        Text(
          AppStrings.votingIntro,
          style: AppTextStyles.bodySm.copyWith(color: AppColors.muted),
        ),
        const SizedBox(height: AppSpacing.s14),
        if (needsSignIn) ...[
          const _SignInPrompt(),
          const SizedBox(height: AppSpacing.s14),
        ],
        for (final feature in features) ...[
          _FeatureCard(
            feature: feature,
            onToggle: needsSignIn || !feature.canVote
                ? null
                : () => onToggle(feature),
          ),
          const SizedBox(height: AppSpacing.s10),
        ],
      ],
    );
  }
}

class _SignInPrompt extends StatelessWidget {
  const _SignInPrompt();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s16),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(AppRadii.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            AppStrings.votingSignInTitle,
            style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: AppSpacing.s4),
          Text(AppStrings.votingSignInBody, style: AppTextStyles.bodySm),
          const SizedBox(height: AppSpacing.s12),
          PrimaryButton(
            label: AppStrings.votingSignIn,
            onPressed: () => context.push(RouteNames.loginPath),
          ),
        ],
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  const _FeatureCard({required this.feature, required this.onToggle});

  final FeatureItem feature;
  final VoidCallback? onToggle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _StatusPill(status: feature.status),
                const SizedBox(height: AppSpacing.s8),
                Text(
                  feature.title,
                  style: AppTextStyles.body.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (feature.description.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.s4),
                  Text(
                    feature.description,
                    style: AppTextStyles.bodySm.copyWith(
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.s12),
          _VoteButton(feature: feature, onPressed: onToggle),
        ],
      ),
    );
  }
}

class _VoteButton extends StatelessWidget {
  const _VoteButton({required this.feature, required this.onPressed});

  final FeatureItem feature;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final voted = feature.myVote;
    final foreground = voted ? AppColors.onPrimary : AppColors.primary;
    return Semantics(
      button: true,
      toggled: voted,
      label:
          '${voted ? AppStrings.votingVoted : AppStrings.votingVote}, '
          '${AppStrings.votingVotes(feature.votes)}',
      excludeSemantics: true,
      child: SizedBox(
        width: 76,
        child: OutlinedButton(
          onPressed: onPressed,
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.s8),
            backgroundColor: voted ? AppColors.primary : null,
            side: BorderSide(
              color: onPressed == null && !voted
                  ? AppColors.lineStrong
                  : AppColors.primary,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                voted ? Icons.thumb_up_rounded : Icons.thumb_up_outlined,
                size: 18,
                color: onPressed == null && !voted
                    ? AppColors.muted
                    : foreground,
              ),
              const SizedBox(height: 2),
              Text(
                '${feature.votes}',
                style: AppTextStyles.body.copyWith(
                  fontWeight: FontWeight.w700,
                  color: onPressed == null && !voted
                      ? AppColors.muted
                      : foreground,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.status});

  final FeatureStatus status;

  @override
  Widget build(BuildContext context) {
    final (label, background, foreground) = switch (status) {
      FeatureStatus.planned => (
        AppStrings.votingStatusPlanned,
        AppColors.surfaceAlt,
        AppColors.muted,
      ),
      FeatureStatus.inProgress => (
        AppStrings.votingStatusInProgress,
        AppColors.primarySoft,
        AppColors.primary,
      ),
      FeatureStatus.shipped => (
        AppStrings.votingStatusShipped,
        AppColors.successSoft,
        AppColors.successText,
      ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s10,
        vertical: AppSpacing.s4,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: AppTextStyles.bodySm.copyWith(
          color: foreground,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
