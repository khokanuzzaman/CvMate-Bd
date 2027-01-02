import 'package:careermatebd/features/design_studio/data/repositories/hive_cv_layout_repository.dart';
import 'package:careermatebd/shared/services/pdf/cv_pdf_exporter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final cvDesignActionsProvider = Provider<CvDesignActions>(CvDesignActions.new);

/// Takes a CV's own design away, and tells the preview and the design picker
/// (which watch [cvLayoutProvider]) that it changed.
class CvDesignActions {
  const CvDesignActions(this._ref);

  final Ref _ref;

  /// Back to the CV's standard design.
  Future<void> remove(String cvId) async {
    await _ref.read(cvLayoutRepositoryProvider).deleteLayout(cvId);
    _ref.invalidate(cvLayoutProvider(cvId));
  }
}
