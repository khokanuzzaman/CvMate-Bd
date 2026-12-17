import 'dart:async';

import 'package:careermatebd/shared/services/review/prompt_session.dart';
import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/app/router/route_names.dart';
import 'package:careermatebd/core/theme/app_colors.dart';
import 'package:careermatebd/core/theme/app_spacing.dart';
import 'package:careermatebd/core/widgets/app_buttons.dart';
import 'package:careermatebd/features/subscription/presentation/controllers/paywall_controller.dart';
import 'package:careermatebd/features/subscription/presentation/controllers/paywall_exit_survey.dart';
import 'package:careermatebd/features/subscription/presentation/widgets/paywall_benefits.dart';
import 'package:careermatebd/features/subscription/presentation/widgets/paywall_exit_sheet.dart';
import 'package:careermatebd/features/subscription/presentation/widgets/paywall_header.dart';
import 'package:careermatebd/features/subscription/presentation/widgets/paywall_legal.dart';
import 'package:careermatebd/features/subscription/presentation/widgets/paywall_plans.dart';
import 'package:careermatebd/shared/services/analytics/analytics_events.dart';
import 'package:careermatebd/shared/services/analytics/analytics_service.dart';
import 'package:careermatebd/shared/services/review/review_prompter.dart';
import 'package:careermatebd/shared/services/billing/billing_models.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// The paywall: Pro monthly / yearly and the one-CV unlock, with prices from
/// the store (RevenueCat offering), the free trial when this user is
/// eligible, Restore, Terms / Privacy links and the auto-renew terms of the
/// selected plan. Nothing is pre-selected; no countdowns or fake urgency.
///
/// After a purchase it waits for the AI server to report the new plan (the
/// only source of truth for Pro) and then closes with `true`, so an export
/// that opened it can continue.
class PaywallScreen extends ConsumerStatefulWidget {
  const PaywallScreen({super.key, this.source});

  /// Where the user hit the paywall from (for analytics only).
  final String? source;

  @override
  ConsumerState<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends ConsumerState<PaywallScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref
          .read(analyticsServiceProvider)
          .log(AnalyticsEvent.paywallView(PaywallSource.parse(widget.source)));
      // No rating request right after the paywall.
      ref.read(reviewPrompterProvider).recordSetback();
    });
  }

  Future<void> _closeWithoutPurchase() async {
    final survey = ref.read(paywallExitSurveyProvider);
    if (await survey.claimTurn() && mounted) {
      ref.read(promptSessionProvider).recordShown(PromptKind.paywallExit);
      final answer = await showPaywallExitSheet(context);
      if (answer != null) {
        unawaited(
          survey.submit(
            reason: answer.reason,
            source: PaywallSource.parse(widget.source),
            note: answer.note,
          ),
        );
      }
    }
    if (mounted) {
      _close();
    }
  }

  void _close({bool purchased = false}) {
    if (context.canPop()) {
      context.pop(purchased);
    } else {
      context.go(RouteNames.homePath);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(paywallControllerProvider, (previous, next) {
      if (next.phase == PaywallPhase.done &&
          previous?.phase != PaywallPhase.done) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(next.notice ?? AppStrings.paywallPurchaseDone),
            ),
          );
        _close(purchased: true);
      }
    });
    final state = ref.watch(paywallControllerProvider);
    final controller = ref.read(paywallControllerProvider.notifier);
    final canSell = state.offering.hasValue && !state.isBusy;
    // On short screens (iPhone SE) the header and cards tighten up so the
    // prices are visible without scrolling; only the button stays pinned.
    final compact = MediaQuery.sizeOf(context).height < _compactHeight;
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              // The close button floats over the top corner, beside the
              // drawing, so it costs no row of its own.
              child: Stack(
                children: [
                  Positioned.fill(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(
                        AppSpacing.screen,
                        // With no drawing (short screens) the title starts
                        // below the button.
                        compact
                            ? AppSpacing.s4 + AppSpacing.minTouchTarget
                            : AppSpacing.s12,
                        AppSpacing.screen,
                        AppSpacing.s16,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          PaywallHeader(
                            compact: compact,
                            source: PaywallSource.parse(widget.source),
                          ),
                          PaywallBenefits(compact: compact),
                          PaywallPlans(
                            offering: state.offering,
                            selected: state.selected,
                            onSelect: canSell ? controller.select : null,
                            onRetry: controller.load,
                            compact: compact,
                          ),
                          PaywallLegal(
                            selected: state.selectedPackage,
                            notice: state.notice,
                            noticeIsError: state.noticeIsError,
                            onRestore: canSell ? controller.restore : null,
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    top: AppSpacing.s4,
                    right: AppSpacing.screen,
                    child: _CloseButton(
                      onTap: state.isBusy ? null : _closeWithoutPurchase,
                    ),
                  ),
                ],
              ),
            ),
            _CtaBar(state: state, onBuy: controller.buy),
          ],
        ),
      ),
    );
  }

  /// Screens shorter than this (logical px) get the compact layout.
  static const double _compactHeight = 700;
}

class _CloseButton extends StatelessWidget {
  const _CloseButton({required this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: AppStrings.paywallClose,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: AppSpacing.minTouchTarget,
          height: AppSpacing.minTouchTarget,
          child: Center(
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.surface,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.line),
              ),
              child: const ExcludeSemantics(
                child: Icon(Icons.close_rounded, color: AppColors.muted),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The only pinned element: the call to action for the selected option.
class _CtaBar extends ConsumerWidget {
  const _CtaBar({required this.state, required this.onBuy});

  final PaywallState state;
  final VoidCallback onBuy;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final signedIn = ref.watch(purchaserUidProvider) != null;
    final package = state.selectedPackage;
    final (label, onPressed) = switch (state.phase) {
      PaywallPhase.purchasing ||
      PaywallPhase.restoring => (AppStrings.paywallCtaProcessing, null),
      PaywallPhase.activating => (AppStrings.paywallCtaActivating, null),
      _ when !state.offering.hasValue => (AppStrings.paywallChoosePlan, null),
      _ when !signedIn => (
        AppStrings.paywallCtaSignIn,
        () => context.push(RouteNames.loginPath),
      ),
      _ when package == null => (AppStrings.paywallChoosePlan, null),
      _ => (_buyLabel(package), onBuy),
    };
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screen,
        AppSpacing.s8,
        AppSpacing.screen,
        AppSpacing.s12,
      ),
      child: PrimaryButton(label: label, onPressed: onPressed),
    );
  }

  static String _buyLabel(BillingPackage package) {
    if (!package.isSubscription) {
      return AppStrings.paywallCtaBuy(package.priceLabel);
    }
    return package.freeTrial != null
        ? AppStrings.paywallCtaTrial
        : AppStrings.paywallCtaSubscribe;
  }
}
