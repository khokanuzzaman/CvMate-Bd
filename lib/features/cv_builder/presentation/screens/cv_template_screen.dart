import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/core/theme/app_colors.dart';
import 'package:careermatebd/core/theme/app_radii.dart';
import 'package:careermatebd/core/theme/app_shadows.dart';
import 'package:careermatebd/core/theme/app_spacing.dart';
import 'package:careermatebd/core/theme/app_text_styles.dart';
import 'package:careermatebd/core/widgets/app_buttons.dart';
import 'package:careermatebd/core/widgets/app_top_bar.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/cv_template.dart';
import 'package:careermatebd/features/cv_builder/presentation/controllers/cv_builder_controller.dart';
import 'package:careermatebd/features/cv_builder/presentation/controllers/cv_preview_pages_provider.dart';
import 'package:careermatebd/features/cv_builder/presentation/widgets/template_thumbnail.dart';
import 'package:careermatebd/features/design_studio/presentation/controllers/cv_design_actions.dart';
import 'package:careermatebd/shared/services/pdf/cv_pdf_exporter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Design picker opened from the preview. The choice is applied with the
/// existing `selectTemplate` when the user confirms.
///
/// A CV that has its own design (a Design Studio layout) also shows a
/// "My design" card, selected until the user picks a standard design; using a
/// standard design instead asks first, because it removes the own design.
class CvTemplateScreen extends ConsumerStatefulWidget {
  const CvTemplateScreen({super.key});

  @override
  ConsumerState<CvTemplateScreen> createState() => _CvTemplateScreenState();
}

class _CvTemplateScreenState extends ConsumerState<CvTemplateScreen> {
  /// The standard design the user tapped, or null while none was tapped (or
  /// "My design" was tapped last).
  CvTemplate? _picked;

  Future<void> _confirm({required bool hasOwnDesign}) async {
    final picked = _picked;
    if (hasOwnDesign) {
      if (picked == null) {
        context.pop(); // "My design" stays.
        return;
      }
      final replace = await _confirmReplace(picked);
      if (replace != true || !mounted) {
        return;
      }
      final cvId = ref.read(cvBuilderControllerProvider).draft.id;
      await ref.read(cvDesignActionsProvider).remove(cvId);
    }
    final notifier = ref.read(cvBuilderControllerProvider.notifier);
    notifier.selectTemplate(
      picked ?? ref.read(cvBuilderControllerProvider).draft.template,
    );
    await notifier.flushAutosave();
    if (!mounted) {
      return;
    }
    context.pop();
  }

  Future<bool?> _confirmReplace(CvTemplate template) {
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(AppStrings.studioReplaceTitle(template.label)),
        content: const Text(AppStrings.studioReplaceBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text(AppStrings.studioKeepMyDesign),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(AppStrings.studioReplaceConfirm(template.label)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final draft = ref.watch(
      cvBuilderControllerProvider.select((state) => state.draft),
    );
    final hasOwnDesign = ref.watch(cvLayoutProvider(draft.id)).value != null;
    final mineSelected = hasOwnDesign && _picked == null;
    final selected = mineSelected ? null : _picked ?? draft.template;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screen,
                AppSpacing.s12,
                AppSpacing.screen,
                AppSpacing.s8,
              ),
              child: AppTopBar(
                title: AppStrings.templateTitle,
                onBack: () => context.pop(),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.screen),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    const gap = AppSpacing.s14;
                    final width = (constraints.maxWidth - gap) / 2;
                    return Wrap(
                      spacing: gap,
                      runSpacing: gap,
                      children: [
                        if (hasOwnDesign)
                          SizedBox(
                            width: width,
                            child: _DesignCard(
                              label: AppStrings.studioMyDesign,
                              thumbnail: const _OwnDesignThumbnail(),
                              simple: false,
                              selected: mineSelected,
                              onTap: () => setState(() => _picked = null),
                            ),
                          ),
                        for (final template in CvTemplate.values)
                          SizedBox(
                            width: width,
                            child: _DesignCard(
                              label: template.label,
                              thumbnail: TemplateThumbnail(template: template),
                              simple: true,
                              selected: template == selected,
                              onTap: () => setState(() => _picked = template),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screen,
                AppSpacing.s8,
                AppSpacing.screen,
                AppSpacing.s16,
              ),
              child: PrimaryButton(
                label: selected == null
                    ? AppStrings.studioKeepMyDesign
                    : AppStrings.templateUse(selected.label),
                trailingIcon: Icons.arrow_forward_rounded,
                onPressed: () => _confirm(hasOwnDesign: hasOwnDesign),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DesignCard extends StatelessWidget {
  const _DesignCard({
    required this.label,
    required this.thumbnail,
    required this.simple,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final Widget thumbnail;

  /// Whether to show the "Simple" badge: the six standard designs only. A
  /// user's own design may have a side column, which some employer software
  /// reads in the wrong order.
  final bool simple;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadii.cardRadius,
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.line,
            width: selected ? 2 : 1,
          ),
          boxShadow: selected ? AppShadows.soft : null,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            borderRadius: AppRadii.cardRadius,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.s12),
              child: ExcludeSemantics(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Stack(
                      children: [
                        thumbnail,
                        if (selected)
                          const Positioned(
                            top: AppSpacing.s8,
                            right: AppSpacing.s8,
                            child: _CheckBadge(),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.s12),
                    // The badge sits under the name, not beside it: next to it,
                    // "Professional" was cut off on phone widths.
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.itemTitle.copyWith(
                        color: selected ? AppColors.primary : AppColors.ink,
                      ),
                    ),
                    if (simple) ...[
                      const SizedBox(height: AppSpacing.s6),
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: _AtsBadge(),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The top of page 1 of the CV as it prints now, in the same frame as a
/// [TemplateThumbnail]; blank paper until the preview is ready.
class _OwnDesignThumbnail extends ConsumerWidget {
  const _OwnDesignThumbnail();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pages = ref.watch(cvPreviewPagesProvider).value?.pages;
    return ExcludeSemantics(
      child: Container(
        height: TemplateThumbnail.height,
        width: double.infinity,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border.all(color: AppColors.line),
          borderRadius: BorderRadius.circular(AppRadii.iconTile + 2),
        ),
        child: pages == null || pages.isEmpty
            ? null
            : Image.memory(
                pages.first,
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
                filterQuality: FilterQuality.medium,
                gaplessPlayback: true,
              ),
      ),
    );
  }
}

class _CheckBadge extends StatelessWidget {
  const _CheckBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24,
      height: 24,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: AppColors.primary,
        shape: BoxShape.circle,
      ),
      child: const Icon(
        Icons.check_rounded,
        size: 16,
        color: AppColors.onPrimary,
      ),
    );
  }
}

class _AtsBadge extends StatelessWidget {
  const _AtsBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s8,
        vertical: AppSpacing.s4,
      ),
      decoration: const BoxDecoration(
        color: AppColors.successSoft,
        borderRadius: AppRadii.pillRadius,
      ),
      child: Text(
        AppStrings.templateAtsBadge,
        style: AppTextStyles.hint.copyWith(
          color: AppColors.successText,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
