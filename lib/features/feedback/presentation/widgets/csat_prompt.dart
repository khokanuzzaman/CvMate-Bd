import 'dart:async';

import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/app/router/app_route_observer.dart';
import 'package:careermatebd/app/router/route_names.dart';
import 'package:careermatebd/core/theme/app_colors.dart';
import 'package:careermatebd/core/theme/app_radii.dart';
import 'package:careermatebd/core/theme/app_spacing.dart';
import 'package:careermatebd/core/theme/app_text_styles.dart';
import 'package:careermatebd/core/widgets/app_buttons.dart';
import 'package:careermatebd/features/feedback/presentation/feedback_prefill.dart';
import 'package:careermatebd/features/feedback/presentation/widgets/csat_score_selector.dart';
import 'package:careermatebd/shared/services/review/csat_prompter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Sits on Home and asks "How satisfied are you with CvMate?" when the
/// [CsatPrompter] says so: when Home shows, or the user comes back to it
/// after an export. A score of 1-3 opens Share feedback with that score;
/// 4-5 says thank you. Takes no space.
class CsatPrompt extends ConsumerStatefulWidget {
  const CsatPrompt({super.key});

  @override
  ConsumerState<CsatPrompt> createState() => _CsatPromptState();
}

class _CsatPromptState extends ConsumerState<CsatPrompt> with RouteAware {
  RouteObserver<ModalRoute<void>>? _observer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (_observer == null && route != null) {
      final observer = ref.read(appRouteObserverProvider);
      observer.subscribe(this, route);
      _observer = observer;
    }
  }

  @override
  void dispose() {
    _observer?.unsubscribe(this);
    super.dispose();
  }

  @override
  void didPush() => _askLater();

  @override
  void didPopNext() => _askLater();

  void _askLater() {
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_maybeAsk()));
  }

  Future<void> _maybeAsk() async {
    final csat = ref.read(csatPrompterProvider);
    if (!mounted || !await csat.claimTurn() || !mounted) {
      return;
    }
    final lowScore = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: AppColors.surface,
      showDragHandle: true,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadii.card),
        ),
      ),
      builder: (context) => CsatSheet(onScore: csat.submit),
    );
    if (lowScore != null && mounted) {
      unawaited(
        context.push(
          RouteNames.shareFeedbackPath,
          extra: FeedbackPrefill.lowScore(lowScore),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

/// The one question. [onScore] logs the score and says whether it is low;
/// a low score closes the sheet with it, a high one shows a thank-you.
class CsatSheet extends StatefulWidget {
  const CsatSheet({super.key, required this.onScore});

  final bool Function(int score) onScore;

  @override
  State<CsatSheet> createState() => _CsatSheetState();
}

class _CsatSheetState extends State<CsatSheet> {
  bool _thanked = false;

  void _select(int score) {
    if (widget.onScore(score)) {
      Navigator.of(context).pop(score);
    } else {
      setState(() => _thanked = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screen,
          0,
          AppSpacing.screen,
          AppSpacing.s20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: _thanked
              ? [
                  const Icon(
                    Icons.favorite_rounded,
                    size: 40,
                    color: AppColors.primary,
                  ),
                  const SizedBox(height: AppSpacing.s12),
                  Text(
                    AppStrings.csatThanksTitle,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.h2,
                  ),
                  const SizedBox(height: AppSpacing.s6),
                  Text(
                    AppStrings.csatThanksBody,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodySm.copyWith(
                      color: AppColors.muted,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s20),
                  PrimaryButton(
                    label: AppStrings.feedbackDone,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ]
              : [
                  Text(AppStrings.csatQuestion, style: AppTextStyles.h2),
                  const SizedBox(height: AppSpacing.s16),
                  CsatScoreSelector(score: null, onSelected: _select),
                  const SizedBox(height: AppSpacing.s12),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text(AppStrings.csatNotNow),
                  ),
                ],
        ),
      ),
    );
  }
}
