import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/features/subscription/presentation/export_gate.dart';
import 'package:careermatebd/features/tailoring/presentation/controllers/tailoring_controller.dart';
import 'package:careermatebd/shared/services/pdf/cv_pdf_exporter.dart';
import 'package:careermatebd/shared/services/pdf/cv_pdf_service.dart';
import 'package:careermatebd/shared/services/analytics/analytics_params.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:printing/printing.dart';

const ExportSource _exportSource = ExportSource.tailoring;

/// "Save & export": saves the tailored CV as a new copy (unless this exact
/// result was already saved), then shares the PDF through the single export
/// gate (Pro, an unlocked CV or the free exports; otherwise the paywall).
Future<void> saveAndExportTailored(WidgetRef ref, BuildContext context) async {
  final notifier = ref.read(tailoringControllerProvider.notifier);

  if (ref.read(tailoringControllerProvider).savedCvId == null) {
    final saved = await notifier.saveAsTailoredCopy();
    if (saved == null) {
      return; // the controller reports the failure
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(AppStrings.tailorSavedSnack(saved.displayTitle)),
          ),
        );
    }
  }

  if (!context.mounted) {
    return;
  }
  final profile = notifier.buildTailoredCv();
  if (profile == null) {
    return;
  }
  final exporter = ref.read(cvPdfExporterProvider);
  final fileName = ref.read(cvPdfServiceProvider).buildFileName(profile);

  await runGatedExport(
    ref: ref,
    context: context,
    source: _exportSource,
    format: ExportFormat.share,
    cvId: _exportedCvId(ref, profile.id),
    export: () async {
      final bytes = await exporter.generate(profile: profile);
      await Printing.sharePdf(bytes: bytes, filename: fileName);
    },
  );
}

/// Prints the tailored CV through the same export gate.
Future<void> printTailored(WidgetRef ref, BuildContext context) async {
  final profile = ref
      .read(tailoringControllerProvider.notifier)
      .buildTailoredCv();
  if (profile == null) {
    return;
  }
  final exporter = ref.read(cvPdfExporterProvider);
  final fileName = ref.read(cvPdfServiceProvider).buildFileName(profile);

  await runGatedExport(
    ref: ref,
    context: context,
    source: _exportSource,
    format: ExportFormat.print,
    cvId: _exportedCvId(ref, profile.id),
    export: () => Printing.layoutPdf(
      name: fileName,
      onLayout: (format) =>
          exporter.generate(profile: profile, pageFormat: format),
    ),
  );
}

/// The tailored copy once it is saved (its own CV, its own unlock), else the
/// CV being tailored.
String _exportedCvId(WidgetRef ref, String fallback) =>
    ref.read(tailoringControllerProvider).savedCvId ?? fallback;
