import 'package:careermatebd/app/router/route_names.dart';
import 'package:careermatebd/shared/services/analytics/analytics_params.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Opens "Message the developer" (the feedback form), tagged with [entry]
/// for `feedback_open`.
void openFeedback(BuildContext context, FeedbackEntry entry) {
  context.push(RouteNames.feedbackPath, extra: entry);
}
