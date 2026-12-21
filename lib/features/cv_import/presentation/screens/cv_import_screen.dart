import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/app/router/route_names.dart';
import 'package:careermatebd/core/theme/app_colors.dart';
import 'package:careermatebd/core/theme/app_spacing.dart';
import 'package:careermatebd/core/theme/app_text_styles.dart';
import 'package:careermatebd/core/widgets/app_buttons.dart';
import 'package:careermatebd/core/widgets/custom_app_bar.dart';
import 'package:careermatebd/core/widgets/keyboard_aware_footer.dart';
import 'package:careermatebd/features/cv_builder/presentation/controllers/cv_builder_controller.dart';
import 'package:careermatebd/features/cv_import/presentation/controllers/cv_import_controller.dart';
import 'package:careermatebd/features/cv_import/presentation/controllers/cv_import_state.dart';
import 'package:careermatebd/features/cv_import/presentation/widgets/import_message_view.dart';
import 'package:careermatebd/features/cv_import/presentation/widgets/import_review_view.dart';
import 'package:careermatebd/shared/services/analytics/analytics_params.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Opens "Import my CV (PDF)" from [entry].
void openCvImport(BuildContext context, CvImportEntry entry) {
  context.push('${RouteNames.cvImportPath}?entry=${entry.wire}');
}

/// Import my CV (PDF): sign-in gate for guests, then choose a PDF, the
/// reading / AI progress, the problems (too big, a picture, unreadable,
/// AI failed) and the review with "Save CV".
class CvImportScreen extends ConsumerStatefulWidget {
  const CvImportScreen({super.key, required this.entry});

  final CvImportEntry entry;

  @override
  ConsumerState<CvImportScreen> createState() => _CvImportScreenState();
}

class _CvImportScreenState extends ConsumerState<CvImportScreen> {
  @override
  void initState() {
    super.initState();
    ref
        .read(cvImportControllerProvider.notifier)
        .opened(widget.entry, guest: ref.read(cvImportNeedsSignInProvider));
  }

  Future<void> _save() async {
    final id = await ref.read(cvImportControllerProvider.notifier).save();
    if (id == null || !mounted) {
      return;
    }
    await ref.read(cvBuilderControllerProvider.notifier).loadDraft(id);
    if (!mounted) {
      return;
    }
    context.pushReplacement(RouteNames.cvPreviewPath);
  }

  Future<void> _buildInstead() async {
    final builder = ref.read(cvBuilderControllerProvider.notifier);
    await builder.startNewDraft();
    if (!mounted ||
        ref.read(cvBuilderControllerProvider).errorMessage != null) {
      return;
    }
    context.pushReplacement('${RouteNames.cvStylePath}?from=new');
  }

  @override
  Widget build(BuildContext context) {
    final needsSignIn = ref.watch(cvImportNeedsSignInProvider);
    final state = ref.watch(cvImportControllerProvider);
    final reviewing =
        !needsSignIn &&
        (state.stage == CvImportStage.review ||
            state.stage == CvImportStage.saving);

    return Scaffold(
      appBar: CustomAppBar(
        title: reviewing
            ? AppStrings.importCvReviewTitle
            : AppStrings.importCvTitle,
      ),
      body: SafeArea(
        bottom: !reviewing,
        child: needsSignIn
            ? const _SignInGate()
            : reviewing
            ? ImportReviewView(state: state)
            : _StageView(state: state, onBuildInstead: _buildInstead),
      ),
      bottomNavigationBar: reviewing
          ? KeyboardAwareFooter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screen,
                  AppSpacing.s10,
                  AppSpacing.screen,
                  AppSpacing.s10,
                ),
                child: PrimaryButton(
                  label: AppStrings.importCvSave,
                  leadingIcon: Icons.check_rounded,
                  onPressed: state.isBusy ? null : _save,
                ),
              ),
            )
          : null,
    );
  }
}

class _SignInGate extends StatelessWidget {
  const _SignInGate();

