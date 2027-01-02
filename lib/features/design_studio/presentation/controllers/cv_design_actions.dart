import 'package:careermatebd/features/design_studio/data/repositories/hive_cv_layout_repository.dart';
import 'package:careermatebd/features/design_studio/domain/entities/cv_layout.dart';
import 'package:careermatebd/shared/services/pdf/cv_pdf_exporter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final cvDesignActionsProvider = Provider<CvDesignActions>(CvDesignActions.new);

/// Gives a CV its own design or takes it away, and tells the preview and the
/// design picker (which watch [cvLayoutProvider]) that it changed.
class CvDesignActions {
  const CvDesignActions(this._ref);

  final Ref _ref;

  Future<void> save(String cvId, CvLayout layout) async {
    await _ref.read(cvLayoutRepositoryProvider).saveLayout(cvId, layout);
    _ref.invalidate(cvLayoutProvider(cvId));
  }

  /// Back to the CV's standard design.
  Future<void> remove(String cvId) async {
    await _ref.read(cvLayoutRepositoryProvider).deleteLayout(cvId);
    _ref.invalidate(cvLayoutProvider(cvId));
  }
}
