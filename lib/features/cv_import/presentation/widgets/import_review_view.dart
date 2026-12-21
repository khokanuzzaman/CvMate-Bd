import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/core/theme/app_colors.dart';
import 'package:careermatebd/core/theme/app_radii.dart';
import 'package:careermatebd/core/theme/app_spacing.dart';
import 'package:careermatebd/core/theme/app_text_styles.dart';
import 'package:careermatebd/core/widgets/app_card.dart';
import 'package:careermatebd/core/widgets/app_text_field.dart';
import 'package:careermatebd/core/widgets/section_label.dart';
import 'package:careermatebd/features/cv_import/domain/cv_import_fields.dart';
import 'package:careermatebd/features/cv_import/presentation/controllers/cv_import_controller.dart';
import 'package:careermatebd/features/cv_import/presentation/controllers/cv_import_state.dart';
import 'package:careermatebd/features/cv_import/presentation/utils/import_review_layout.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// "Check your CV": every imported section, editable. Fields the AI was
/// unsure of are amber with "Please check this" until edited.
class ImportReviewView extends ConsumerWidget {
  const ImportReviewView({super.key, required this.state});

  final CvImportState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final draft = state.draft;
    if (draft == null) {
      return const SizedBox.shrink();
    }
    final controller = ref.read(cvImportControllerProvider.notifier);
    final sections = ImportReviewLayout.sections(draft);

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screen,
        AppSpacing.s16,
        AppSpacing.screen,
        AppSpacing.s22,
      ),
      children: [
        _ReviewIntro(state: state),
        for (final section in sections) ...[
          const SizedBox(height: AppSpacing.s20),
          SectionLabel(section.title),
          const SizedBox(height: AppSpacing.s10),
          if (section.fields.isNotEmpty)
            _FieldsCard(
              fields: section.fields,
              flags: state.flags,
              onChanged: controller.editField,
            ),
          if (section.list case final list?)
            if (section.items.isEmpty)
              Text(
                AppStrings.importCvEmptySection,
                style: AppTextStyles.bodySm.copyWith(color: AppColors.muted),
              )
            else
              for (final item in section.items) ...[
                _FieldsCard(
                  // Keyed by the item, so removing one keeps the others.
                  key: ValueKey(item.fields.first.key.split('.').first),
                  title: item.title,
                  fields: item.fields,
                  flags: state.flags,
                  onChanged: controller.editField,
                  onRemove: () => controller.removeItem(list, item.index),
                ),
                const SizedBox(height: AppSpacing.s10),
              ],
        ],
      ],
    );
  }
}

class _ReviewIntro extends StatelessWidget {
  const _ReviewIntro({required this.state});

  final CvImportState state;

  @override
  Widget build(BuildContext context) {
    final flagged = state.flags.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          AppStrings.importCvReviewIntro,
          style: AppTextStyles.body.copyWith(color: AppColors.muted),
        ),
        for (final note in [
          if (flagged > 0) AppStrings.importCvReviewFlags(flagged),
          if (state.truncated) AppStrings.importCvReviewTruncated,
          ?state.errorMessage,
        ]) ...[const SizedBox(height: AppSpacing.s10), _Note(text: note)],
      ],
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s12),
      decoration: const BoxDecoration(
        color: AppColors.accentSoft,
        borderRadius: AppRadii.inputRadius,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.error_outline_rounded,
            size: 20,
            color: AppColors.accentInk,
          ),
          const SizedBox(width: AppSpacing.s10),
          Expanded(
            child: Text(
              text,
              style: AppTextStyles.bodySm.copyWith(color: AppColors.onAccent),
            ),
          ),
        ],
      ),
    );
  }
}

class _FieldsCard extends StatelessWidget {
  const _FieldsCard({
    super.key,
    required this.fields,
    required this.flags,
    required this.onChanged,
    this.title,
    this.onRemove,
  });

  final List<ImportField> fields;
  final Set<String> flags;
  final void Function(String path, String value) onChanged;
  final String? title;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title case final text?)
            Row(
              children: [
                Expanded(child: Text(text, style: AppTextStyles.itemTitle)),
                if (onRemove != null)
                  TextButton.icon(
                    onPressed: onRemove,
                    icon: const Icon(Icons.delete_outline_rounded, size: 18),
                    label: const Text(AppStrings.importCvRemove),
                  ),
              ],
            ),
          for (final field in fields) ...[
            const SizedBox(height: AppSpacing.s10),
            ImportFieldInput(
              key: ValueKey(field.key),
              field: field,
              flagged: CvImportFields.isFlagged(flags, field.path),
              onChanged: (value) => onChanged(field.path, value),
            ),
          ],
        ],
      ),
    );
  }
}

/// One review field; amber with "Please check this" while [flagged].
class ImportFieldInput extends StatelessWidget {
  const ImportFieldInput({
    super.key,
    required this.field,
    required this.flagged,
    required this.onChanged,
  });

  final ImportField field;
  final bool flagged;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final trailing = flagged ? const _CheckThis() : null;
    final fill = flagged ? AppColors.accentSoft : null;
    if (field.multiline) {
      return AppTextArea(
        label: field.label,
        labelTrailing: trailing,
        initialValue: field.value,
        hintText: field.hint,
        onChanged: onChanged,
        minLines: 2,
        maxLines: 12,
        fillColor: fill,
      );
    }
    return AppTextField(
      label: field.label,
      labelTrailing: trailing,
      initialValue: field.value,
      hintText: field.hint,
      onChanged: onChanged,
      fillColor: fill,
    );
  }
}

class _CheckThis extends StatelessWidget {
  const _CheckThis();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(
          Icons.error_outline_rounded,
          size: 16,
          color: AppColors.accentInk,
        ),
        const SizedBox(width: AppSpacing.s4),
        Text(
          AppStrings.importCvCheckThis,
          style: AppTextStyles.caption.copyWith(
            color: AppColors.accentInk,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
