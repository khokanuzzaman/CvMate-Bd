import 'dart:typed_data';

import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/core/theme/app_colors.dart';
import 'package:careermatebd/core/theme/app_text_styles.dart';
import 'package:careermatebd/core/widgets/app_buttons.dart';
import 'package:material_ui/material_ui.dart';

/// "Add a screenshot" for a bug report, or the picked one with a remove
/// button.
class ScreenshotField extends StatelessWidget {
  const ScreenshotField({
    super.key,
    required this.bytes,
    required this.enabled,
    required this.onPick,
    required this.onRemove,
  });

  final Uint8List? bytes;
  final bool enabled;
  final VoidCallback onPick;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final image = bytes;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (image == null)
          SecondaryButton(
            label: AppStrings.screenshotAdd,
            leadingIcon: Icons.add_photo_alternate_outlined,
            onPressed: enabled ? onPick : null,
          )
        else
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.memory(
                  image,
                  height: 96,
                  width: 64,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const SizedBox(
                    height: 96,
                    width: 64,
                    child: ColoredBox(color: AppColors.surfaceAlt),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              TextButton.icon(
                onPressed: enabled ? onRemove : null,
                icon: const Icon(Icons.close_rounded),
                label: const Text(AppStrings.screenshotRemove),
              ),
            ],
          ),
        const SizedBox(height: 6),
        Text(
          AppStrings.screenshotNote,
          style: AppTextStyles.bodySm.copyWith(color: AppColors.muted),
        ),
      ],
    );
  }
}
