import 'dart:async';

import 'package:careermatebd/features/guidance/domain/builder_tips.dart';
import 'package:careermatebd/shared/services/analytics/analytics_events.dart';
import 'package:careermatebd/shared/services/analytics/analytics_service.dart';
import 'package:careermatebd/shared/services/guidance/guidance_controller.dart';
import 'package:careermatebd/shared/services/review/prompt_session.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final builderTipsControllerProvider = Provider<BuilderTipsController>((ref) {
  return BuilderTipsController(ref);
});

/// What happens to a builder coach mark: shown (`tip_shown`, once per app
/// session), dismissed with "Got it" (`tip_dismissed`), or left behind when
/// the user moves on (seen, no event). Dismissed and seen tips never return.
class BuilderTipsController {
  BuilderTipsController(this._ref);

  final Ref _ref;
  final Set<BuilderTip> _loggedShown = {};

  void shown(BuilderTip tip) {
    _ref.read(promptSessionProvider).recordShown(PromptKind.coachMark);
    if (_loggedShown.add(tip)) {
      unawaited(
        _ref.read(analyticsServiceProvider).log(AnalyticsEvent.tipShown(tip)),
      );
    }
  }

  void dismissed(BuilderTip tip) {
    if (_ref.read(guidanceControllerProvider.notifier).markOnce(tip.flag)) {
      unawaited(
        _ref
            .read(analyticsServiceProvider)
            .log(AnalyticsEvent.tipDismissed(tip)),
      );
    }
  }

  void seen(BuilderTip tip) =>
      _ref.read(guidanceControllerProvider.notifier).markOnce(tip.flag);
}
