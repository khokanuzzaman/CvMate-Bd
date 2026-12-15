/// Where an export, PDF, share or save failure happened. The wire value is
/// what the feedback form is prefilled with: a fixed screen name, never
/// anything the user typed.
enum FailureScreen {
  cvPreview('cv_preview'),
  cvBuilder('cv_builder'),
  tailoring('tailoring');

  const FailureScreen(this.wire);

  final String wire;
}

/// Fixed error codes for non-AI failures the user can report.
abstract final class AppFailureCodes {
  static const String pdfShareFailed = 'pdf_share_failed';
  static const String pdfPrintFailed = 'pdf_print_failed';
  static const String saveFailed = 'save_failed';
}

/// A failure the user may report with "Tell us": the screen and a fixed
/// error code. No CV text, no error message (it could quote the CV).
class AppFailureReport {
  const AppFailureReport({required this.screen, required this.code});

  final FailureScreen screen;
  final String code;
}
