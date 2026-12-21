import 'dart:async';

import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/core/utils/result.dart';
import 'package:careermatebd/features/auth/domain/entities/auth_user.dart';
import 'package:careermatebd/features/auth/presentation/controllers/auth_session_provider.dart';
import 'package:careermatebd/features/cv_builder/data/repositories/cv_repository_impl.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/cv_profile.dart';
import 'package:careermatebd/features/cv_builder/presentation/controllers/cv_library_controller.dart';
import 'package:careermatebd/features/cv_import/data/cv_pdf_source.dart';
import 'package:careermatebd/features/cv_import/domain/cv_import_fields.dart';
import 'package:careermatebd/features/cv_import/domain/cv_text_check.dart';
import 'package:careermatebd/features/cv_import/presentation/controllers/cv_import_state.dart';
import 'package:careermatebd/shared/services/ai/ai_server_client.dart';
import 'package:careermatebd/shared/services/ai/mock_ai_career_service.dart';
import 'package:careermatebd/shared/services/analytics/analytics_events.dart';
import 'package:careermatebd/shared/services/analytics/analytics_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Importing needs AI, and AI needs an account: a guest (signed out, or an
/// anonymous Firebase user) must sign in first.
final cvImportNeedsSignInProvider = Provider<bool>((ref) {
  return needsSignIn(ref.watch(currentAuthUserProvider));
});

bool needsSignIn(AuthUser? user) => user == null || user.isAnonymous;

final cvImportControllerProvider =
    NotifierProvider.autoDispose<CvImportController, CvImportState>(
      CvImportController.new,
    );

/// "Import my CV (PDF)": pick → read the text on the device → AI
/// (`importCv`, through the consent and quota guard) → review → save.
class CvImportController extends Notifier<CvImportState> {
  /// The largest PDF accepted.
  static const int maxPdfBytes = 5 * 1024 * 1024;

  CvImportEntry _entry = CvImportEntry.home;
  bool _opened = false;

  @override
  CvImportState build() => const CvImportState();

  /// Logs `cv_import_start` once per screen.
  void opened(CvImportEntry entry, {required bool guest}) {
    if (_opened) {
      return;
    }
    _opened = true;
    _entry = entry;
    _log(
      AnalyticsEvent.cvImportStart(
        entry,
        guest ? AccountKind.guest : AccountKind.signedIn,
      ),
    );
  }

  Future<void> choosePdf() async {
    if (state.isBusy) {
      return;
    }
    final source = ref.read(cvPdfSourceProvider);
    final PickedPdf? picked;
    try {
      picked = await source.pick();
    } catch (_) {
      if (!ref.mounted) return;
      _fileResult(CvImportFileResult.unreadable, CvImportStage.unreadable);
      return;
    }
    if (picked == null || !ref.mounted) {
      return; // Cancelled: stay where we were.
    }
    if (picked.sizeBytes > maxPdfBytes) {
      _fileResult(CvImportFileResult.tooLarge, CvImportStage.tooLarge);
      return;
    }

    state = const CvImportState(stage: CvImportStage.reading);
    final String raw;
    try {
      raw = await source.extractText(await picked.readBytes());
    } catch (_) {
      if (!ref.mounted) return;
      _fileResult(CvImportFileResult.unreadable, CvImportStage.unreadable);
      return;
    }
    if (!ref.mounted) {
      return; // The screen was closed.
    }
    final prepared = CvTextCheck.prepare(raw);
    if (prepared == null) {
      _fileResult(CvImportFileResult.picture, CvImportStage.picture);
      return;
    }
    _log(AnalyticsEvent.cvImportFile(CvImportFileResult.read));
    await _import(prepared);
  }

  Future<void> _import(PreparedCvText prepared) async {
    state = const CvImportState(stage: CvImportStage.importing);
    final result = await ref
        .read(aiCareerServiceProvider)
        .importCv(cvText: prepared.text);
    if (!ref.mounted) {
      return;
    }
    switch (result) {
      case Success(:final data):
        state = CvImportState(
          stage: CvImportStage.review,
          draft: data.profile,
          flags: data.lowConfidence,
          truncated: prepared.truncated,
        );
      case FailureResult(:final error):
        state = error.code == AiFailureCodes.consentRequired
            // "Not now" on the AI consent sheet: back to the start.
            ? const CvImportState()
            : CvImportState(
                stage: CvImportStage.failed,
                errorMessage: error.message,
              );
    }
  }

  void _fileResult(CvImportFileResult result, CvImportStage stage) {
    _log(AnalyticsEvent.cvImportFile(result));
    state = CvImportState(stage: stage);
  }

  /// Back to "Choose PDF".
  void startOver() {
    if (!state.isBusy) {
      state = const CvImportState();
    }
  }

  /// A review edit. The field counts as checked, so its flag goes.
  void editField(String path, String value) {
    final draft = state.draft;
    if (draft == null) {
      return;
    }
    state = state.copyWith(
      draft: CvImportFields.write(draft, path, value),
      flags: {...state.flags}..remove(path),
    );
  }

  void removeItem(ImportList list, int index) {
    final draft = state.draft;
    if (draft == null) {
      return;
    }
    state = state.copyWith(
      draft: CvImportFields.removeItem(draft, list, index),
      flags: CvImportFields.flagsAfterRemoving(state.flags, list, index),
    );
  }

  /// Saves the reviewed CV as a new CV. Returns its id, or null on failure.
  Future<String?> save() async {
    final draft = state.draft;
    if (draft == null || state.isBusy) {
      return null;
    }
    state = state.copyWith(stage: CvImportStage.saving, clearError: true);
    try {
      final now = DateTime.now();
      final saved = await ref
          .read(cvRepositoryProvider)
          .saveCv(_finished(draft, now));
      if (!ref.mounted) {
        return saved.id;
      }
      ref.invalidate(cvLibraryControllerProvider);
      _log(AnalyticsEvent.cvImportSaved(_entry));
      return saved.id;
    } catch (_) {
      if (!ref.mounted) return null;
      state = state.copyWith(
        stage: CvImportStage.review,
        errorMessage: AppStrings.importCvSaveFailed,
      );
      return null;
    }
  }

  static CvProfile _finished(CvProfile draft, DateTime now) {
    final cv = CvImportFields.withoutEmptyItems(draft);
    return cv.copyWith(
      title: AppStrings.importCvSavedTitle(cv.personalInfo.fullName),
      createdAt: now,
      updatedAt: now,
    );
  }

  void _log(AnalyticsEvent event) =>
      unawaited(ref.read(analyticsServiceProvider).log(event));
}
