import 'package:careermatebd/features/design_studio/domain/entities/cv_layout.dart';
import 'package:careermatebd/features/design_studio/domain/repositories/cv_layout_repository.dart';

/// In-memory [CvLayoutRepository] for tests.
class MemoryCvLayoutRepository implements CvLayoutRepository {
  MemoryCvLayoutRepository([Map<String, CvLayout>? initial])
    : store = {...?initial};

  final Map<String, CvLayout> store;
  int saveCount = 0;

  /// When true every write throws, as a broken store would.
  bool failWrites = false;

  void _write() {
    if (failWrites) {
      throw StateError('layout store is broken');
    }
  }

  @override
  Future<CvLayout?> getLayout(String cvId) async => store[cvId];

  @override
  Future<void> saveLayout(String cvId, CvLayout layout) async {
    _write();
    store[cvId] = layout;
    saveCount++;
  }

  @override
  Future<void> deleteLayout(String cvId) async {
    _write();
    store.remove(cvId);
  }

  @override
  Future<void> copyLayout({required String from, required String to}) async {
    _write();
    final layout = store[from];
    if (layout != null) {
      store[to] = layout;
    }
  }

  @override
  Future<void> clearAll() async {
    _write();
    store.clear();
  }
}
