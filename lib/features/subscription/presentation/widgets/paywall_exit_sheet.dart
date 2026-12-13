import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/core/theme/app_colors.dart';
import 'package:careermatebd/core/theme/app_radii.dart';
import 'package:careermatebd/core/theme/app_spacing.dart';
import 'package:careermatebd/core/theme/app_text_styles.dart';
import 'package:careermatebd/core/widgets/app_buttons.dart';
import 'package:careermatebd/shared/services/analytics/analytics_params.dart';
import 'package:material_ui/material_ui.dart';

/// The user's answer: one reason and an optional note.
typedef PaywallExitAnswer = ({PaywallExitReason reason, String note});

/// "Before you go: what held you back?" One tap on a reason answers;
/// dismissing it (swipe, Skip) answers nothing.
Future<PaywallExitAnswer?> showPaywallExitSheet(BuildContext context) {
  return showModalBottomSheet<PaywallExitAnswer>(
    context: context,
    backgroundColor: AppColors.surface,
    showDragHandle: true,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.card)),
    ),
    builder: (context) => const PaywallExitSheet(),
  );
}

class PaywallExitSheet extends StatefulWidget {
  const PaywallExitSheet({super.key});

  static String label(PaywallExitReason reason) => switch (reason) {
    PaywallExitReason.tooExpensive => AppStrings.paywallExitTooExpensive,
    PaywallExitReason.justLooking => AppStrings.paywallExitJustLooking,
    PaywallExitReason.needLater => AppStrings.paywallExitNeedLater,
    PaywallExitReason.missingFeature => AppStrings.paywallExitMissingFeature,
  };

  /// Longest note; feedback takes 2000, a short note is enough here.
  static const int noteMaxLength = 500;

  @override
  State<PaywallExitSheet> createState() => _PaywallExitSheetState();
}

class _PaywallExitSheetState extends State<PaywallExitSheet> {
  final TextEditingController _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.screen,
          0,
          AppSpacing.screen,
          AppSpacing.s16 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(AppStrings.paywallExitTitle, style: AppTextStyles.title),
            const SizedBox(height: AppSpacing.s4),
            Text(AppStrings.paywallExitBody, style: AppTextStyles.bodySm),
            const SizedBox(height: AppSpacing.s16),
            TextField(
              controller: _note,
              minLines: 1,
              maxLines: 3,
              maxLength: PaywallExitSheet.noteMaxLength,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: AppStrings.paywallExitNoteLabel,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: AppSpacing.s8),
            for (final reason in PaywallExitReason.values) ...[
              SecondaryButton(
                label: PaywallExitSheet.label(reason),
                onPressed: () => Navigator.of(
                  context,
                ).pop<PaywallExitAnswer>((reason: reason, note: _note.text)),
              ),
              const SizedBox(height: AppSpacing.s8),
            ],
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(AppStrings.paywallExitSkip),
            ),
          ],
        ),
      ),
    );
  }
}
