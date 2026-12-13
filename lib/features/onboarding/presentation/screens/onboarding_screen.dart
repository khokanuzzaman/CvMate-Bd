import 'dart:async';

import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/app/router/route_names.dart';
import 'package:careermatebd/core/theme/app_colors.dart';
import 'package:careermatebd/core/widgets/app_buttons.dart';
import 'package:careermatebd/core/widgets/pager_dots.dart';
import 'package:careermatebd/core/theme/app_spacing.dart';
import 'package:careermatebd/features/onboarding/presentation/widgets/onboarding_ai_illustration.dart';
import 'package:careermatebd/features/onboarding/presentation/widgets/onboarding_card_page.dart';
import 'package:careermatebd/features/onboarding/presentation/widgets/onboarding_cv_illustration.dart';
import 'package:careermatebd/features/onboarding/presentation/widgets/onboarding_export_illustration.dart';
import 'package:careermatebd/features/onboarding/presentation/widgets/onboarding_scaffold.dart';
import 'package:careermatebd/shared/services/analytics/analytics_events.dart';
import 'package:careermatebd/shared/services/analytics/analytics_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// First-run welcome: three short value cards (build, AI tailoring, export)
/// with Skip, Continue and page dots. Continue on the last card, or Skip at
/// any time, goes on to Personalize. With [replay] (Profile > Replay intro)
/// the cards are shown again and the screen closes at the end.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key, this.replay = false});

  final bool replay;

  static const int cardCount = 3;

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pages = PageController();
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _logView(0);
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  bool get _isLast => _index == OnboardingScreen.cardCount - 1;

  void _logView(int index) {
    if (widget.replay) {
      return;
    }
    unawaited(
      ref
          .read(analyticsServiceProvider)
          .log(AnalyticsEvent.onboardingView(index + 1)),
    );
  }

  void _onPageChanged(int index) {
    setState(() => _index = index);
    _logView(index);
  }

  void _continue() {
    if (_isLast) {
      _finish();
      return;
    }
    unawaited(
      _pages.nextPage(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      ),
    );
  }

  void _skip() {
    if (!widget.replay) {
      unawaited(
        ref
            .read(analyticsServiceProvider)
            .log(AnalyticsEvent.onboardingSkip(_index + 1)),
      );
    }
    _finish();
  }

  void _finish() {
    if (widget.replay) {
      Navigator.of(context).maybePop();
      return;
    }
    context.push(RouteNames.onboardingPersonalizePath);
  }

  @override
  Widget build(BuildContext context) {
    return OnboardingScaffold(
      onSkip: _skip,
      body: PageView(
        controller: _pages,
        onPageChanged: _onPageChanged,
        children: [
          OnboardingCardPage(
            visual: (height) => OnboardingCvIllustration(height: height),
            title: AppStrings.onboardingBuildTitle,
            body: AppStrings.onboardingBuildBody,
          ),
          OnboardingCardPage(
            visual: (height) => OnboardingAiIllustration(height: height),
            title: AppStrings.onboardingAiTitle,
            body: AppStrings.onboardingAiBody,
          ),
          OnboardingCardPage(
            visual: (height) => OnboardingExportIllustration(height: height),
            title: AppStrings.onboardingExportTitle,
            body: AppStrings.onboardingExportBody,
          ),
        ],
      ),
      footer: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            label: AppStrings.onboardingCardOf(
              _index + 1,
              OnboardingScreen.cardCount,
            ),
            child: Center(
              child: PagerDots(
                count: OnboardingScreen.cardCount,
                index: _index,
                activeColor: AppColors.primary,
                inactiveColor: AppColors.lineStrong,
                activeWidth: 22,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.s16),
          PrimaryButton(
            label: widget.replay && _isLast
                ? AppStrings.onboardingDone
                : AppStrings.onboardingContinue,
            trailingIcon: Icons.arrow_forward_rounded,
            onPressed: _continue,
          ),
        ],
      ),
    );
  }
}
