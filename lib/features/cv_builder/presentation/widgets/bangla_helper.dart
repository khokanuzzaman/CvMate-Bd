import 'package:careermatebd/core/theme/app_colors.dart';
import 'package:careermatebd/core/theme/app_spacing.dart';
import 'package:careermatebd/core/theme/app_text_styles.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/cv_style.dart';
import 'package:careermatebd/features/cv_builder/presentation/controllers/cv_builder_controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A one-line Bangla hint under a harder builder field. It shows only when
/// this CV's market is Bangladesh (the "Bangladesh / South Asia" style).
class BanglaHelper extends ConsumerWidget {
  const BanglaHelper(this.text, {super.key});

  /// The Bangla text, from `AppStrings.banglaHelper*`.
  final String text;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final style = ref.watch(
      cvBuilderControllerProvider.select((state) => state.draft.style),
    );
    if (style != CvStyle.southAsia) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.s4),
      child: Text(
        text,
        style: AppTextStyles.bodySm.copyWith(color: AppColors.muted),
      ),
    );
  }
}