  @override
  Widget build(BuildContext context) {
    return ImportMessageView(
      icon: Icons.lock_outline_rounded,
      title: AppStrings.importCvSignInTitle,
      body: AppStrings.importCvSignInBody,
      actions: [
        PrimaryButton(
          label: AppStrings.importCvCreateAccount,
          onPressed: () => context.push(RouteNames.registerPath),
        ),
        SecondaryButton(
          label: AppStrings.importCvLogIn,
          onPressed: () => context.push(RouteNames.loginPath),
        ),
      ],
    );
  }
}

class _StageView extends ConsumerWidget {
  const _StageView({required this.state, required this.onBuildInstead});

  final CvImportState state;
  final VoidCallback onBuildInstead;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(cvImportControllerProvider.notifier);
    final chooseAnother = PrimaryButton(
      label: AppStrings.importCvChooseAnother,
      leadingIcon: Icons.upload_file_rounded,
      onPressed: controller.choosePdf,
    );

    return switch (state.stage) {
      CvImportStage.reading => const ImportMessageView(
        icon: Icons.description_outlined,
        title: AppStrings.importCvReading,
        busy: true,
      ),
      CvImportStage.importing => const ImportMessageView(
        icon: Icons.auto_awesome_outlined,
        title: AppStrings.importCvImporting,
        body: AppStrings.importCvImportingNote,
        busy: true,
      ),
      CvImportStage.tooLarge => _Problem(
        icon: Icons.file_present_outlined,
        title: AppStrings.importCvTooLargeTitle,
        body: AppStrings.importCvTooLargeBody,
        actions: [chooseAnother],
      ),
      CvImportStage.picture => _Problem(
        icon: Icons.image_outlined,
        title: AppStrings.importCvPictureTitle,
        body: AppStrings.importCvPictureBody,
        actions: [
          chooseAnother,
          SecondaryButton(
            label: AppStrings.importCvBuildInstead,
            onPressed: onBuildInstead,
          ),
        ],
      ),
      CvImportStage.unreadable => _Problem(
        icon: Icons.lock_outline_rounded,
        title: AppStrings.importCvUnreadableTitle,
        body: AppStrings.importCvUnreadableBody,
        actions: [chooseAnother],
      ),
      CvImportStage.failed => _Problem(
        icon: Icons.cloud_off_outlined,
        title: AppStrings.importCvFailedTitle,
        body: state.errorMessage,
        actions: [
          PrimaryButton(
            label: AppStrings.importCvTryAgain,
            onPressed: controller.choosePdf,
          ),
        ],
      ),
      _ => _Start(onChoose: controller.choosePdf),
    };
  }
}

class _Problem extends StatelessWidget {
  const _Problem({
    required this.icon,
    required this.title,
    required this.body,
    required this.actions,
  });

  final IconData icon;
  final String title;
  final String? body;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return ImportMessageView(
      icon: icon,
      title: title,
      body: body,
      iconColor: AppColors.accentInk,
      iconBackground: AppColors.accentSoft,
      actions: actions,
    );
  }
}

class _Start extends StatelessWidget {
  const _Start({required this.onChoose});

  final VoidCallback onChoose;

  @override
  Widget build(BuildContext context) {
    return ImportMessageView(
      icon: Icons.upload_file_rounded,
      title: AppStrings.importCvHeadline,
      body: AppStrings.importCvBody,
      details: [
        const SizedBox(height: AppSpacing.s16),
        for (final point in const [
          AppStrings.importCvPoint1,
          AppStrings.importCvPoint2,
          AppStrings.importCvPoint3,
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.s8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.check_circle_rounded,
                  size: 20,
                  color: AppColors.success,
                ),
                const SizedBox(width: AppSpacing.s10),
                Expanded(child: Text(point, style: AppTextStyles.bodySm)),
              ],
            ),
          ),
        const SizedBox(height: AppSpacing.s8),
        Text(
          AppStrings.importCvCost,
          style: AppTextStyles.bodySm.copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.w700,
          ),
          textAlign: TextAlign.center,
        ),
      ],
      actions: [
        PrimaryButton(
          label: AppStrings.importCvChoose,
          leadingIcon: Icons.upload_file_rounded,
          onPressed: onChoose,
        ),
      ],
    );
  }
}
