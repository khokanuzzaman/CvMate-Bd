import 'dart:async';

import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/core/theme/app_colors.dart';
import 'package:careermatebd/core/theme/app_radii.dart';
import 'package:careermatebd/core/theme/app_spacing.dart';
import 'package:careermatebd/core/theme/app_text_styles.dart';
import 'package:careermatebd/core/widgets/app_buttons.dart';
import 'package:careermatebd/features/settings/presentation/controllers/settings_overview_controller.dart';
import 'package:careermatebd/shared/services/whats_new/whats_new_prompter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Sits on Home and shows "You asked, we built" once after an update
/// ([WhatsNewPrompter]). Takes no space.
class WhatsNewPrompt extends ConsumerStatefulWidget {
  const WhatsNewPrompt({super.key});

  @override
  ConsumerState<WhatsNewPrompt> createState() => _WhatsNewPromptState();
}

class _WhatsNewPromptState extends ConsumerState<WhatsNewPrompt> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => unawaited(_maybeShow()),
    );
  }

  Future<void> _maybeShow() async {
    final String version;
    try {
      version = (await ref.read(packageInfoLoaderProvider)()).version;
    } catch (_) {
      return;
    }
    if (!mounted) {
      return;
    }
    final notes = await ref.read(whatsNewPrompterProvider).due(version);
    if (notes == null || !mounted) {
      return;
    }
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      showDragHandle: true,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadii.card),
        ),
      ),
      builder: (context) => WhatsNewSheet(bullets: notes.bullets),
    );
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

/// "You asked, we built" and the version's 2-4 bullets.
class WhatsNewSheet extends StatelessWidget {
  const WhatsNewSheet({super.key, required this.bullets});

  final List<String> bullets;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screen,
          0,
          AppSpacing.screen,
          AppSpacing.s16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(AppStrings.whatsNewTitle, style: AppTextStyles.title),
            ),
            const SizedBox(height: AppSpacing.s12),
            for (final bullet in bullets)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.s8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 2),
                      child: Icon(
                        Icons.check_circle_rounded,
                        size: 18,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s8),
                    Expanded(child: Text(bullet, style: AppTextStyles.body)),
                  ],
                ),
              ),
            const SizedBox(height: AppSpacing.s8),
            PrimaryButton(
              label: AppStrings.whatsNewDone,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}
