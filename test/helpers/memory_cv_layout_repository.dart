import 'package:careermatebd/features/design_studio/domain/entities/cv_layout.dart';
import 'package:careermatebd/features/design_studio/domain/repositories/cv_layout_repository.dart';

/// In-memory [CvLayoutRepository] for tests.
class MemoryCvLayoutRepository implements CvLayoutRepository {
  MemoryCvLayoutRepository([Map<String, CvLayout>? initial])
    : store = {...?initial};

  final Map<String, CvLayout> store;
  int saveCount = 0;

  @override
  Future<CvLayout?> getLayout(String cvId) async => store[cvId];

  @override
  Future<void> saveLayout(String cvId, CvLayout layout) async {
    store[cvId] = layout;
    saveCount++;
  }

  @override
  Future<void> deleteLayout(String cvId) async => store.remove(cvId);

  @override
  Future<void> copyLayout({required String from, required String to}) async {
    final layout = store[from];
    if (layout != null) {
      store[to] = layout;
    }
  }

  @override
  Future<void> clearAll() async => store.clear();
}
